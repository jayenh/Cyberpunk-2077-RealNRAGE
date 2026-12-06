module RealNRAGE.UI
import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// The mod's own section of the game's main menu: three pages, GANGS (each faction's pyramid), WORLD (the feed of
// what happened off screen) and CONTACTS (crew, people V knows, leads, deals, messages), opened from the GANGS and WORLD buttons on the hub (Hooks/HubMenuHook.reds) and switched
// with the tabs at the top, like the game's own menus. Everything is laid out in the game's 3840x2160 menu space
// and must fit it: pages scale their content down rather than run off screen.
//
// While open, the hub's own widgets are hidden (nothing behind takes the mouse) except the background fluff, so the
// game's red menu background shows through.
public class RNMenuScreen extends IScriptable {
  private let m_root: ref<inkCanvas>;
  private let m_shade: ref<inkRectangle>;
  private let m_game: GameInstance;
  private let m_pages: array<ref<RNTab>>;
  private let m_filters: array<ref<RNTab>>;
  private let m_filterRow: ref<inkHorizontalPanel>;
  private let m_content: ref<inkCanvas>;
  // The hub's button hint bar (kept visible; the screen sets its own hints while open).
  private let m_hints: wref<ButtonHints>;
  private let m_hintsRoot: wref<inkWidget>;
  private let m_gangPage: ref<RNGangPage>;
  private let m_worldPage: ref<RNWorldPage>;
  private let m_contactsPage: ref<RNContactsPage>;
  private let m_gangs: array<CName>;
  // 0 GANGS, 1 WORLD, 2 CONTACTS, 3 SETTINGS (the contacts page with only the settings rows).
  private let m_page: Int32;
  // GANGS: index into m_gangs. WORLD: -1 = all factions, else index into m_gangs.
  private let m_gang: Int32;
  private let m_worldGang: Int32;
  private let m_fluff: wref<inkWidget>;
  private let m_hidden: array<wref<inkWidget>>;
  private let m_fade: ref<inkAnimProxy>;

  public static func Width() -> Float { return 3840.0; }
  public static func ContentTop() -> Float { return 330.0; }
  public static func ContentHeight() -> Float { return 1660.0; }

  public func Build(parent: wref<inkCompoundWidget>, game: GameInstance) -> Void {
    this.m_game = game;
    this.m_gangs = RNRules.NemesisFactions();
    this.m_worldGang = -1;

    let root = new inkCanvas();
    root.SetName(n"RealNRAGE_MenuScreen");
    root.SetAnchor(inkEAnchor.Fill);
    root.SetInteractive(true);
    root.SetVisible(false);
    root.Reparent(parent);
    this.m_root = root;

    // Darkens the hub's background fluff a little so text reads; fully dark if the fluff could not be kept.
    this.m_shade = RNUi.Rect(root, RNUi.Dark(), 0.55);
    // A faint red wash from the top, like the game's menu backgrounds.
    let wash = new inkRectangle();
    wash.SetAnchor(inkEAnchor.TopFillHorizontaly);
    wash.SetSize(new Vector2(RNMenuScreen.Width(), 320.0));
    wash.SetTintColor(RNUi.PanelRed());
    wash.SetOpacity(0.25);
    wash.Reparent(root);

    // Page tabs, centred at the top.
    let nav = new inkHorizontalPanel();
    nav.SetAnchor(inkEAnchor.TopCenter);
    nav.SetAnchorPoint(new Vector2(0.5, 0.0));
    nav.SetMargin(new inkMargin(0.0, 60.0, 0.0, 0.0));
    nav.SetChildMargin(new inkMargin(30.0, 0.0, 30.0, 0.0));
    nav.Reparent(root);
    ArrayPush(this.m_pages, this.Listen(RNTab.Create(nav, n"rn_page_0", "Gangs", 56, 360.0)));
    ArrayPush(this.m_pages, this.Listen(RNTab.Create(nav, n"rn_page_1", "World", 56, 360.0)));
    ArrayPush(this.m_pages, this.Listen(RNTab.Create(nav, n"rn_page_2", "Contacts", 56, 420.0)));
    ArrayPush(this.m_pages, this.Listen(RNTab.Create(nav, n"rn_page_3", "Settings", 56, 420.0)));
    RNUi.Line(root, 140.0, 172.0, RNMenuScreen.Width() - 280.0, RNUi.Red(), 0.35);

    // Faction filter tabs (rebuilt per page: WORLD adds ALL).
    let filters = new inkHorizontalPanel();
    filters.SetAnchor(inkEAnchor.TopCenter);
    filters.SetAnchorPoint(new Vector2(0.5, 0.0));
    filters.SetMargin(new inkMargin(0.0, 196.0, 0.0, 0.0));
    filters.SetChildMargin(new inkMargin(4.0, 0.0, 4.0, 0.0));
    filters.Reparent(root);
    this.m_filterRow = filters;

    let content = new inkCanvas();
    // Centred, so a menu space that is not exactly 3840 wide still has the content in the middle.
    content.SetAnchor(inkEAnchor.TopCenter);
    content.SetAnchorPoint(new Vector2(0.5, 0.0));
    content.SetMargin(new inkMargin(0.0, RNMenuScreen.ContentTop(), 0.0, 0.0));
    content.SetSize(new Vector2(RNMenuScreen.Width(), RNMenuScreen.ContentHeight()));
    content.Reparent(root);
    this.m_content = content;

    this.m_gangPage = new RNGangPage();
    this.m_gangPage.Build(content, game);
    this.m_worldPage = new RNWorldPage();
    this.m_worldPage.Build(content, game, this);
    this.m_contactsPage = new RNContactsPage();
    this.m_contactsPage.Build(content, game);
  }

