import RealNRAGE.Core.*

// V opened a vendor's shop: they get to know V (RNStreetSystem.Visit). One hook per file: if the signature breaks
// in a game update, delete this file alone.
@wrapMethod(FullscreenVendorGameController)
protected cb func OnSetUserData(userData: ref<IScriptable>) -> Bool {
  let r = wrappedMethod(userData);
  if IsDefined(this.m_vendorUserData) && IsDefined(this.m_VendorDataManager) {
    let player = this.GetPlayerControlledObject();
    if IsDefined(player) {
      let street = RNStreetSystem.Get(player.GetGame());
      if IsDefined(street) {
        street.Visit(this.m_VendorDataManager.GetVendorID());
      }
    }
  }
  return r;
}
