import RealNRAGE.Core.*

// Full heat (Core/Heat.reds): on the turf of a faction with a contract on V, vendors are scared and charge V more.
// The game prices every purchase through the vendor's multiplier (MarketSystem.GetBuyPrice), so the shop screen and
// the eddies taken agree. One hook per file: delete this file alone if it breaks.
@wrapMethod(Vendor)
public final const func GetPriceMultiplier() -> Float {
  let m = wrappedMethod();
  let street = RNStreetSystem.Get(this.m_gameInstance);
  if IsDefined(street) && NotEquals(street.ContractTurfHere(), n"") {
    m = m * RNHeatRules.VendorMarkup();
  }
  // Phase 4: what this vendor thinks of V (Core/Street.reds): friends give a discount, vendors V frightened or wronged charge more.
  if IsDefined(street) {
    m = m * RNStreetRules.OpinionPrice(street.OpinionOf(this.m_tweakID));
  }
  // Living City (LC1b): what V's name means in this district. Together with the contract surcharge never more than +25%.
  let lc = RNLivingCity.Get(this.m_gameInstance);
  if IsDefined(lc) && IsDefined(street) {
    let before = m;
    m = m * lc.PriceFactor(street.CurrentDistrict());
    m = MinF(m, MaxF(before, 1.25));
  }
  return m;
}
