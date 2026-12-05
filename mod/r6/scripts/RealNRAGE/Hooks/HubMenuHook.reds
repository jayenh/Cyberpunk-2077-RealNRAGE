import RealNRAGE.Core.*
import RealNRAGE.UI.*
import Codeware.UI.*

// GANGS and WORLD buttons on the game's main menu screen, opening the mod's menu screen (UI/MenuScreen.reds) on that
// page. They sit in their own row at the bottom centre, between SKIP TIME and DATABASE, and the game's own button row
// is left exactly as the game builds it: the game opens its pop-out menus (Backpack / Crafting, Gallery / Shards /
// Tarot) at fixed spots, so any change to that row (scaling it, narrowing or adding buttons) puts them out of line
// (play tests 2026-12-04 22:11 and 22:55). One hook per file: delete this file alone if it breaks.
@addField(MenuHubLogicController)
private let m_rnButtons: array<ref<HubLinkButton>>;

@addField(MenuHubLogicController)
private let m_rnScreen: ref<RNMenuScreen>;

@addField(MenuHubLogicController)
private let m_rnRow: wref<inkWidget>;

// The game hides its own buttons (m_menuObject) when the hub opens a menu (MAP, INVENTORY...); ours sit on the hub's
// root, so they are hidden with them (play test 13:25: GANGS and WORLD showed on the map).
@wrapMethod(MenuHubLogicController)
public final func SetActive(isActive: Bool) -> Void {
  // Our screen first: closing it shows the hub widgets it hid, which the game then hides again.
  if !isActive && IsDefined(this.m_rnScreen) && this.m_rnScreen.IsOpen() {
    this.m_rnScreen.Close();
  }
  wrappedMethod(isActive);
  if IsDefined(this.m_rnRow) {
    this.m_rnRow.SetVisible(isActive);
  }
}

@wrapMethod(MenuHubLogicController)
protected cb func OnInitialize() -> Bool {
  let r = wrappedMethod();
  let journal = inkWidgetRef.Get(this.m_btnJournal);
  if !IsDefined(journal) {
    RNLog("hub menu: no Journal button found");
    return r;
  }
  let row = journal.GetParentWidget() as inkCompoundWidget;
  let root = this.GetRootCompoundWidget();
  RNLog("hub menu: Journal " + NameToString(journal.GetName()) + " size " + FloatToStringPrec(journal.GetWidth(), 0) + "x"
    + FloatToStringPrec(journal.GetHeight(), 0) + ", root " + NameToString(root.GetName()) + " "
    + FloatToStringPrec(root.GetWidth(), 0) + "x" + FloatToStringPrec(root.GetHeight(), 0));
  // A canvas with every button placed by its own margin: in a horizontal panel the button art was drawn as wide as its
  // slot plus the gap, so the buttons touched whatever gap was set (James 19:25).
  let own = new inkCanvas();
  own.SetName(n"rn_hub_buttons");
  own.SetAnchor(inkEAnchor.TopLeft);
  own.SetMargin(new inkMargin(RNHub.Left(), RNHub.Top(), 0.0, 0.0));
  own.SetSize(new Vector2(3.0 * RNHub.ButtonWidth() + 2.0 * RNHub.Gap(), journal.GetHeight() + RNHub.RowDrop()));
  own.Reparent(root);
  this.m_rnRow = own;
  this.RNAddButton(own, root, journal, n"rn_gangs", "GANGS", n"ico_journal", n"OnRNGangsClick");
  this.RNAddButton(own, root, journal, n"rn_world", "WORLD", n"ico_map", n"OnRNWorldClick");
  this.RNAddButton(own, root, journal, n"rn_contacts", "CONTACTS", n"ico_journal", n"OnRNContactsClick");
  // SETTINGS: below the row of three, the same size, centred under the middle one (James 22:32).
  this.RNAddButton(own, root, journal, n"rn_settings", "SETTINGS", n"ico_journal", n"OnRNSettingsClick", 1, true);
  RNLog("hub menu: GANGS / WORLD / CONTACTS in their own row at " + FloatToStringPrec(RNHub.Left(), 0) + "," + FloatToStringPrec(RNHub.Top(), 0)
    + "; game row untouched (" + (IsDefined(row) ? ToString(row.GetNumChildren()) : "?") + " buttons)");
  let screen = new RNMenuScreen();
  screen.Build(root, GetGameInstance());
  this.m_rnScreen = screen;
  return r;
}