  // Lets the hub hand over its background widget so it stays visible behind the screen.
  public func SetFluff(fluff: wref<inkWidget>) -> Void {
    this.m_fluff = fluff;
  }

  // The hub's hint bar: kept visible behind the screen; shows the right keys or pad buttons by itself.
  public func SetHints(hints: wref<ButtonHints>, root: wref<inkWidget>) -> Void {
    this.m_hints = hints;
    this.m_hintsRoot = root;
    this.HubHints();
  }

  // The hub's own hints, plus the pad shortcuts to GANGS and WORLD.
  private func HubHints() -> Void {
    if !IsDefined(this.m_hints) {
      return;
    }
    this.m_hints.ClearButtonHints();
    this.m_hints.AddButtonHint(n"prior_sub_menu", "Gangs");
    this.m_hints.AddButtonHint(n"next_sub_menu", "World");
    this.m_hints.AddButtonHint(n"back", GetLocalizedText("Common-Access-Close"));
    this.m_hints.AddButtonHint(n"select", GetLocalizedText("UI-ScriptExports-Select0"));
  }

  private func ScreenHints() -> Void {
    if !IsDefined(this.m_hints) {
      return;
    }
    this.m_hints.ClearButtonHints();
    let names: array<String> = ["Gangs", "World", "Contacts", "Settings"];
    if this.m_page > 0 {
      this.m_hints.AddButtonHint(n"prior_menu", names[this.m_page - 1]);
    }
    if this.m_page < 3 {
      this.m_hints.AddButtonHint(n"next_menu", names[this.m_page + 1]);
    }
    if this.m_page < 2 {
      this.m_hints.AddButtonHint(n"prior_sub_menu", "Previous faction");
      this.m_hints.AddButtonHint(n"next_sub_menu", "Next faction");
    } else {
      this.m_hints.AddButtonHint(n"select", GetLocalizedText("UI-ScriptExports-Select0"));
      if this.m_page == 2 {
        this.m_hints.AddButtonHint(n"prior_sub_menu", "Previous box");
        this.m_hints.AddButtonHint(n"next_sub_menu", "Next box");
      }
    }
    this.m_hints.AddButtonHint(n"back", GetLocalizedText("Common-Access-Close"));
  }

