import RealNRAGE.Core.*
import RealNRAGE.UI.*
import Codeware.UI.*

// GANGS and WORLD buttons on the game's main menu screen (Cyberware, Inventory, Map, Character, Journal), after
// Journal, opening the mod's menu screen (UI/MenuScreen.reds) on that page. One hook per file: delete this file
// alone if it breaks.
@addField(MenuHubLogicController)
private let m_rnButtons: array<ref<HubLinkButton>>;

@addField(MenuHubLogicController)
private let m_rnScreen: ref<RNMenuScreen>;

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
  this.RNAddButton(row, root, journal, n"rn_gangs", "GANGS", n"ico_journal", n"OnRNGangsClick");
  this.RNAddButton(row, root, journal, n"rn_world", "WORLD", n"ico_map", n"OnRNWorldClick");
  if IsDefined(row) {
    this.RNFitRow(row);
  }
  let screen = new RNMenuScreen();
  screen.Build(root, GetGameInstance());
  this.m_rnScreen = screen;
  return r;
}

@addMethod(MenuHubLogicController)
private func RNAddButton(row: ref<inkCompoundWidget>, root: ref<inkCompoundWidget>, like: ref<inkWidget>, name: CName,
    text: String, icon: CName, callback: CName) -> Void {
  let button = HubLinkButton.Create();
  button.SetName(name);
  button.SetText(text);
  button.SetIcon(icon);
  button.GetRootWidget().SetSize(like.GetSize());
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

// Seven buttons don't fit the row at the game's 600 width. Narrow every button instead of scaling the row: a scaled
// row draws the buttons away from where the game thinks they are, and the pop-out menus (Backpack / Crafting,
// Gallery / Shards / Tarot) open at the unscaled spots (play test 2026-12-04 22:11).
@addMethod(MenuHubLogicController)
private func RNFitRow(row: ref<inkCompoundWidget>) -> Void {
  let n = row.GetNumChildren();
  if n <= 5 {
    return;
  }
  // The five game buttons span about 3000 units; keep the row that wide.
  let width = MinF(600.0, 3000.0 / Cast<Float>(n));
  let i = 0;
  while i < n {
    let b = row.GetWidgetByIndex(i);
    b.SetSize(new Vector2(width, b.GetHeight()));
    i += 1;
  }
  RNLog("hub menu: " + ToString(n) + " buttons, each " + FloatToStringPrec(width, 0) + " wide");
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
