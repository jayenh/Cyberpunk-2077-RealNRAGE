import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// Selecting the tracked lead's pin on the world map tracks it as the player's own waypoint (GPS route, minimap marker),
// so V doesn't have to press Track Waypoint as well (James 16:30). The lead pin only exists while the lead is tracked.
// One hook per file: if the signature breaks in a game update, delete this file alone (Track Waypoint still works).
@wrapMethod(WorldMapMenuGameController)
protected cb func OnSelectedMappinChanged(oldController: ref<BaseWorldMapMappinController>, newController: ref<BaseWorldMapMappinController>) -> Bool {
  let r = wrappedMethod(oldController, newController);
  if IsDefined(newController) {
    let m = newController.GetMappin();
    let director = NemesisDirector.Get(GetGameInstance());
    if IsDefined(m) && IsDefined(director) && director.IsLeadPin(m.GetNewMappinID()) {
      this.TrackMappin(newController);
      RNLog("lead pin: tracked on the map for GPS");
    }
  }
  return r;
}
