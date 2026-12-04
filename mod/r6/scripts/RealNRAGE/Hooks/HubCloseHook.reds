import RealNRAGE.Core.*

// If the menu closes some other way while the gang screen is open (the menu key, a quest), close the gang screen
// first so the menu widgets it hid are shown again. One hook per file: delete this file alone if it breaks.
@wrapMethod(MenuHubLogicController)
protected cb func OnUninitialize() -> Bool {
  this.RNCloseGangScreen();
  return wrappedMethod();
}
