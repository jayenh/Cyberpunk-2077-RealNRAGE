module RealNRAGE.UI
import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// GANGS page: the selected faction's pyramid (head at the top, a card per member framed in his rank colour, the
// same colours as the nameplates) in the left panel, and a dossier on the right for the card under the mouse
// (the faction's summary when no card is). The layout is fixed, the same on every tab (owner, 2026-12-04: scaling
// must never change between tabs): every card is the same size, rows wrap at PerRow(), the bottom rank shows at most
// MaxRecruitRows() rows and the fallen one row, so the worst case still fits the panel at full size.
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
  // Row and column of each card, for pad / keyboard selection, and the selected card (-1 none).
  private let m_cardRows: array<Int32>;
  private let m_cardCols: array<Int32>;
  private let m_rowSizes: array<Int32>;
  private let m_selected: Int32;

  public static func PerRow() -> Int32 { return 8; }
  public static func CardWidth() -> Float { return 310.0; }
  public static func CardHeight() -> Float { return 96.0; }
  public static func MaxFallen() -> Int32 { return 8; }
  public static func MaxRecruitRows() -> Int32 { return 2; }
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
    ArrayClear(this.m_cardRows);
    ArrayClear(this.m_cardCols);
    ArrayClear(this.m_rowSizes);
    this.m_selected = -1;
    this.m_title.SetText(StrUpper(RNRules.FactionName(gang)));
    let core = RealNRAGESystem.Get(this.m_game);
    if !IsDefined(core) {
      return;
    }
    let living = 0;
    let open = 0;
    let rank = RNRules.MaxRank();
    while rank >= 1 {
      let members: array<ref<NemesisRecord>>;
      for r in core.Records() {
        if r.Active() && !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank {
          ArrayPush(members, r);
        }
      }
      let seats = RNRules.Seats(rank);
      let count = ArraySize(members);
      living += count;
      // Seats kept empty for a while after a death or a presumed death (owner, 05:39): shown as VACANT.
      let vacant = rank > 1 ? Max(0, core.CountAt(gang, rank) - count) : 0;
      let label = StrUpper(RNRules.Title(gang, rank));
      if rank > 1 {
        label += "   " + ToString(count) + " / " + ToString(seats);
        if count + vacant < seats {
          open += seats - count - vacant;
        }
      } else {
        label += "   " + ToString(count);
      }
      let more = 0;
      let cap = RNGangPage.PerRow() * RNGangPage.MaxRecruitRows();
      if count > cap {
        more = count - cap;
        ArrayResize(members, cap);
      }
      this.Section(label, RNRules.RankColor(rank), members, more, "more", vacant);
      rank -= 1;
    }
    let fallen: array<ref<NemesisRecord>>;
    let records = core.Records();
    let i = ArraySize(records) - 1;
    let total = 0;
    while i >= 0 {
      let r = records[i];
      if !r.Active() && !r.IsSpike() && Equals(r.gang, gang) && r.Visible() {
        total += 1;
        if ArraySize(fallen) < RNGangPage.MaxFallen() {
          ArrayPush(fallen, r);
        }
      }
      i -= 1;
    }
    if total > 0 {
      let more = total - ArraySize(fallen);
      this.Section("FALLEN   " + ToString(total) + (more > 0 ? "   (latest " + ToString(ArraySize(fallen)) + ")" : ""), RNUi.Grey(), fallen, more, "more in the WORLD feed");
    }
    this.m_sub.SetText(ToString(living) + " MEMBERS   ·   " + ToString(open) + (open == 1 ? " OPEN SEAT" : " OPEN SEATS"));
    this.ShowSummary();
  }

  // A rank label, then its cards in rows of PerRow(); `more` members beyond those shown are counted under them.
  private func Section(label: String, colour: Color, members: array<ref<NemesisRecord>>, more: Int32, moreText: String, opt vacant: Int32) -> Void {
    let l = RNUi.Text(label, 32, n"Medium", colour);
    l.SetHAlign(inkEHorizontalAlign.Center);
    l.SetMargin(new inkMargin(0.0, 14.0, 0.0, 6.0));
    l.Reparent(this.m_body);
    let row: ref<inkHorizontalPanel>;
    let i = 0;
    while i < ArraySize(members) {
      if i % RNGangPage.PerRow() == 0 {
        ArrayPush(this.m_rowSizes, 0);
        row = new inkHorizontalPanel();
        row.SetHAlign(inkEHorizontalAlign.Center);
        row.SetChildMargin(new inkMargin(7.0, 6.0, 7.0, 6.0));
        row.Reparent(this.m_body);
      }
      let r = ArraySize(this.m_rowSizes) - 1;
      ArrayPush(this.m_cardRows, r);
      ArrayPush(this.m_cardCols, this.m_rowSizes[r]);
      this.m_rowSizes[r] += 1;
      this.Card(row, members[i]);
      i += 1;
    }
    // Vacant seats go at the end of the rank's row; they can't be selected (not in the d-pad grid).
    let v = 0;
    while v < vacant {
      if !IsDefined(row) || (ArraySize(members) + v) % RNGangPage.PerRow() == 0 && ArraySize(members) + v > 0 {
        row = new inkHorizontalPanel();
        row.SetHAlign(inkEHorizontalAlign.Center);
        row.SetChildMargin(new inkMargin(7.0, 6.0, 7.0, 6.0));
        row.Reparent(this.m_body);
      }
      this.VacantCard(row);
      v += 1;
    }
    if ArraySize(members) + vacant == 0 {
      let none = RNUi.Text("—  empty  —", 26, n"Regular", RNUi.Grey());
      none.SetHAlign(inkEHorizontalAlign.Center);
      none.Reparent(this.m_body);
    }
    if more > 0 {
      let m = RNUi.Text("+ " + ToString(more) + " " + moreText, 24, n"Regular", RNUi.Grey());
      m.SetHAlign(inkEHorizontalAlign.Center);
      m.Reparent(this.m_body);
    }
  }

  public static func MaxHistory() -> Int32 { return 6; }

  // An empty seat being held: nobody has stepped up yet.
  private func VacantCard(row: ref<inkHorizontalPanel>) -> Void {
    let card = new inkCanvas();
    card.SetSize(new Vector2(RNGangPage.CardWidth(), RNGangPage.CardHeight()));
    card.Reparent(row);
    RNUi.Shape(card, n"button_big2_bg", RNUi.Grey(), 0.06);
    RNUi.Shape(card, n"button_big2_fg", RNUi.Grey(), 0.4);
    let lines = new inkVerticalPanel();
    lines.SetAnchor(inkEAnchor.Centered);
    lines.SetAnchorPoint(new Vector2(0.5, 0.5));
    lines.Reparent(card);
    let t = RNUi.Text("VACANT", 25, n"Medium", RNUi.Grey());
    t.SetHAlign(inkEHorizontalAlign.Center);
    t.Reparent(lines);
    let s = RNUi.Text("NOBODY HAS STEPPED UP", 20, n"Regular", RNUi.Grey());
    s.SetHAlign(inkEHorizontalAlign.Center);
    s.Reparent(lines);
  }

  // A member's card, always the same size; a second line for a grudge or how they died.
  private func Card(row: ref<inkHorizontalPanel>, r: ref<NemesisRecord>) -> Void {
    let colour = r.Active() ? RNRules.RankColor(r.rank) : RNUi.Grey();
    let second = "";
    let secondColour = RNUi.Grey();
    if r.presumedDead {
      // Whether or not he lived, V can't tell yet.
      second = "PRESUMED DEAD";
    } else if !r.alive {
      second = r.fate != RNFate.Alive() ? StrUpper(RNFate.Label(r.fate)) : "DEAD";
    } else if r.hate > 0 {
      second = "HATES V " + ToString(r.hate) + "   BEATEN " + ToString(r.timesBeatenByV);
      secondColour = RNUi.Red();
    }
    let tall = NotEquals(second, "");
    let card = new inkCanvas();
    card.SetName(StringToName("rn_card_" + ToString(r.id)));
    card.SetSize(new Vector2(RNGangPage.CardWidth(), RNGangPage.CardHeight()));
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
    let name = RNUi.Text(r.Name(), 25, n"Medium", r.Active() ? RNUi.White() : RNUi.Grey());
    name.SetHAlign(inkEHorizontalAlign.Center);
    name.Reparent(lines);
    if tall {
      let s = RNUi.Text(second, 20, n"Regular", secondColour);
      s.SetHAlign(inkEHorizontalAlign.Center);
      s.Reparent(lines);
    }
  }

  protected cb func OnCardHover(evt: ref<inkPointerEvent>) -> Bool {
    let w = evt.GetCurrentTarget();
    let i = 0;
    while i < ArraySize(this.m_cards) {
      if this.m_cards[i] == w {
        this.Select(i);
      }
      i += 1;
    }
    return false;
  }

  protected cb func OnCardLeave(evt: ref<inkPointerEvent>) -> Bool {
    this.Select(-1);
    return false;
  }

  // Highlights card i (or none for -1) and shows its dossier (or the faction summary).
  private func Select(i: Int32) -> Void {
    if this.m_selected >= 0 && this.m_selected < ArraySize(this.m_cards) {
      (this.m_cards[this.m_selected] as inkCompoundWidget).GetWidgetByIndex(0).SetOpacity(0.12);
    }
    this.m_selected = i;
    if i < 0 || i >= ArraySize(this.m_cards) {
      this.m_selected = -1;
      this.ShowSummary();
      return;
    }
    (this.m_cards[i] as inkCompoundWidget).GetWidgetByIndex(0).SetOpacity(0.35);
    let core = RealNRAGESystem.Get(this.m_game);
    this.ShowDetail(core.FindRecord(this.m_cardIds[i]));
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
  }

  // Pad d-pad / arrow keys: left-right along a row, up-down to the nearest card in the next row.
  public func Move(dx: Int32, dy: Int32) -> Void {
    let n = ArraySize(this.m_cards);
    if n == 0 {
      return;
    }
    if this.m_selected < 0 {
      this.Select(0);
      return;
    }
    let row = this.m_cardRows[this.m_selected];
    let col = this.m_cardCols[this.m_selected];
    if dx != 0 {
      let j = this.m_selected + dx;
      if j >= 0 && j < n && this.m_cardRows[j] == row {
        this.Select(j);
      }
      return;
    }
    let target = row + dy;
    if target < 0 || target >= ArraySize(this.m_rowSizes) {
      return;
    }
    // Same place along the row, measured from the row's centre (rows are centred).
    let here = Cast<Float>(col) - Cast<Float>(this.m_rowSizes[row] - 1) / 2.0;
    let best = -1;
    let bestGap = 1000.0;
    let i = 0;
    while i < n {
      if this.m_cardRows[i] == target {
        let gap = AbsF(Cast<Float>(this.m_cardCols[i]) - Cast<Float>(this.m_rowSizes[target] - 1) / 2.0 - here);
        if gap < bestGap {
          bestGap = gap;
          best = i;
        }
      }
      i += 1;
    }
    if best >= 0 {
      this.Select(best);
    }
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
      if r.Active() && !r.IsSpike() && Equals(r.gang, this.m_gang) {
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
    let street = RNStreetSystem.Get(this.m_game);
    if IsDefined(street) {
      if street.HasTruce(this.m_gang) {
        let left = (street.TruceEnds(this.m_gang) - core.Now()) / RNRules.Hour();
        this.Line("Truce with V: about " + FloatToStringPrec(left, 0) + " h left.", 30, n"Regular", RNUi.Rgb(120, 230, 140));
      }
      let city = street.CityStanding(this.m_gang);
      let heat = RNStreetRules.Notoriety(city.fear, city.respect);
      let stage = RNStreetRules.Stage(heat);
      this.Line("HEAT", 30, n"Medium", RNUi.Red());
      let meter = RNMeter.Create(this.m_detail, heat, 600.0, 22.0);
      meter.SetMargin(new inkMargin(0.0, 0.0, 0.0, 0.0));
      this.Line("Stage " + ToString(stage) + " / 5: " + StrUpper(RNStreetRules.StageLabel(stage)) + "  (" + FloatToStringPrec(Cast<Float>(heat) / 10.0, 1) + "%)", 30, n"Semi-Bold", RNMeter.StageColor(stage));
      this.Line("In the world: up to " + RNRules.Title(this.m_gang, stage) + (stage == RNRules.MaxRank() ? " (with a lead)" : "")
        + (stage > 1 ? ". Their gangers are tougher." : "."), 28, n"Regular", RNUi.White());
      if stage < 5 {
        this.Line("Next stage at " + ToString(RNStreetRules.StageThreshold(stage + 1) / 10) + "%" + ": " + RNRules.Title(this.m_gang, stage + 1) + ".", 26, n"Regular", RNUi.Grey());
      }
      if street.HasContract(this.m_gang) {
        this.Line("CONTRACT ON V: hit squads, their turf attacks on sight, their streets sell you out, vendors there charge more, bounty hunters, your crew at risk. Lifted below " + ToString(RNHeatRules.ContractEndsAt() / 10) + "%.", 28, n"Semi-Bold", RNUi.Red());
      } else if heat >= RNStreetRules.StageThreshold(5) {
        this.Line("At " + ToString(RNHeatRules.ContractAt() / 10) + "% they put a contract on V.", 26, n"Regular", RNUi.Rgb(255, 160, 70));
      }
      this.Line("Cools when V leaves them alone (faster away from their turf), with a sit-down (CONTACTS), by hurting their enemies at war, or by giving them a lead.", 24, n"Regular", RNUi.Grey());
      this.Line("Anyone with a grudge hunts V whatever the stage.", 26, n"Regular", RNUi.Grey());
      this.Line("V'S STANDING", 30, n"Medium", RNUi.Red());
      this.Line("Night City: " + RNStreetRules.StandingLabel(RNStreetRules.Standing(city.fear / 10, city.respect / 10))
        + "  (fear " + ToString(city.fear) + ", respect " + ToString(city.respect) + ")", 28, n"Regular", RNUi.White());
      let shown = 0;
      for d in street.StandingsFor(this.m_gang) {
        if shown < 3 {
          this.Line(RNStreetSystem.DistrictName(d.district) + ": " + RNStreetRules.StandingLabel(RNStreetRules.Standing(d.fear, d.respect)), 28, n"Regular", RNUi.Grey());
          shown += 1;
        }
      }
    }
    this.TurfLines();
    this.Line("Point at a member for their file.", 26, n"Regular", RNUi.Grey());
  }

  // Phase 3: wars, the worst relations, and the hideouts the faction holds.
  private func TurfLines() -> Void {
    let turf = RNTurfSystem.Get(this.m_game);
    if !IsDefined(turf) {
      return;
    }
    this.Line("WARS AND TURF", 30, n"Medium", RNUi.Red());
    let enemies = turf.Enemies(this.m_gang);
    if ArraySize(enemies) > 0 {
      let names = "";
      for e in enemies {
        names += (NotEquals(names, "") ? ", " : "") + RNRules.FactionName(e);
      }
      this.Line("At war with: " + names + ".", 28, n"Regular", RNUi.Red());
    } else {
      // Closest to war.
      let worst = n"";
      let worstValue = 0;
      for f in RNRules.NemesisFactions() {
        if NotEquals(f, this.m_gang) {
          let v = turf.Relation(this.m_gang, f).value;
          if v < worstValue {
            worstValue = v;
            worst = f;
          }
        }
      }
      this.Line(Equals(worst, n"") ? "At peace." : "At peace. Worst blood: the " + RNRules.FactionName(worst)
        + " (" + ToString(worstValue) + ", war at " + ToString(RNTurfRules.WarAt()) + ").", 28, n"Regular", RNUi.White());
    }
    let held = turf.CountFor(this.m_gang);
    let districts = turf.Districts(this.m_gang);
    let where = "";
    let i = 0;
    while i < ArraySize(districts) && i < 4 {
      where += (i > 0 ? ", " : "") + RNStreetSystem.DistrictName(districts[i]);
      i += 1;
    }
    this.Line(held == 0 ? "No hideouts known yet: they turn up as V runs into the faction's people."
      : ToString(held) + (held == 1 ? " hideout known" : " hideouts known") + (NotEquals(where, "") ? ": " + where + "." : "."), 26, n"Regular", RNUi.Grey());
  }

  // Phase 3: who they are (traits), who they are close to (ties), and the last things that happened to them.
  private func MindLines(r: ref<NemesisRecord>) -> Void {
    if r.IsSpike() {
      return;
    }
    this.Line(StrUpper(RNMind.TemperLabel(r.Temper()) + ", " + RNMind.LoyaltyLabel(r.Loyalty()) + ", " + RNMind.AmbitionLabel(r.Ambition())), 26, n"Medium", RNUi.Rgb(180, 200, 220));
    let core = RealNRAGESystem.Get(this.m_game);
    if r.tieKind > 0 && r.tieId != 0 {
      let other = core.FindRecord(r.tieId);
      if IsDefined(other) {
        let label = RNTie.Label(r.tieKind);
        this.Line(StrUpper(label) + ": " + other.Name() + (other.alive ? "" : " (gone: " + RNFate.Label(other.fate) + ")"), 26, n"Regular", r.tieKind == RNTie.Rival() ? RNUi.Rgb(255, 160, 70) : RNUi.Rgb(120, 230, 140));
      }
    }
    if NotEquals(r.vendetta, n"") {
      this.Line("Blames the " + RNRules.FactionName(r.vendetta) + " for a death close to them.", 26, n"Regular", RNUi.Red());
    }
    if NotEquals(r.formerGang, n"") && !r.crew && NotEquals(r.formerGang, r.gang) {
      this.Line("Once" + RNWorldPage.Of(r.formerGang) + ".", 26, n"Regular", RNUi.Grey());
    }
    if r.heirOf != 0 {
      let dead = core.FindRecord(r.heirOf);
      if IsDefined(dead) {
        this.Line("HEIR TO " + StrUpper(dead.Name()), 26, n"Medium", RNUi.Rgb(255, 160, 70));
      }
    }
    // Their story with V (owner, 05:01): how and where, newest first. A hidden survival only shows once they're back.
    let history = RNStoryText.Newest(core, r, RNGangPage.MaxHistory());
    if ArraySize(history) > 0 {
      this.Line("HISTORY WITH V", 26, n"Medium", RNUi.Red());
      for h in history {
        this.Line(h, 24, n"Regular", RNUi.Grey());
      }
      return;
    }
    let events = core.Events();
    let i = ArraySize(events) - 1;
    let shown = 0;
    while i >= 0 && shown < 3 {
      let e = events[i];
      if e.recId == r.id || e.otherRecId == r.id {
        let text = RNWorldPage.EventText(core, e);
        if NotEquals(text, "") {
          if shown == 0 {
            this.Line("REMEMBERS", 26, n"Medium", RNUi.Red());
          }
          this.Line(text, 24, n"Regular", RNUi.Grey());
          shown += 1;
        }
      }
      i -= 1;
    }
  }

  // Everything we know about the member under the mouse.
  private func ShowDetail(r: ref<NemesisRecord>) -> Void {
    this.m_detail.RemoveAllChildren();
    if !IsDefined(r) {
      return;
    }
    let colour = r.Active() ? RNRules.RankColor(r.rank) : RNUi.Grey();
    this.Line(r.Known(), 46, n"Semi-Bold", RNUi.White());
    this.Line(StrUpper(RNRules.Title(r.gang, r.rank)) + "  ·  " + StrUpper(RNRules.FactionName(r.gang)), 30, n"Medium", colour);
    if r.presumedDead {
      this.Line("Presumed dead. V never made sure.", 30, n"Regular", RNUi.White());
    } else if !r.alive {
      this.Line(r.fate == RNFate.Alive() ? "Dead." : "Gone: " + RNFate.Label(r.fate) + ".", 30, n"Regular", RNUi.White());
    } else if r.hate == 0 {
      this.Line("Has never crossed V.", 30, n"Regular", RNUi.White());
      if RNRules.IsBossRank(r.rank) {
        this.Line(r.exposed ? "V has a lead. They wait at their hideout once the heat is gold."
          : "Stays out of sight. Once the heat is gold, their blues and purples may give them up.", 28, n"Regular", RNUi.Grey());
      }
    } else {
      this.Line("Hatred for V: " + ToString(r.hate) + " / 100", 30, n"Regular", RNUi.Red());
      this.Line("Beaten by V: " + ToString(r.timesBeatenByV), 30, n"Regular", RNUi.White());
      this.Line("Cheated death: " + ToString(r.scars), 30, n"Regular", RNUi.White());
      let status = "Licking their wounds.";
      let director = NemesisDirector.Get(this.m_game);
      if r.state != RNState.Hunting() && IsDefined(director) && !director.MayHunt(r) {
        status = RNRules.IsBossRank(r.rank) ? "Comes for V in person only at 90% heat, once the gang is worn down."
          : "Can't come for V right now.";
      } else if r.state == RNState.Hunting() {
        status = "Hunting V right now.";
      } else {
        let core = RealNRAGESystem.Get(this.m_game);
        let hours = (r.returnAt - core.Now()) / RNRules.Hour();
        status = hours <= 0.0 ? "Ready to come for V." : "Comes for V in about " + FloatToStringPrec(hours, 0) + " h.";
      }
      this.Line(status, 30, n"Regular", RNUi.White());
    }
    if r.Active() && r.fear > 0 {
      this.Line("Fear of V: " + ToString(r.fear) + " / 100" + (r.spared > 0 ? "  ·  spared " + ToString(r.spared) + "x" : ""), 30, n"Regular", RNUi.White());
    }
    if r.Active() && r.exposed {
      let place = NemesisDirector.Get(this.m_game).HideoutText(r);
      this.Line((r.tracked ? "Tracked: " : "Lead: ") + (NotEquals(place, "") ? "holed up at " + place : "V knows of them, hideout unknown") + ". See CONTACTS.", 28, n"Regular", RNUi.Rgb(255, 220, 90));
    }
    if r.Active() && r.renown > 0 {
      this.Line("Street renown: " + ToString(r.renown), 30, n"Regular", RNUi.White());
    }
    if r.Active() && r.rank < RNRules.MaxRank() {
      let core = RealNRAGESystem.Get(this.m_game);
      let open = RNRules.Seats(r.rank + 1) - core.CountAt(r.gang, r.rank + 1);
      this.Line(open > 0 ? "A seat above is open." : "No seat above: waiting for one to open.", 26, n"Regular", RNUi.Grey());
    }
    this.MoveLines(r);
    this.MindLines(r);
  }

  // A head's two signature moves (Core/Signature.reds): named with a short summary once V knows them (seen in a
  // fight, or both from a lead), otherwise unknown.
  private func MoveLines(r: ref<NemesisRecord>) -> Void {
    if !r.Active() || !RNRules.IsBossRank(r.rank) {
      return;
    }
    this.Line("SIGNATURE MOVES", 26, n"Medium", RNUi.Rgb(255, 220, 90));
    let phase = 2;
    while phase <= 3 {
      let bit = phase == 2 ? 1 : 2;
      let i = RNSignature.ForPhase(r.bossMoves, phase);
      let when = phase == 2 ? "At 66%: " : "At 33%: ";
      if i >= 0 && (r.bossMovesKnown / bit) % 2 == 1 {
        this.Line(when + RNSignature.Name(r.gang, i) + ". " + RNSignature.Summary(r.gang, i), 26, n"Regular", RNUi.White());
      } else {
        this.Line(when + "unknown. Fight them or get a lead on them to find out.", 26, n"Regular", RNUi.Grey());
      }
      phase += 1;
    }
    if r.bossCounter > 0 && StrLen(RNBossRewards.CounterName(r.bossCounter)) > 0 {
      this.Line("Ready for you: " + RNBossRewards.CounterName(r.bossCounter) + ". " + StrUpper(StrLeft(RNBossRewards.CounterSummary(r.bossCounter), 1))
        + StrMid(RNBossRewards.CounterSummary(r.bossCounter), 1) + ".", 26, n"Regular", RNUi.Red());
    }
  }
}
