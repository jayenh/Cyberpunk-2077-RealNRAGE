module RealNRAGE.Core

// The nemesis rules, as pure functions: no game calls, so RNRules.SelfTest() can check them at startup.
// Tuning lives here. Phase 1 later moves the knobs into Mod Settings.
public abstract class RNRules {
  public static func MaxRank() -> Int32 { return 5; }
  public static func MaxLivingNemeses() -> Int32 { return 12; }

  // One game hour in game-time seconds.
  public static func Hour() -> Float { return 3600.0; }

  public static func Title(rank: Int32) -> String {
    switch rank {
      case 1: return "Street Soldier";
      case 2: return "Enforcer";
      case 3: return "Lieutenant";
      case 4: return "Captain";
      case 5: return "Blade of the Clan";
    }
    return "Rank " + ToString(rank);
  }

  public static func Clamp(v: Int32, lo: Int32, hi: Int32) -> Int32 {
    if v < lo { return lo; }
    if v > hi { return hi; }
    return v;
  }

  // V put him down without killing him.
  public static func HateAfterDefeat(hate: Int32) -> Int32 {
    return RNRules.Clamp(hate + 20, 0, 100);
  }

  // V killed him and he lived anyway.
  public static func HateAfterCheatDeath(hate: Int32) -> Int32 {
    return RNRules.Clamp(hate + 35, 0, 100);
  }

  // Surviving V gets you noticed by the clan.
  public static func RankAfterSurviving(rank: Int32) -> Int32 {
    return RNRules.Clamp(rank + 1, 1, RNRules.MaxRank());
  }

  // Percent chance that a killed nemesis turns out to have survived. Higher ranks have better ripperdocs; every
  // scar makes the next miracle less likely. A plain ganger (not yet a nemesis) uses rank 0, scars 0.
  public static func CheatDeathPercent(rank: Int32, scars: Int32) -> Int32 {
    return RNRules.Clamp(10 + 8 * rank - 12 * scars, 3, 50);
  }

  // Hours until he comes after V again: the more he hates V, the sooner.
  public static func ReturnDelayHours(hate: Int32) -> Int32 {
    return RNRules.Clamp(12 - hate / 10, 2, 12);
  }

  // Gangers he brings with him.
  public static func BackupCount(rank: Int32) -> Int32 {
    return RNRules.Clamp(rank - 1, 0, 4);
  }

  // Health multiplier applied when he spawns (1.0 = unchanged).
  public static func HealthMultiplier(rank: Int32) -> Float {
    return 1.0 + 0.35 * Cast<Float>(RNRules.Clamp(rank, 1, RNRules.MaxRank()) - 1);
  }

  // Level added to his record's level when he spawns.
  public static func LevelBonus(rank: Int32) -> Float {
    return 3.0 * Cast<Float>(RNRules.Clamp(rank, 1, RNRules.MaxRank()) - 1);
  }

  // Returns the number of failed checks and logs each one.
  public static func SelfTest() -> Int32 {
    let failed = 0;
    failed += RNRules.Expect("hate after defeat", RNRules.HateAfterDefeat(0), 20);
    failed += RNRules.Expect("hate caps at 100", RNRules.HateAfterDefeat(95), 100);
    failed += RNRules.Expect("rank goes up", RNRules.RankAfterSurviving(1), 2);
    failed += RNRules.Expect("rank caps", RNRules.RankAfterSurviving(5), 5);
    failed += RNRules.Expect("cheat death, plain ganger", RNRules.CheatDeathPercent(0, 0), 10);
    failed += RNRules.Expect("cheat death, rank 3", RNRules.CheatDeathPercent(3, 0), 34);
    failed += RNRules.Expect("cheat death floor", RNRules.CheatDeathPercent(1, 5), 3);
    failed += RNRules.Expect("cheat death cap", RNRules.CheatDeathPercent(9, 0), 50);
    failed += RNRules.Expect("return delay, no hate", RNRules.ReturnDelayHours(0), 12);
    failed += RNRules.Expect("return delay, max hate", RNRules.ReturnDelayHours(100), 2);
    failed += RNRules.Expect("backup rank 1", RNRules.BackupCount(1), 0);
    failed += RNRules.Expect("backup rank 5", RNRules.BackupCount(5), 4);
    return failed;
  }

  private static func Expect(what: String, got: Int32, want: Int32) -> Int32 {
    if got == want {
      return 0;
    }
    RNLog("SELFTEST FAIL " + what + ": got " + ToString(got) + ", want " + ToString(want));
    return 1;
  }
}