  // Keyboard / pad, from the hub's global input handler. True if used.
  public func HandleInput(evt: ref<inkPointerEvent>) -> Bool {
    if this.m_page >= 2 && this.m_contactsPage.IsConfirming() {
      this.m_contactsPage.ConfirmInput(evt);
      return true;
    }
    if evt.IsAction(n"back") {
      let core = RealNRAGESystem.Get(this.m_game);
      if IsDefined(core) {
        core.MarkMenuBack(evt);
      }
      this.Close();
      return true;
    }
    if evt.IsAction(n"prior_menu") || evt.IsAction(n"next_menu") {
      let page = Clamp(this.m_page + (evt.IsAction(n"prior_menu") ? -1 : 1), 0, 3);
      if page != this.m_page {
        this.ShowPage(page);
        this.Sound(n"ui_menu_onpress");
      }
      return true;
    }
    // "select" is pad A and also the left mouse button: rows take mouse clicks themselves (ContactsPage).
    if this.m_page >= 2 && evt.IsAction(n"select") {
      return this.m_contactsPage.PadSelect();
    }
    if evt.IsAction(n"prior_sub_menu") || evt.IsAction(n"next_sub_menu") {
      if this.m_page == 2 {
        this.m_contactsPage.StepFocus(evt.IsAction(n"prior_sub_menu") ? -1 : 1);
        return true;
      }
      if this.m_page >= 2 {
        return true;
      }
      this.StepFaction(evt.IsAction(n"prior_sub_menu") ? -1 : 1);
      return true;
    }
    let dx = evt.IsAction(n"left_button") ? -1 : (evt.IsAction(n"right_button") ? 1 : 0);
    let dy = evt.IsAction(n"up_button") ? -1 : (evt.IsAction(n"down_button") ? 1 : 0);
    if dx != 0 || dy != 0 {
      if this.m_page == 0 {
        this.m_gangPage.Move(dx, dy);
      } else if this.m_page >= 2 {
        if dx != 0 && this.m_page == 2 {
          this.m_contactsPage.PageFocus(dx);
        } else {
          this.m_contactsPage.Move(dy);
        }
      } else if dy != 0 {
        this.m_worldPage.Page(dy);
      } else {
        this.StepFaction(dx);
      }
      return true;
    }
    return false;
  }

  // Next / previous faction tab, wrapping; on WORLD, ALL sits before the first faction.
  private func StepFaction(step: Int32) -> Void {
    let n = ArraySize(this.m_gangs);
    if this.m_page == 0 {
      this.m_gang = (this.m_gang + step + n) % n;
      this.Refresh();
    } else {
      // -1 (ALL) .. n-1, then n (FALLEN)
      let i = this.m_worldGang + 1;
      i = (i + step + n + 2) % (n + 2);
      this.m_worldGang = i - 1;
      this.Refresh();
    }
    this.Sound(n"ui_menu_hover");
  }

  private func Listen(t: ref<RNTab>) -> ref<RNTab> {
    t.root.RegisterToCallback(n"OnRelease", this, n"OnTabRelease");
    t.root.RegisterToCallback(n"OnHoverOver", this, n"OnTabHover");
    t.root.RegisterToCallback(n"OnHoverOut", this, n"OnTabOut");
    return t;
  }

  public func Game() -> GameInstance {
    return this.m_game;
  }

  public func IsOpen() -> Bool {
    return IsDefined(this.m_root) && this.m_root.IsVisible();
  }

  // page: 0 GANGS, 1 WORLD.
  public func Open(page: Int32) -> Void {
    if !IsDefined(this.m_root) {
      return;
    }
    // Every faction has its full hierarchy before the player sees it.
    let director = NemesisDirector.Get(this.m_game);
    let core = RealNRAGESystem.Get(this.m_game);
    if IsDefined(director) && IsDefined(core) {
      director.EnsureRoster(core);
    }
    if !this.IsOpen() {
      this.HideMenuBehind();
    }
    if IsDefined(core) {
      core.SetMenuScreenOpen(true);
    }
    this.ShowPage(page);
    if !this.m_root.IsVisible() {
      this.m_root.SetVisible(true);
      this.m_root.SetOpacity(0.0);
      let anim = new inkAnimDef();
      let fade = new inkAnimTransparency();
      fade.SetStartTransparency(0.0);
      fade.SetEndTransparency(1.0);
      fade.SetDuration(0.2);
      anim.AddInterpolator(fade);
      this.m_fade = this.m_root.PlayAnimation(anim);
    }
    this.Sound(n"ui_menu_onpress");
  }

