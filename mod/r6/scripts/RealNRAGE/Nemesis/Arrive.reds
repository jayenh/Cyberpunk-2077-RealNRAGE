module RealNRAGE.Nemesis

import RealNRAGE.Core.*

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
  // Bumps from V's vehicle (real seconds): two within RNGangTrafficRules.RamWindow make the riders hostile.
  public let bumps: array<Float>;
}

// Gang traffic (James 22:04): how near it may start, and the ramming rule.
public abstract class RNGangTrafficRules {
  public static func MinDistance() -> Float { return Cast<Float>(Max(25, RNData.Int("Street.TrafficMinDistance", 40))); }
  public static func RamBumps() -> Int32 { return Max(1, RNData.Int("Street.TrafficRamBumps", 2)); }
  public static func RamWindow() -> Float { return Cast<Float>(Max(1, RNData.Int("Street.TrafficRamSeconds", 15))); }
  // One collision sends several bump events: bumps closer than this count once.
  public static func BumpGap() -> Float { return 1.0; }

  // Bump times (seconds, oldest first) -> whether the newest makes enough within the window.
  public static func Rammed(times: array<Float>, now: Float) -> Bool {
    let n = 0;
    for t in times {
      if now - t <= RNGangTrafficRules.RamWindow() {
        n += 1;
      }
    }
    return n >= RNGangTrafficRules.RamBumps();
  }

  public static func SelfTest() -> Void {
    let failed = 0;
    failed += RNRules.Expect("traffic: one bump is not ramming", RNGangTrafficRules.Rammed([100.0], 100.0) ? 1 : 0, RNGangTrafficRules.RamBumps() <= 1 ? 1 : 0);
    failed += RNRules.Expect("traffic: two bumps in the window", RNGangTrafficRules.Rammed([90.0, 100.0], 100.0) ? 1 : 0, 1);
    failed += RNRules.Expect("traffic: an old bump has expired", RNGangTrafficRules.Rammed([100.0 - RNGangTrafficRules.RamWindow() - 1.0, 100.0], 100.0) ? 1 : 0, RNGangTrafficRules.RamBumps() <= 1 ? 1 : 0);
    if failed == 0 {
      RNLog("gang traffic self-test passed");
    }
  }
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
