import RealNRAGE.Core.*

// Hands the hub's background (m_bgFluff, the red menu backdrop) to the mod's menu screen so it stays visible behind
// GANGS and WORLD instead of being hidden with the rest of the hub. One hook per file: delete this file alone if it
// breaks (the screen then keeps any widget named like "fluff", or else uses its own dark backdrop).
@wrapMethod(MenuHubGameController)
protected cb func OnInitialize() -> Bool {
  let r = wrappedMethod();
  if IsDefined(this.m_menuCtrl) {
    let fluff = inkWidgetRef.Get(this.m_bgFluff);
    this.m_menuCtrl.RNSetFluff(fluff);
    RNLog("hub menu: background " + (IsDefined(fluff) ? NameToString(fluff.GetName()) + " (" + NameToString(fluff.GetClassName()) + ")" : "none"));
  } else {
    RNLog("hub menu: no menu controller at init");
  }
  return r;
}
