import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// Vehicle bumps, for the ramming rule on gang traffic (James 22:04): V's vehicle bumping a gang car or bike twice
// within 15 s turns its riders on V (NemesisDirector.OnVehicleBump). The game's own reaction runs unchanged.
// One hook per file: if the signature breaks in a game update, delete this file alone (ramming then does nothing).
@wrapMethod(VehicleObject)
protected cb func OnVehicleBumpEvent(evt: ref<VehicleBumpEvent>) -> Bool {
  let r = wrappedMethod(evt);
  if IsDefined(evt) && IsDefined(evt.hitVehicle) {
    let director = NemesisDirector.Get(this.GetGame());
    if IsDefined(director) {
      director.OnVehicleBump(this, evt.hitVehicle);
    }
  }
  return r;
}
