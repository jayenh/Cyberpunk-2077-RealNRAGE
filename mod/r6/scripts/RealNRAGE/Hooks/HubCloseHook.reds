import RealNRAGE.Core.*

// If the menu closes some other way while the GANGS/WORLD screen is open (the menu key, a quest), close the GANGS/WORLD screen
// first so the menu widgets it hid are shown again. One hook per file: delete this file alone if it breaks.
@wrapMethod(MenuHubLogicController)
protected cb func OnUninitialize() -> Bool {
  this.RNCloseScreen();
  return wrappedMethod();
}
