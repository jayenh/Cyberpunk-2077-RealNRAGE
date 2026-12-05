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
      director.NotePinTracked(true);
      RNLog("lead pin: tracked on the map for GPS");
    }
  }
  return r;
}

// Opening the map tracks the lead's pin once (James 17:02: the route only appeared after hovering over the pin). The
// map's pin widgets spawn a moment after it opens, so it tries a few times.
public class RNAutoTrackLead extends DelayCallback {
  public let map: wref<WorldMapMenuGameController>;
  public let again: Int32;

  public func Call() -> Void {
    if IsDefined(this.map) {
      this.map.RNAutoTrack(this.again);
    }
  }
}

@addMethod(WorldMapMenuGameController)
public func RNAutoTrack(again: Int32) -> Void {
  let director = NemesisDirector.Get(GetGameInstance());
  if !IsDefined(director) || director.PinTracked() {
    return;
  }
  let c = director.PinCtrl();
  if IsDefined(c) && !c.IsPlayerTracked() {
    this.TrackMappin(c);
    director.NotePinTracked(true);
    RNLog("lead pin: tracked when the map opened");
    return;
  }
  if again > 0 {
    let cb = new RNAutoTrackLead();
    cb.map = this;
    cb.again = again - 1;
    GameInstance.GetDelaySystem(GetGameInstance()).DelayCallback(cb, 0.8, false);
  }
}

@wrapMethod(WorldMapMenuGameController)
protected cb func OnInitialize() -> Bool {
  let r = wrappedMethod();
  let director = NemesisDirector.Get(GetGameInstance());
  if IsDefined(director) && !director.PinTracked() {
    let cb = new RNAutoTrackLead();
    cb.map = this;
    cb.again = 4;
    GameInstance.GetDelaySystem(GetGameInstance()).DelayCallback(cb, 0.8, false);
  }
  return r;
}
