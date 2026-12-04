import RealNRAGE.Core.*

// Keyboard and pad input on the main menu screen, through the hub's own global input handler:
// - GANGS / WORLD open: Esc / B (back) closes it back to the menu, instead of closing the whole menu; the shoulder
//   buttons switch GANGS / WORLD and the triggers step through factions, like the game's own menu tabs; the d-pad or
//   arrow keys move between members (GANGS) or pages (WORLD).
// - On the hub itself: the triggers open GANGS (left) and WORLD (right), so the pad reaches them without the cursor.
// One hook per file: delete this file alone if it breaks.
@wrapMethod(MenuHubGameController)
protected cb func OnButtonRelease(evt: ref<inkPointerEvent>) -> Bool {
  if IsDefined(this.m_menuCtrl) && this.m_menuCtrl.RNHandleInput(evt) {
    return true;
  }
  return wrappedMethod(evt);
}
