module RealNRAGE.UI
import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// GANGS page: the selected faction's pyramid (head at the top, a card per member framed in his rank colour, the
// same colours as the nameplates) in the left panel, and a dossier on the right for the card under the mouse
// (the faction's summary when no card is). Rows longer than PerRow() wrap; if the whole pyramid is still taller
// than the panel it is scaled down to fit, so no faction ever runs off screen.
public class RNGangPage extends IScriptable {
  private let m_game: GameInstance;
  private let m_root: ref<inkCanvas>;
  private let m_title: ref<inkText>;
  private let m_sub: ref<inkText>;
  private let m_body: ref<inkVerticalPanel>;
  private let m_detail: ref<inkVerticalPanel>;
  private let m_gang: CName;
  private let m_cards: array<wref<inkWidget>>;
  private let m_cardIds: array<Int32>;

  public static func PerRow() -> Int32 { return 8; }
  public static func CardWidth() -> Float { return 310.0; }
  public static func CardHeight(twoLines: Bool) -> Float { return twoLines ? 96.0 : 64.0; }
  public static func MaxFallen() -> Int32 { return 8; }
  // Pyramid panel and the room its body has under the faction title.
  public static func PanelWidth() -> Float { return 2780.0; }
  public static func PanelHeight() -> Float { return 1600.0; }
  public static func BodyTop() -> Float { return 160.0; }

  public func Build(parent: ref<inkCanvas>, game: GameInstance) -> Void {
    this.m_game = game;
    let root = new inkCanvas();
    root.SetAnchor(inkEAnchor.Fill);
    root.Reparent(parent);
    this.m_root = root;

    let panel = RNUi.Panel(root, "HIERARCHY", 140.0, 40.0, RNGangPage.PanelWidth(), RNGangPage.PanelHeight());
    let title = RNUi.Text("", 64, n"Semi-Bold", RNUi.White());
    title.SetAnchor(inkEAnchor.TopCenter);
    title.SetAnchorPoint(new Vector2(0.5, 0.0));
    title.SetMargin(new inkMargin(0.0, 24.0, 0.0, 0.0));
    title.Reparent(panel);
    this.m_title = title;
    let sub = RNUi.Text("", 30, n"Regular", RNUi.Grey());
    sub.SetAnchor(inkEAnchor.TopCenter);
    sub.SetAnchorPoint(new Vector2(0.5, 0.0));
    sub.SetMargin(new inkMargin(0.0, 104.0, 0.0, 0.0));
    sub.Reparent(panel);
    this.m_sub = sub;

    let body = new inkVerticalPanel();
    body.SetAnchor(inkEAnchor.TopCenter);
    body.SetAnchorPoint(new Vector2(0.5, 0.0));
    body.SetMargin(new inkMargin(0.0, RNGangPage.BodyTop(), 0.0, 0.0));
    body.SetRenderTransformPivot(new Vector2(0.5, 0.0));
    body.Reparent(panel);
    this.m_body = body;

    let dossier = RNUi.Panel(root, "DOSSIER", 3000.0, 40.0, 700.0, RNGangPage.PanelHeight());
    let detail = new inkVerticalPanel();
    detail.SetAnchor(inkEAnchor.TopLeft);
    detail.SetMargin(new inkMargin(40.0, 40.0, 0.0, 0.0));
    detail.SetChildMargin(new inkMargin(0.0, 8.0, 0.0, 8.0));
    detail.Reparent(dossier);
    this.m_detail = detail;
  }

  public func SetVisible(on: Bool) -> Void {
    this.m_root.SetVisible(on);
  }

  public func Fill(gang: CName) -> Void {
    this.m_gang = gang;
    this.m_body.RemoveAllChildren();
    ArrayClear(this.m_cards);
    ArrayClear(this.m_cardIds);
    this.m_title.SetText(StrUpper(RNRules.FactionName(gang)));
    let core = RealNRAGESystem.Get(this.m_game);
    if !IsDefined(core) {
      return;
    }
    let height = 0.0;
    let living = 0;
    let open = 0;
    let rank = RNRules.MaxRank();
    while rank >= 1 {
      let members: array<ref<NemesisRecord>>;
      for r in core.Records() {
        if r.alive && !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank {
          ArrayPush(members, r);
        }
      }
      let seats = RNRules.Seats(rank);
      let count = ArraySize(members);
      living += count;
      let label = StrUpper(RNRules.Title(gang, rank));
      if rank > 1 {
        label += "   " + ToString(count) + " / " + ToString(seats);
        if count < seats {
          open += seats - count;
        }
      } else {
        label += "   " + ToString(count);
      }
      height += this.Section(label, RNRules.RankColor(rank), members, 0);
      rank -= 1;
    }
    let fallen: array<ref<NemesisRecord>>;
    let records = core.Records();
    let i = ArraySize(records) - 1;
    let total = 0;
    while i >= 0 {
      let r = records[i];
      if !r.alive && !r.IsSpike() && Equals(r.gang, gang) {
        total += 1;
        if ArraySize(fallen) < RNGangPage.MaxFallen() {
          ArrayPush(fallen, r);
        }
      }
      i -= 1;
    }
    if total > 0 {
      let more = total - ArraySize(fallen);
      height += this.Section("FALLEN   " + ToString(total) + (more > 0 ? "   (latest " + ToString(ArraySize(fallen)) + ")" : ""), RNUi.Grey(), fallen, more);
    }
    this.m_sub.SetText(ToString(living) + " MEMBERS   ·   " + ToString(open) + (open == 1 ? " OPEN SEAT" : " OPEN SEATS"));
    // Fit: never taller than the panel.
    let room = RNGangPage.PanelHeight() - RNGangPage.BodyTop() - 30.0;
    let scale = height > room ? room / height : 1.0;
    this.m_body.SetScale(new Vector2(scale, scale));
    this.ShowSummary();
  }

