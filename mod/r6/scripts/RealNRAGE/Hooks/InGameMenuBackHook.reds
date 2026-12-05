import RealNRAGE.Core.*

// Esc / B on the GANGS / WORLD / CONTACTS screen: the game's menu controller turns every back press into "go back",
// which on the main menu closes the whole menu. While the mod's screen is open (or this press just closed it), skip
// that so the press only takes V back to the main menu, like the game's own Inventory or Character screens.
// One hook per file: delete this file alone if it breaks.
@wrapMethod(gameuiInGameMenuGameController)
protected cb func OnHandleMenuInput(evt: ref<inkPointerEvent>) -> Bool {
  if evt.IsAction(n"back") {
    let player = this.GetPlayerControlledObject();
    if IsDefined(player) {
      let core = RealNRAGESystem.Get(player.GetGame());
      if IsDefined(core) && core.MenuScreenOwnsBack(evt) {
        return true;
      }
    }
  }
  return wrappedMethod(evt);
}
