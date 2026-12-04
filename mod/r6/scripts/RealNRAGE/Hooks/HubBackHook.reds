import RealNRAGE.Core.*

// Esc / back on the main menu screen closes the GANGS/WORLD screen first, like going back from any of the game's own
// screens, instead of closing the whole menu. One hook per file: delete this file alone if it breaks.
@wrapMethod(MenuHubGameController)
protected cb func OnButtonRelease(evt: ref<inkPointerEvent>) -> Bool {
  if evt.IsAction(n"back") && IsDefined(this.m_menuCtrl) && this.m_menuCtrl.RNScreenOpen() {
    this.m_menuCtrl.RNCloseScreen();
    return true;
  }
  return wrappedMethod(evt);
}