  // A rank label, then its cards in rows of PerRow(). Returns the height it takes.
  private func Section(label: String, colour: Color, members: array<ref<NemesisRecord>>, more: Int32) -> Float {
    let l = RNUi.Text(label, 32, n"Medium", colour);
    l.SetHAlign(inkEHorizontalAlign.Center);
    l.SetMargin(new inkMargin(0.0, 14.0, 0.0, 6.0));
    l.Reparent(this.m_body);
    let height = 32.0 + 20.0 + 10.0;
    let row: ref<inkHorizontalPanel>;
    let rowTall = false;
    let i = 0;
    while i < ArraySize(members) {
      if i % RNGangPage.PerRow() == 0 {
        if IsDefined(row) {
          height += RNGangPage.CardHeight(rowTall) + 12.0;
        }
        row = new inkHorizontalPanel();
        row.SetHAlign(inkEHorizontalAlign.Center);
        row.SetChildMargin(new inkMargin(7.0, 6.0, 7.0, 6.0));
        row.Reparent(this.m_body);
        rowTall = false;
      }
      if this.Card(row, members[i]) {
        rowTall = true;
      }
      i += 1;
    }
    if IsDefined(row) {
      height += RNGangPage.CardHeight(rowTall) + 12.0;
    }
    if ArraySize(members) == 0 {
      let none = RNUi.Text("—  empty  —", 26, n"Regular", RNUi.Grey());
      none.SetHAlign(inkEHorizontalAlign.Center);
      none.Reparent(this.m_body);
      height += 40.0;
    }
    if more > 0 {
      let m = RNUi.Text("+ " + ToString(more) + " more in the WORLD feed", 24, n"Regular", RNUi.Grey());
      m.SetHAlign(inkEHorizontalAlign.Center);
      m.Reparent(this.m_body);
      height += 34.0;
    }
    return height;
  }

  // A member's card. Returns true if it has a second line (grudge or fate).
  private func Card(row: ref<inkHorizontalPanel>, r: ref<NemesisRecord>) -> Bool {
    let colour = r.alive ? RNRules.RankColor(r.rank) : RNUi.Grey();
    let second = "";
    let secondColour = RNUi.Grey();
    if !r.alive {
      second = r.fate != RNFate.Alive() ? StrUpper(RNFate.Label(r.fate)) : "DEAD";
    } else if r.hate > 0 {
      second = "HATES V " + ToString(r.hate) + "   BEATEN " + ToString(r.timesBeatenByV);
      secondColour = RNUi.Red();
    }
    let tall = NotEquals(second, "");
    let card = new inkCanvas();
    card.SetName(StringToName("rn_card_" + ToString(r.id)));
    card.SetSize(new Vector2(RNGangPage.CardWidth(), RNGangPage.CardHeight(tall)));
    card.SetInteractive(true);
    card.Reparent(row);
    card.RegisterToCallback(n"OnHoverOver", this, n"OnCardHover");
    card.RegisterToCallback(n"OnHoverOut", this, n"OnCardLeave");
    ArrayPush(this.m_cards, card);
    ArrayPush(this.m_cardIds, r.id);
    RNUi.Shape(card, n"button_big2_bg", colour, 0.12);
    RNUi.Shape(card, n"button_big2_fg", colour, 0.85);
    let lines = new inkVerticalPanel();
    lines.SetAnchor(inkEAnchor.Centered);
    lines.SetAnchorPoint(new Vector2(0.5, 0.5));
    lines.Reparent(card);
    let name = RNUi.Text(r.Name(), 25, n"Medium", r.alive ? RNUi.White() : RNUi.Grey());
    name.SetHAlign(inkEHorizontalAlign.Center);
    name.Reparent(lines);
    if tall {
      let s = RNUi.Text(second, 20, n"Regular", secondColour);
      s.SetHAlign(inkEHorizontalAlign.Center);
      s.Reparent(lines);
    }
    return tall;
  }