@addMethod(MenuHubLogicController)
private func RNAddButton(row: ref<inkCompoundWidget>, root: ref<inkCompoundWidget>, like: ref<inkWidget>, name: CName,
    text: String, icon: CName, callback: CName, opt slot: Int32, opt below: Bool) -> Void {
  let button = HubLinkButton.Create();
  button.SetName(name);
  button.SetText(text);
  button.SetIcon(icon);
  button.GetRootWidget().SetSize(new Vector2(RNHub.ButtonWidth(), like.GetHeight()));
  button.GetRootWidget().SetAnchor(inkEAnchor.TopLeft);
  button.GetRootWidget().SetMargin(new inkMargin(Cast<Float>(below ? slot : ArraySize(this.m_rnButtons)) * (RNHub.ButtonWidth() + RNHub.Gap()), below ? RNHub.RowDrop() : 0.0, 0.0, 0.0));
  button.Reparent(IsDefined(row) ? row : root);
  button.RegisterToCallback(n"OnBtnClick", this, callback);
  ArrayPush(this.m_rnButtons, button);
  // Pad: the game's buttons may be picked out by focus support; give ours the same, and log Journal's controllers
  // (a native navigation controller there would be the next thing to copy).
  let broot = button.GetRootWidget();
  broot.SetSupportFocus(like.CanSupportFocus());
  let names = "";
  for c in like.GetControllers() {
    if IsDefined(c) {
      names += NameToString(c.GetClassName()) + " ";
    }
  }
  RNLog("hub menu: " + text + " copies Journal: focus " + ToString(like.CanSupportFocus()) + ", controllers " + names);
}

// 19:51 James screenshot (2560x1440): the art draws ~495 wide whatever size is set, ~200 left and ~75 above its margin, so pitch 600 and
// the row sits in the empty band between the game's button row and SKIP TIME, centred. Older note: where the mod's three hub buttons go, in the hub's 3840x2160 space: the empty stretch at the bottom between SKIP TIME
// (ends near x 1360) and DATABASE (starts near x 2870): three buttons of 410 and two gaps of 45 (the button art overhangs its width by about 30) sit centred in that gap with room either side (James 18:53: they touched each other and DATABASE at 440/30); y level with them.
public abstract class RNHub {
  public static func Left() -> Float { return 1272.0; }
  public static func Top() -> Float { return 1370.0; }
  public static func ButtonWidth() -> Float { return 410.0; }
  public static func Gap() -> Float { return 190.0; }
  // How far the SETTINGS row sits below the first row (button art ~100 high plus a gap).
  public static func RowDrop() -> Float { return 150.0; }
}

@addMethod(MenuHubLogicController)
protected cb func OnRNGangsClick(widget: wref<inkWidget>) -> Bool {
  if IsDefined(this.m_rnScreen) {
    this.m_rnScreen.Open(0);
  }
  return true;
}

@addMethod(MenuHubLogicController)
protected cb func OnRNWorldClick(widget: wref<inkWidget>) -> Bool {
  if IsDefined(this.m_rnScreen) {
    this.m_rnScreen.Open(1);
  }
  return true;
}

@addMethod(MenuHubLogicController)
protected cb func OnRNContactsClick(widget: wref<inkWidget>) -> Bool {
  if IsDefined(this.m_rnScreen) {
    this.m_rnScreen.Open(2);
  }
  return true;
}

@addMethod(MenuHubLogicController)
protected cb func OnRNSettingsClick(widget: wref<inkWidget>) -> Bool {
  if IsDefined(this.m_rnScreen) {
    this.m_rnScreen.Open(3);
  }
  return true;
}

@addMethod(MenuHubLogicController)
public func RNScreenOpen() -> Bool {
  return IsDefined(this.m_rnScreen) && this.m_rnScreen.IsOpen();
}

@addMethod(MenuHubLogicController)
public func RNCloseScreen() -> Void {
  if IsDefined(this.m_rnScreen) {
    this.m_rnScreen.Close();
  }
}

@addMethod(MenuHubLogicController)
public func RNSetHints(hints: wref<ButtonHints>, root: wref<inkWidget>) -> Void {
  if IsDefined(this.m_rnScreen) {
    this.m_rnScreen.SetHints(hints, root);
  }
}

// Keyboard / pad input from the hub's global handler (Hooks/HubBackHook.reds). True if the mod used it.
@addMethod(MenuHubLogicController)
public func RNHandleInput(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(this.m_rnScreen) {
    return false;
  }
  if this.m_rnScreen.IsOpen() {
    return this.m_rnScreen.HandleInput(evt);
  }
  // The back press that just closed the screen must not also close the menu.
  if evt.IsAction(n"back") {
    let core = RealNRAGESystem.Get(this.m_rnScreen.Game());
    if IsDefined(core) && core.MenuScreenOwnsBack(evt) {
      return true;
    }
  }
  // On the hub: LT opens GANGS, RT opens WORLD.
  if evt.IsAction(n"prior_sub_menu") {
    this.m_rnScreen.Open(0);
    return true;
  }
  if evt.IsAction(n"next_sub_menu") {
    this.m_rnScreen.Open(1);
    return true;
  }
  return false;
}

@addMethod(MenuHubLogicController)
public func RNSetFluff(fluff: wref<inkWidget>) -> Void {
  if IsDefined(this.m_rnScreen) {
    this.m_rnScreen.SetFluff(fluff);
  }
}