  public func Close() -> Void {
    let core = RealNRAGESystem.Get(this.m_game);
    if IsDefined(core) {
      core.SetMenuScreenOpen(false);
    }
    if this.IsOpen() {
      this.m_root.SetVisible(false);
      for w in this.m_hidden {
        if IsDefined(w) {
          w.SetVisible(true);
        }
      }
      ArrayClear(this.m_hidden);
      this.HubHints();
      this.Sound(n"ui_menu_close");
    }
  }

  private func ShowPage(page: Int32) -> Void {
    this.m_page = page;
    this.ScreenHints();
    let i = 0;
    while i < ArraySize(this.m_pages) {
      this.m_pages[i].Select(i == page);
      i += 1;
    }
    this.BuildFilters();
    this.Refresh();
  }

  private func BuildFilters() -> Void {
    this.m_filterRow.RemoveAllChildren();
    ArrayClear(this.m_filters);
    if this.m_page >= 2 {
      return;
    }
    if this.m_page == 1 {
      ArrayPush(this.m_filters, this.Listen(RNTab.Create(this.m_filterRow, n"rn_filter_all", "All", 32, 200.0)));
    }
    let i = 0;
    while i < ArraySize(this.m_gangs) {
      let t = RNTab.Create(this.m_filterRow, StringToName("rn_filter_" + ToString(i)), RNRules.FactionName(this.m_gangs[i]), 32, 244.0);
      ArrayPush(this.m_filters, this.Listen(t));
      i += 1;
    }
    // WORLD's last tab: V's fallen enemies and their stories (index = number of factions).
    if this.m_page == 1 {
      ArrayPush(this.m_filters, this.Listen(RNTab.Create(this.m_filterRow, n"rn_filter_fallen", "Fallen", 32, 200.0)));
    }
  }

  // Redraws the open page for the selected faction and marks its filter tab.
  public func Refresh() -> Void {
    let selected = this.m_page == 1 ? this.m_worldGang : this.m_gang;
    let offset = this.m_page == 1 ? 1 : 0;
    let i = 0;
    while i < ArraySize(this.m_filters) {
      this.m_filters[i].Select(i - offset == selected);
      i += 1;
    }
    this.m_gangPage.SetVisible(this.m_page == 0);
    this.m_worldPage.SetVisible(this.m_page == 1);
    this.m_contactsPage.SetVisible(this.m_page >= 2);
    this.m_contactsPage.SetSettingsMode(this.m_page == 3);
    if this.m_page >= 2 {
      this.m_contactsPage.Fill();
    } else if this.m_page == 0 {
      this.m_gangPage.Fill(this.m_gangs[this.m_gang]);
    } else {
      if selected >= ArraySize(this.m_gangs) {
        this.m_worldPage.FillFallen();
      } else {
        this.m_worldPage.Fill(selected >= 0 ? this.m_gangs[selected] : n"");
      }
    }
  }

  // WORLD's standings list picks a faction filter too.
  public func PickWorldGang(index: Int32) -> Void {
    this.m_worldGang = index;
    this.Refresh();
    this.Sound(n"ui_menu_onpress");
  }

  private func FindTab(w: wref<inkWidget>) -> ref<RNTab> {
    for t in this.m_pages {
      if t.root == w { return t; }
    }
    for t in this.m_filters {
      if t.root == w { return t; }
    }
    return null;
  }

  protected cb func OnTabHover(evt: ref<inkPointerEvent>) -> Bool {
    let t = this.FindTab(evt.GetCurrentTarget());
    if IsDefined(t) {
      t.Hover(true);
      this.Sound(n"ui_menu_hover");
    }
    return false;
  }

  protected cb func OnTabOut(evt: ref<inkPointerEvent>) -> Bool {
    let t = this.FindTab(evt.GetCurrentTarget());
    if IsDefined(t) {
      t.Hover(false);
    }
    return false;
  }