  protected cb func OnCardHover(evt: ref<inkPointerEvent>) -> Bool {
    let w = evt.GetCurrentTarget();
    let i = 0;
    while i < ArraySize(this.m_cards) {
      if this.m_cards[i] == w {
        (w as inkCompoundWidget).GetWidgetByIndex(0).SetOpacity(0.35);
        let core = RealNRAGESystem.Get(this.m_game);
        this.ShowDetail(core.FindRecord(this.m_cardIds[i]));
        GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
      }
      i += 1;
    }
    return false;
  }

  protected cb func OnCardLeave(evt: ref<inkPointerEvent>) -> Bool {
    let w = evt.GetCurrentTarget() as inkCompoundWidget;
    if IsDefined(w) {
      w.GetWidgetByIndex(0).SetOpacity(0.12);
    }
    this.ShowSummary();
    return false;
  }

  private func Line(s: String, size: Int32, style: CName, colour: Color) -> Void {
    let t = RNUi.Text(s, size, style, colour);
    t.SetWrapping(true, 620.0);
    t.Reparent(this.m_detail);
  }

  // No card under the mouse: the faction at a glance.
  private func ShowSummary() -> Void {
    this.m_detail.RemoveAllChildren();
    let core = RealNRAGESystem.Get(this.m_game);
    if !IsDefined(core) {
      return;
    }
    let enemies = 0;
    let hunting = 0;
    let head = "";
    for r in core.Records() {
      if r.alive && !r.IsSpike() && Equals(r.gang, this.m_gang) {
        if r.hate > 0 { enemies += 1; }
        if r.state == RNState.Hunting() { hunting += 1; }
        if r.rank == RNRules.MaxRank() { head = r.Name(); }
      }
    }
    this.Line(StrUpper(RNRules.FactionName(this.m_gang)), 46, n"Semi-Bold", RNUi.White());
    this.Line(NotEquals(head, "") ? "Led by " + head + "." : "Nobody leads them right now.", 30, n"Regular", RNUi.White());
    this.Line(enemies == 0 ? "Nobody here has a grudge against V." : ToString(enemies) + (enemies == 1 ? " member wants V dead." : " members want V dead."), 30, n"Regular", enemies > 0 ? RNUi.Red() : RNUi.White());
    if hunting > 0 {
      this.Line(ToString(hunting) + " hunting V right now.", 30, n"Regular", RNUi.Red());
    }
    this.Line("Point at a member for their file.", 26, n"Regular", RNUi.Grey());
  }

  // Everything we know about the member under the mouse.
  private func ShowDetail(r: ref<NemesisRecord>) -> Void {
    this.m_detail.RemoveAllChildren();
    if !IsDefined(r) {
      return;
    }
    let colour = r.alive ? RNRules.RankColor(r.rank) : RNUi.Grey();
    this.Line(r.Name(), 46, n"Semi-Bold", RNUi.White());
    this.Line(StrUpper(RNRules.Title(r.gang, r.rank)) + "  ·  " + StrUpper(RNRules.FactionName(r.gang)), 30, n"Medium", colour);
    if !r.alive {
      this.Line(r.fate == RNFate.Alive() ? "Dead." : "Gone: " + RNFate.Label(r.fate) + ".", 30, n"Regular", RNUi.White());
    } else if r.hate == 0 {
      this.Line("Has never crossed V.", 30, n"Regular", RNUi.White());
    } else {
      this.Line("Hatred for V: " + ToString(r.hate) + " / 100", 30, n"Regular", RNUi.Red());
      this.Line("Beaten by V: " + ToString(r.timesBeatenByV), 30, n"Regular", RNUi.White());
      this.Line("Cheated death: " + ToString(r.scars), 30, n"Regular", RNUi.White());
      let status = "Licking their wounds.";
      if r.state == RNState.Hunting() {
        status = "Hunting V right now.";
      } else {
        let core = RealNRAGESystem.Get(this.m_game);
        let hours = (r.returnAt - core.Now()) / RNRules.Hour();
        status = hours <= 0.0 ? "Ready to come for V." : "Comes for V in about " + FloatToStringPrec(hours, 0) + " h.";
      }
      this.Line(status, 30, n"Regular", RNUi.White());
    }
    if r.alive && r.renown > 0 {
      this.Line("Street renown: " + ToString(r.renown), 30, n"Regular", RNUi.White());
    }
    if r.alive && r.rank < RNRules.MaxRank() {
      let core = RealNRAGESystem.Get(this.m_game);
      let open = RNRules.Seats(r.rank + 1) - core.CountAt(r.gang, r.rank + 1);
      this.Line(open > 0 ? "A seat above is open." : "No seat above: waiting for one to open.", 26, n"Regular", RNUi.Grey());
    }
  }
}
