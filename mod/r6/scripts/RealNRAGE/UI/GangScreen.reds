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
  // Member details, shown for the card under the mouse (right of the pyramid).
  private let m_detail: wref<inkVerticalPanel>;
  // Off-screen news for the open faction (left of the pyramid).
  private let m_news: wref<inkVerticalPanel>;
  private let m_cards: array<wref<inkWidget>>;
  private let m_cardIds: array<Int32>;
  private let m_fade: ref<inkAnimProxy>;
  // The menu widgets hidden while the screen is open, so nothing behind it takes the mouse (play test 2026-12-04).
  private let m_hidden: array<wref<inkWidget>>;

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
    shade.SetOpacity(0.97);
    shade.Reparent(root);

    let page = new inkVerticalPanel();
    page.SetAnchor(inkEAnchor.TopCenter);
    page.SetAnchorPoint(new Vector2(0.5, 0.0));
    page.SetMargin(new inkMargin(0.0, 90.0, 0.0, 0.0));
    page.SetChildMargin(new inkMargin(0.0, 12.0, 0.0, 12.0));
    page.Reparent(root);

    // Thirteen factions: gangs on the first row, the rest (and the corps and police) on the second.
    let tabRow: ref<inkHorizontalPanel>;
    let i = 0;
    while i < ArraySize(this.m_gangs) {
      if i % 7 == 0 {
        tabRow = new inkHorizontalPanel();
        tabRow.SetHAlign(inkEHorizontalAlign.Center);
        tabRow.SetChildMargin(new inkMargin(8.0, 0.0, 8.0, 0.0));
        tabRow.Reparent(page);
      }
      let b = SimpleButton.Create();
      b.SetText(RNRules.FactionName(this.m_gangs[i]));
      b.SetWidth(320.0);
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

    let detail = new inkVerticalPanel();
    detail.SetName(n"rn_detail");
    detail.SetAnchor(inkEAnchor.CenterRight);
    detail.SetAnchorPoint(new Vector2(1.0, 0.5));
    detail.SetMargin(new inkMargin(0.0, 0.0, 120.0, 0.0));
    detail.SetChildMargin(new inkMargin(0.0, 6.0, 0.0, 6.0));
    detail.Reparent(root);
    this.m_detail = detail;

    let news = new inkVerticalPanel();
    news.SetName(n"rn_news");
    news.SetAnchor(inkEAnchor.CenterLeft);
    news.SetAnchorPoint(new Vector2(0.0, 0.5));
    news.SetMargin(new inkMargin(120.0, 0.0, 0.0, 0.0));
    news.SetChildMargin(new inkMargin(0.0, 5.0, 0.0, 5.0));
    news.Reparent(root);
    this.m_news = news;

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
    // Every faction gets its full hierarchy before the player sees it, even if the first background pass hasn't
    // run yet (screen opened straight after loading) or a faction was added since the save was made.
    let director = NemesisDirector.Get(this.m_game);
    let core = RealNRAGESystem.Get(this.m_game);
    if IsDefined(director) && IsDefined(core) {
      director.EnsureRoster(core);
    }
    this.Fill();
    this.HideMenuBehind();
    this.m_root.SetVisible(true);
    this.m_root.SetOpacity(0.0);
    let anim = new inkAnimDef();
    let fade = new inkAnimTransparency();
    fade.SetStartTransparency(0.0);
    fade.SetEndTransparency(1.0);
    fade.SetDuration(0.2);
    anim.AddInterpolator(fade);
    this.m_fade = this.m_root.PlayAnimation(anim);
    this.Sound(n"ui_menu_onpress");
  }

  // Lift the screen to the top of the menu's widget tree and hide everything else there (the hub buttons, the time
  // skip, Database, the header). Hidden widgets take no mouse input. Close() shows them again.
  private func HideMenuBehind() -> Void {
    let top = this.m_root.GetParentWidget();
    while IsDefined(top) && IsDefined(top.GetParentWidget()) {
      top = top.GetParentWidget();
    }
    let topBox = top as inkCompoundWidget;
    if !IsDefined(topBox) {
      return;
    }
    if this.m_root.GetParentWidget() != topBox {
      this.m_root.Reparent(topBox);
    }
    ArrayClear(this.m_hidden);
    RNLog("gang screen: covering " + NameToString(topBox.GetName()) + " (" + NameToString(topBox.GetClassName()) + ", "
      + ToString(topBox.GetNumChildren()) + " children)");
    let i = 0;
    while i < topBox.GetNumChildren() {
      let w = topBox.GetWidgetByIndex(i);
      if IsDefined(w) && w != this.m_root && w.IsVisible() {
        w.SetVisible(false);
        ArrayPush(this.m_hidden, w);
      }
      i += 1;
    }
  }

  private func Sound(name: CName) -> Void {
    GameInstance.GetAudioSystem(this.m_game).Play(name);
  }

  public func Close() -> Void {
    if IsDefined(this.m_root) && this.m_root.IsVisible() {
      this.m_root.SetVisible(false);
      for w in this.m_hidden {
        if IsDefined(w) {
          w.SetVisible(true);
        }
      }
      ArrayClear(this.m_hidden);
      this.Sound(n"ui_menu_close");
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
    this.Sound(n"ui_menu_onpress");
    return true;
  }

  // One row per rank, head first; the fallen in a grey row at the bottom.
  private func Fill() -> Void {
    this.m_body.RemoveAllChildren();
    ArrayClear(this.m_cards);
    ArrayClear(this.m_cardIds);
    this.ShowDetail(null);
    let gang = this.m_gangs[this.m_gang];
    // The open gang's tab is shown pressed-in (disabled), the others clickable.
    let t = 0;
    while t < ArraySize(this.m_tabs) {
      this.m_tabs[t].SetDisabled(t == this.m_gang);
      t += 1;
    }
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
    this.FillNews(core, gang);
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
    card.SetName(StringToName("rn_card_" + ToString(r.id)));
    card.SetSize(new Vector2(330.0, r.hate > 0 || (!r.alive && r.fate != RNFate.Alive()) ? 110.0 : 72.0));
    card.SetInteractive(true);
    card.Reparent(row);
    card.RegisterToCallback(n"OnHoverOver", this, n"OnCardHover");
    card.RegisterToCallback(n"OnHoverOut", this, n"OnCardLeave");
    ArrayPush(this.m_cards, card);
    ArrayPush(this.m_cardIds, r.id);
    let bg = new inkRectangle();
    bg.SetAnchor(inkEAnchor.Fill);
    bg.SetTintColor(new Color(Cast<Uint8>(20u), Cast<Uint8>(16u), Cast<Uint8>(24u), Cast<Uint8>(255u)));
    bg.SetName(n"bg");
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
    if !r.alive && r.fate != RNFate.Alive() {
      let how = RNGangScreen.Text(StrUpper(RNFate.Label(r.fate)), 22, n"Regular", new Color(Cast<Uint8>(150u), Cast<Uint8>(150u), Cast<Uint8>(150u), Cast<Uint8>(255u)));
      how.SetHAlign(inkEHorizontalAlign.Center);
      how.Reparent(lines);
    } else if r.hate > 0 {
      let info = "HATES V " + ToString(r.hate) + "  BEATEN " + ToString(r.timesBeatenByV);
      if r.scars > 0 {
        info += "  SCARS " + ToString(r.scars);
      }
      let grudge = RNGangScreen.Text(info, 22, n"Regular", new Color(Cast<Uint8>(230u), Cast<Uint8>(90u), Cast<Uint8>(80u), Cast<Uint8>(255u)));
      grudge.SetHAlign(inkEHorizontalAlign.Center);
      grudge.Reparent(lines);
    }
  }

  protected cb func OnCardHover(evt: ref<inkPointerEvent>) -> Bool {
    let w = evt.GetCurrentTarget();
    let i = 0;
    while i < ArraySize(this.m_cards) {
      if this.m_cards[i] == w {
        let bg = (w as inkCompoundWidget).GetWidgetByIndex(0);
        bg.SetOpacity(1.0);
        bg.SetTintColor(new Color(Cast<Uint8>(60u), Cast<Uint8>(40u), Cast<Uint8>(55u), Cast<Uint8>(255u)));
        let core = RealNRAGESystem.Get(this.m_game);
        this.ShowDetail(core.FindRecord(this.m_cardIds[i]));
        this.Sound(n"ui_menu_hover");
      }
      i += 1;
    }
    return false;
  }

  protected cb func OnCardLeave(evt: ref<inkPointerEvent>) -> Bool {
    let w = evt.GetCurrentTarget() as inkCompoundWidget;
    if IsDefined(w) {
      let bg = w.GetWidgetByIndex(0);
      bg.SetOpacity(0.9);
      bg.SetTintColor(new Color(Cast<Uint8>(20u), Cast<Uint8>(16u), Cast<Uint8>(24u), Cast<Uint8>(255u)));
    }
    return false;
  }

  // The panel on the right: everything we know about the member under the mouse.
  private func ShowDetail(r: ref<NemesisRecord>) -> Void {
    if !IsDefined(this.m_detail) {
      return;
    }
    this.m_detail.RemoveAllChildren();
    if !IsDefined(r) {
      return;
    }
    let colour = r.alive ? RNRules.RankColor(r.rank) : new Color(Cast<Uint8>(130u), Cast<Uint8>(130u), Cast<Uint8>(130u), Cast<Uint8>(255u));
    let white = new Color(Cast<Uint8>(225u), Cast<Uint8>(225u), Cast<Uint8>(225u), Cast<Uint8>(255u));
    let red = new Color(Cast<Uint8>(230u), Cast<Uint8>(90u), Cast<Uint8>(80u), Cast<Uint8>(255u));
    RNGangScreen.Text(r.Name(), 46, n"Semi-Bold", colour).Reparent(this.m_detail);
    RNGangScreen.Text(StrUpper(RNRules.Title(r.gang, r.rank)) + "  ·  " + StrUpper(RNRules.FactionName(r.gang)), 28, n"Medium", colour).Reparent(this.m_detail);
    if !r.alive {
      RNGangScreen.Text(r.fate == RNFate.Alive() ? "Dead." : "Gone: " + RNFate.Label(r.fate) + ".", 30, n"Regular", white).Reparent(this.m_detail);
    } else if r.hate == 0 {
      RNGangScreen.Text("Has never crossed V.", 30, n"Regular", white).Reparent(this.m_detail);
    } else {
      RNGangScreen.Text("Hatred for V: " + ToString(r.hate) + " / 100", 30, n"Regular", red).Reparent(this.m_detail);
      RNGangScreen.Text("Beaten by V: " + ToString(r.timesBeatenByV) + "    Cheated death: " + ToString(r.scars), 30, n"Regular", white).Reparent(this.m_detail);
      let status = "Licking their wounds.";
      if r.state == RNState.Hunting() {
        status = "Hunting V right now.";
      } else {
        let core = RealNRAGESystem.Get(this.m_game);
        let hours = (r.returnAt - core.Now()) / RNRules.Hour();
        status = hours <= 0.0 ? "Ready to come for V." : "Comes for V in about " + FloatToStringPrec(hours, 0) + " h.";
      }
      RNGangScreen.Text(status, 30, n"Regular", white).Reparent(this.m_detail);
    }
    if r.alive && r.rank < RNRules.MaxRank() {
      let core = RealNRAGESystem.Get(this.m_game);
      let open = RNRules.Seats(r.rank + 1) - core.CountAt(r.gang, r.rank + 1);
      RNGangScreen.Text(open > 0 ? "A seat above is open." : "No seat above: waiting for one to open.", 26, n"Regular", white).Reparent(this.m_detail);
    }
  }

  // The latest things that happened to this faction while V wasn't looking, newest first.
  private func FillNews(core: ref<RealNRAGESystem>, gang: CName) -> Void {
    if !IsDefined(this.m_news) {
      return;
    }
    this.m_news.RemoveAllChildren();
    let grey = new Color(Cast<Uint8>(200u), Cast<Uint8>(200u), Cast<Uint8>(200u), Cast<Uint8>(255u));
    RNGangScreen.Text("ON THE STREETS", 34, n"Medium", RNRules.RankColor(5)).Reparent(this.m_news);
    let events = core.Events();
    let now = core.Now();
    let shown = 0;
    let i = ArraySize(events) - 1;
    while i >= 0 && shown < 10 {
      let e = events[i];
      if Equals(e.gang, gang) || Equals(e.other, gang) {
        let line = RNGangScreen.EventText(core, e);
        if NotEquals(line, "") {
          let hours = Cast<Int32>((now - e.time) / RNRules.Hour());
          let when = hours < 1 ? "Just now" : (hours < 48 ? ToString(hours) + " h ago" : ToString(hours / 24) + " days ago");
          let t = RNGangScreen.Text(when + ":  " + line, 26, n"Regular", grey);
          t.SetWrapping(true, 760.0);
          t.Reparent(this.m_news);
          shown += 1;
        }
      }
      i -= 1;
    }
    if shown == 0 {
      RNGangScreen.Text("Quiet, for now.", 26, n"Regular", grey).Reparent(this.m_news);
    }
  }

  public static func EventText(core: ref<RealNRAGESystem>, e: ref<RNEvent>) -> String {
    let a = core.FindRecord(e.recId);
    let b = core.FindRecord(e.otherRecId);
    if !IsDefined(a) {
      return "";
    }
    switch e.kind {
      case RNEventKind.FeudKill():
        return IsDefined(b) ? a.Name() + " (" + RNRules.FactionName(a.gang) + ") killed " + b.Name() + " of the " + RNRules.FactionName(b.gang) + "." : "";
      case RNEventKind.FeudWon():
        return IsDefined(b) ? a.Name() + " (" + RNRules.FactionName(a.gang) + ") beat " + b.Name() + " of the " + RNRules.FactionName(b.gang) + "." : "";
      case RNEventKind.Arrest():
        return "NCPD arrested " + a.Name() + ".";
      case RNEventKind.StepUp():
        return a.Name() + " stepped up to " + RNRules.Title(e.gang, e.rank) + ".";
      case RNEventKind.Died():
        return a.Name() + " (" + RNRules.Title(e.gang, e.rank) + ") died.";
    }
    return "";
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