  protected cb func OnTabRelease(evt: ref<inkPointerEvent>) -> Bool {
    if !evt.IsAction(n"click") {
      return false;
    }
    let name = NameToString(evt.GetCurrentTarget().GetName());
    if StrBeginsWith(name, "rn_page_") {
      let page = StringToInt(StrAfterFirst(name, "rn_page_"));
      if page != this.m_page {
        this.ShowPage(page);
        this.Sound(n"ui_menu_onpress");
      }
    } else if Equals(name, "rn_filter_all") {
      this.PickWorldGang(-1);
    } else if Equals(name, "rn_filter_fallen") {
      this.PickWorldGang(ArraySize(this.m_gangs));
    } else if StrBeginsWith(name, "rn_filter_") {
      let i = StringToInt(StrAfterFirst(name, "rn_filter_"));
      if this.m_page == 1 {
        this.PickWorldGang(i);
      } else {
        this.m_gang = i;
        this.Refresh();
        this.Sound(n"ui_menu_onpress");
      }
    }
    return true;
  }

  private func Sound(name: CName) -> Void {
    GameInstance.GetAudioSystem(this.m_game).Play(name);
  }

  // Hide every visible widget of the menu except the paths down to this screen and to the hub's background fluff.
  // Hidden widgets take no mouse input; Close() shows them again.
  private func HideMenuBehind() -> Void {
    ArrayClear(this.m_hidden);
    let top: wref<inkWidget> = this.m_root;
    while IsDefined(top.GetParentWidget()) {
      top = top.GetParentWidget();
    }
    let box = top as inkCompoundWidget;
    if !IsDefined(box) {
      return;
    }
    let kept = this.Prune(box, 0);
    this.m_shade.SetOpacity(kept ? 0.55 : 0.96);
    RNLog("menu screen: hid " + ToString(ArraySize(this.m_hidden)) + " widgets, fluff " + (kept ? "kept" : "not found")
      + ", screen size " + FloatToStringPrec(this.m_root.GetParentWidget().GetWidth(), 0) + "x"
      + FloatToStringPrec(this.m_root.GetParentWidget().GetHeight(), 0));
  }

  // Returns true if a background widget was kept somewhere under box.
  private func Prune(box: wref<inkCompoundWidget>, depth: Int32) -> Bool {
    let kept = false;
    let i = 0;
    while i < box.GetNumChildren() {
      let w = box.GetWidgetByIndex(i);
      if IsDefined(w) && w.IsVisible() && w != this.m_root {
        if this.IsBackground(w) {
          kept = true;
          if depth < 3 {
            RNLog("menu screen: keep " + RNMenuScreen.Describe(w));
          }
        } else if RNMenuScreen.Contains(w, this.m_root) || RNMenuScreen.Contains(w, this.m_fluff)
            || RNMenuScreen.Contains(w, this.m_hintsRoot) {
          if this.Prune(w as inkCompoundWidget, depth + 1) {
            kept = true;
          }
        } else {
          if depth < 3 {
            RNLog("menu screen: hide " + RNMenuScreen.Describe(w));
          }
          w.SetVisible(false);
          ArrayPush(this.m_hidden, w);
        }
      }
      i += 1;
    }
    return kept;
  }

  private func IsBackground(w: wref<inkWidget>) -> Bool {
    if IsDefined(this.m_fluff) && w == this.m_fluff {
      return true;
    }
    if IsDefined(this.m_hintsRoot) && w == this.m_hintsRoot {
      return true;
    }
    let n = StrLower(NameToString(w.GetName()));
    // By name too: the 22:18 log shows the hub's widgets as bgFluff and button_hints.
    return StrContains(n, "fluff") || Equals(n, "background") || Equals(n, "bg") || Equals(n, "button_hints");
  }

  // Is target w itself or somewhere below it?
  private static func Contains(w: wref<inkWidget>, target: wref<inkWidget>) -> Bool {
    let p = target;
    while IsDefined(p) {
      if p == w {
        return true;
      }
      p = p.GetParentWidget();
    }
    return false;
  }

  private static func Describe(w: wref<inkWidget>) -> String {
    return NameToString(w.GetName()) + " (" + NameToString(w.GetClassName()) + ")";
  }
}
