module RealNRAGE.Nemesis

import RealNRAGE.Core.*

// Phase 5 vehicles (owner 14:46): a car or bike that brings people. State only; the logic is NemesisDirector.TickArrivals.
//   mode 0: carries hunters to V and drops them near V; 1: carries a rival group to a place (a street clash);
//   mode 2: gang traffic, driving the road with gangers aboard until it is far from V; 3: a civilian on a bike, the same.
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
  // The riders were hostile on sight (heat stage or a contract) when V first hit them: the fight is the gang's move.
  public let onSight: Bool;
  // Bumps from V's vehicle (real seconds): two within RNGangTrafficRules.RamWindow make the riders hostile.
  public let bumps: array<Float>;
  // The rider's record (civilian bikes: one that can't mount is not used again).
  public let riderRec: TweakDBID;
  // After a fight (gang traffic): since when every rider outside the car has been out of combat, and when they were
  // told to get back in (0 = not).
  public let calmAt: Float;
  public let regroupAt: Float;
  // Arrivals that stop near their target (hunters, clashes, patrols): pulling over to the kerb before the riders get out.
  public let parking: Bool;
  public let parkAt: Float;
  public let lastLogAt: Float;
  public let stillAt: Float;
  public let reissued: Bool;
  public let parkPos: Vector4;
  // Street-clash cars drive to the road point nearest the group (dest) and the riders then walk on to walkTo, the group.
  public let hasWalk: Bool;
  public let walkTo: Vector4;
}

// Civilian bikes in the game's traffic (owner 22:09): the game's own traffic mix can't be edited (it lives in world
// data), so now and then the mod puts a plain bike with a civilian rider on a lane out of sight and hands it to the
// game's traffic, like gang traffic. rules.yaml Traffic.CivBike*.
public abstract class RNCivBikeRules {
  public static func On() -> Bool { return RNData.Int("Traffic.CivBikes", 1) != 0; }
  public static func GapSeconds() -> Float { return Cast<Float>(Max(10, RNData.Int("Traffic.CivBikeGapSeconds", 60))); }
  public static func Percent() -> Int32 { return RNData.Int("Traffic.CivBikePercent", 50); }
  public static func MaxNear() -> Int32 { return Max(0, RNData.Int("Traffic.CivBikeMax", 3)); }
  public static func MinDistance() -> Float { return Cast<Float>(Max(25, RNData.Int("Traffic.CivBikeMinDistance", 50))); }
  // Plain bikes only: never a gang livery (the livery clean-up makes the gang ones plain as well).
  public static func Bikes() -> array<TweakDBID> {
    return [t"Vehicle.v_sportbike1_yaiba_kusanagi", t"Vehicle.v_sportbike2_arch", t"Vehicle.v_sportbike3_brennan_apollo"];
  }
  // Whether one more may come: on, below the most at once, and nothing in the way (why is "" if it may).
  public static func Why(on: Bool, near: Int32, safe: Bool, story: Bool) -> String {
    if !on { return "off"; }
    if near >= RNCivBikeRules.MaxNear() { return "already " + ToString(near) + " near V"; }
    if safe { return "V is somewhere safe"; }
    if story { return "V is on a story scene"; }
    return "";
  }

  public static func SelfTest() -> Void {
    let failed = 0;
    failed += RNRules.Expect("civ bikes: free", StrLen(RNCivBikeRules.Why(true, 0, false, false)), 0);
    failed += RNRules.Expect("civ bikes: full", StrLen(RNCivBikeRules.Why(true, RNCivBikeRules.MaxNear(), false, false)) > 0 ? 1 : 0, 1);
    failed += RNRules.Expect("civ bikes: safe", StrLen(RNCivBikeRules.Why(true, 0, true, false)) > 0 ? 1 : 0, 1);
    failed += RNRules.Expect("civ bikes: off", StrLen(RNCivBikeRules.Why(false, 0, false, false)) > 0 ? 1 : 0, 1);
    // Stored first: ArraySize straight on a call result reads an empty temporary (self-test FAIL, play test 22:21).
    let bikes = RNCivBikeRules.Bikes();
    failed += RNRules.Expect("civ bikes: three plain bikes", ArraySize(bikes), 3);
    if failed == 0 {
      RNLog("civilian bikes self-test passed");
    }
  }
}

// Gang traffic (owner 22:04): how near it may start, and the ramming rule.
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
