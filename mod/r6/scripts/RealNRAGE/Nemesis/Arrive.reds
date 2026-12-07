module RealNRAGE.Nemesis

// Phase 5 vehicles (James 14:46): a car or bike that brings people. State only; the logic is NemesisDirector.TickArrivals.
//   mode 0: carries hunters to V and drops them near V; 1: carries a rival group to a place (a street clash);
//   mode 2: gang traffic, driving the road with gangers aboard until it is far from V.
// stage 0 waiting for the vehicle and the riders to mount; 1 driving; 2 riders getting out; 3 vehicle left to be cleaned up.
public class RNArrival extends IScriptable {
  public let car: EntityID;
  public let riders: array<EntityID>;
  public let dest: Vector4;
  public let gang: CName;
  public let mode: Int32;
  public let stage: Int32;
  public let at: Float;
  public let bike: Bool;
  // Gang traffic V hit (car, bike or rider, any weapon): its riders have turned on V.
  public let angry: Bool;
}

// Ticks once a second while any vehicle is on its way (the director's own tick is every 10 s: too slow to stop a car).
public class RNArrivalTick extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.TickArrivals();
    }
  }
}
