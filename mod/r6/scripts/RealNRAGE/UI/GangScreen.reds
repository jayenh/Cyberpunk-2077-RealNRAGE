module RealNRAGE.UI
import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*
import Codeware.UI.*

// The gang hierarchy screen, opened from the GANGS button on the game's main menu screen (Hooks/HubMenuHook.reds).
// A panel over the menu: gang tabs along the top, then each gang's pyramid, head at the top, one card per member,
// framed in his rank colour (RNRules.RankColor, the same colours as the nameplates). Built from plain ink widgets
// and Codeware buttons, so it needs no new game resources.
public class RNGangScreen extends IScriptable {
  private let m_root: wref<inkCanvas>;
  private let m_body: wref<inkVerticalPanel>;
  private let m_title: wref<inkText>;
  private let m_gangs: array<CName>;
  private let m_tabs: array<ref<SimpleButton>>;
  private let m_close: ref<SimpleButton>;
  private let m_gang: Int32;
  private let m_game: GameInstance;

  public static func Font() -> String { return "base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily"; }

  public func Build(parent: wref<inkCompoundWidget>, game: GameInstance) -> Void {
    this.m_game = game;
    this.m_gangs = RNRules.NemesisFactions();

    let root = new inkCanvas();
    root.SetName(n"RealNRAGE_GangScreen");
    root.SetAnchor(inkEAnchor.Fill);
    root.SetInteractive(true);
    root.SetVisible(false);
    root.Reparent(parent);
    this.m_root = root;

    let shade = new inkRectangle();
    shade.SetAnchor(inkEAnchor.Fill);
    shade.SetTintColor(new Color(Cast<Uint8>(8u), Cast<Uint8>(6u), Cast<Uint8>(10u), Cast<Uint8>(255u)));
    shade.SetOpacity(0.94);
    shade.Reparent(root);

    let page = new inkVerticalPanel();
    page.SetAnchor(inkEAnchor.TopCenter);
    page.SetAnchorPoint(new Vector2(0.5, 0.0));
    page.SetMargin(new inkMargin(0.0, 140.0, 0.0, 0.0));
    page.SetChildMargin(new inkMargin(0.0, 12.0, 0.0, 12.0));
    page.Reparent(root);

    let tabRow = new inkHorizontalPanel();
    tabRow.SetHAlign(inkEHorizontalAlign.Center);
    tabRow.SetChildMargin(new inkMargin(8.0, 0.0, 8.0, 0.0));
    tabRow.Reparent(page);
    let i = 0;
    while i < ArraySize(this.m_gangs) {
      let b = SimpleButton.Create();
      b.SetText(RNRules.FactionName(this.m_gangs[i]));
      b.SetWidth(300.0);
      b.SetName(StringToName("rn_tab_" + ToString(i)));
      b.Reparent(tabRow);
      b.RegisterToCallback(n"OnBtnClick", this, n"OnTabClick");
      ArrayPush(this.m_tabs, b);
      i += 1;
    }

    let title = RNGangScreen.Text("", 64, n"Semi-Bold", RNRules.RankColor(5));
    title.SetHAlign(inkEHorizontalAlign.Center);
    title.Reparent(page);
    this.m_title = title;

    let body = new inkVerticalPanel();
    body.SetHAlign(inkEHorizontalAlign.Center);
    body.SetChildMargin(new inkMargin(0.0, 10.0, 0.0, 10.0));
    body.Reparent(page);
    this.m_body = body;

    this.m_close = SimpleButton.Create();
    this.m_close.SetText("CLOSE");
    this.m_close.SetWidth(300.0);
    this.m_close.Reparent(page);
    this.m_close.RegisterToCallback(n"OnBtnClick", this, n"OnCloseClick");
  }

  public func IsOpen() -> Bool {
    return IsDefined(this.m_root) && this.m_root.IsVisible();
  }

  public func Open() -> Void {
    if !IsDefined(this.m_root) {
      return;
    }
    this.Fill();
    this.m_root.SetVisible(true);
  }

  public func Close() -> Void {
    if IsDefined(this.m_root) {
      this.m_root.SetVisible(false);
    }
  }

  protected cb func OnCloseClick(widget: wref<inkWidget>) -> Bool {
    this.Close();
    return true;
  }

  protected cb func OnTabClick(widget: wref<inkWidget>) -> Bool {
    let name = NameToString(widget.GetName());
    let i = 0;
    while i < ArraySize(this.m_tabs) {
      if Equals(NameToString(this.m_tabs[i].GetName()), name) {
        this.m_gang = i;
      }
      i += 1;
    }
    this.Fill();
    return true;
  }

