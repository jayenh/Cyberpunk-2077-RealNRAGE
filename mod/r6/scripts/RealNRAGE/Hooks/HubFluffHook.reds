import RealNRAGE.Core.*

// Hands the mod's menu screen the hub's background (m_bgFluff, the red menu backdrop) and its button hint bar
// (bottom right: Select / Close, with the right icon for keyboard or pad), so both stay visible behind GANGS and
// WORLD instead of being hidden with the rest of the hub, and the screen can set its own hints there.
// One hook per file: delete this file alone if it breaks (the screen then uses its own dark backdrop, no hints).
@wrapMethod(MenuHubGameController)
protected cb func OnInitialize() -> Bool {
  let r = wrappedMethod();
  if IsDefined(this.m_menuCtrl) {
    let fluff = inkWidgetRef.Get(this.m_bgFluff);
    let hints = inkWidgetRef.Get(this.m_buttonHintsManagerRef);
    this.m_menuCtrl.RNSetFluff(fluff);
    this.m_menuCtrl.RNSetHints(this.m_buttonHintsController, hints);
    RNLog("hub menu: background " + (IsDefined(fluff) ? NameToString(fluff.GetName()) : "none") + ", hints "
      + (IsDefined(this.m_buttonHintsController) ? "found" : "none"));
  } else {
    RNLog("hub menu: no menu controller at init");
  }
  return r;
}