  // One row per rank, head first; the fallen in a grey row at the bottom.
  private func Fill() -> Void {
    this.m_body.RemoveAllChildren();
    let gang = this.m_gangs[this.m_gang];
    this.m_title.SetText(StrUpper(RNRules.FactionName(gang)));
    let core = RealNRAGESystem.Get(this.m_game);
    if !IsDefined(core) {
      return;
    }
    let rank = RNRules.MaxRank();
    while rank >= 1 {
      let label = RNGangScreen.Text(StrUpper(RNRules.Title(gang, rank)), 34, n"Medium", RNRules.RankColor(rank));
      label.SetHAlign(inkEHorizontalAlign.Center);
      label.Reparent(this.m_body);
      let row = new inkHorizontalPanel();
      row.SetHAlign(inkEHorizontalAlign.Center);
      row.SetChildMargin(new inkMargin(10.0, 0.0, 10.0, 0.0));
      row.Reparent(this.m_body);
      for r in core.Records() {
        if r.alive && !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank {
          this.Card(row, r, RNRules.RankColor(rank));
        }
      }
      rank -= 1;
    }
    let fallen = new inkHorizontalPanel();
    fallen.SetHAlign(inkEHorizontalAlign.Center);
    fallen.SetChildMargin(new inkMargin(10.0, 0.0, 10.0, 0.0));
    let any = false;
    for r in core.Records() {
      if !r.alive && !r.IsSpike() && Equals(r.gang, gang) {
        if !any {
          let label = RNGangScreen.Text("FALLEN", 34, n"Medium", new Color(Cast<Uint8>(120u), Cast<Uint8>(120u), Cast<Uint8>(120u), Cast<Uint8>(255u)));
          label.SetHAlign(inkEHorizontalAlign.Center);
          label.Reparent(this.m_body);
          fallen.Reparent(this.m_body);
          any = true;
        }
        this.Card(fallen, r, new Color(Cast<Uint8>(110u), Cast<Uint8>(110u), Cast<Uint8>(110u), Cast<Uint8>(255u)));
      }
    }
  }

  // A member: his name, and his grudge against V if he has one, in a frame of his rank colour.
  private func Card(row: ref<inkHorizontalPanel>, r: ref<NemesisRecord>, colour: Color) -> Void {
    let card = new inkCanvas();
    card.SetSize(new Vector2(330.0, r.hate > 0 ? 110.0 : 72.0));
    card.Reparent(row);
    let bg = new inkRectangle();
    bg.SetAnchor(inkEAnchor.Fill);
    bg.SetTintColor(new Color(Cast<Uint8>(20u), Cast<Uint8>(16u), Cast<Uint8>(24u), Cast<Uint8>(255u)));
    bg.SetOpacity(0.9);
    bg.Reparent(card);
    RNGangScreen.Edge(card, inkEAnchor.TopFillHorizontaly, colour);
    RNGangScreen.Edge(card, inkEAnchor.BottomFillHorizontaly, colour);
    RNGangScreen.Edge(card, inkEAnchor.LeftFillVerticaly, colour);
    RNGangScreen.Edge(card, inkEAnchor.RightFillVerticaly, colour);
    let lines = new inkVerticalPanel();
    lines.SetAnchor(inkEAnchor.Centered);
    lines.SetAnchorPoint(new Vector2(0.5, 0.5));
    lines.Reparent(card);
    let name = RNGangScreen.Text(r.Name(), 28, n"Medium", colour);
    name.SetHAlign(inkEHorizontalAlign.Center);
    name.Reparent(lines);
    if r.hate > 0 {
      let info = "HATES V " + ToString(r.hate) + "  BEATEN " + ToString(r.timesBeatenByV);
      if r.scars > 0 {
        info += "  SCARS " + ToString(r.scars);
      }
      let grudge = RNGangScreen.Text(info, 22, n"Regular", new Color(Cast<Uint8>(230u), Cast<Uint8>(90u), Cast<Uint8>(80u), Cast<Uint8>(255u)));
      grudge.SetHAlign(inkEHorizontalAlign.Center);
      grudge.Reparent(lines);
    }
  }

  private static func Edge(card: ref<inkCanvas>, anchor: inkEAnchor, colour: Color) -> Void {
    let e = new inkRectangle();
    e.SetAnchor(anchor);
    e.SetSize(new Vector2(3.0, 3.0));
    e.SetTintColor(colour);
    e.Reparent(card);
  }

  public static func Text(s: String, size: Int32, style: CName, colour: Color) -> ref<inkText> {
    let t = new inkText();
    t.SetFontFamily(RNGangScreen.Font());
    t.SetFontStyle(style);
    t.SetFontSize(size);
    t.SetTintColor(colour);
    t.SetText(s);
    return t;
  }
}
