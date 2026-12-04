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

  // Health multiplier applied when he spawns (1.0 = unchanged). Small, because promotion also swaps him to a
  // tougher character record (see ChromeForRank).
  public static func HealthMultiplier(rank: Int32) -> Float {
    return 1.0 + 0.15 * Cast<Float>(RNRules.Clamp(rank, 1, RNRules.MaxRank()) - 1);
  }

  // Level added to his record's level when he spawns.
  public static func LevelBonus(rank: Int32) -> Float {
    return 1.0 * Cast<Float>(RNRules.Clamp(rank, 1, RNRules.MaxRank()) - 1);
  }

  // "New chrome": the Tyger Claws character records a nemesis can be promoted into, per rank and body
  // (female records end in _wa, male in _ma; _mb is a heavy male body). Rank 1 keeps the record he was met with.
  // Names are the game's own TweakDB records; the director checks each exists before using it.
  public static func ChromeForRank(rank: Int32, female: Bool) -> array<TweakDBID> {
    switch rank {
      case 2:
        return female
          ? [t"Character.jpn_tyger_claws_gangster2_ranged2_sidewinder_wa", t"Character.jpn_tyger_claws_biker2_ranged2_copperhead_wa", t"Character.jpn_tyger_claws_gangster2_ranged2_shingen_wa"]
          : [t"Character.jpn_tyger_claws_gangster2_ranged2_shingen_ma", t"Character.jpn_tyger_claws_biker2_ranged2_copperhead_ma", t"Character.jpn_tyger_claws_biker2_melee2_baseball_ma"];
      case 3:
        return female
          ? [t"Character.jpn_tyger_claws_biker3_shotgun2_tactician_wa"]
          : [t"Character.jpn_tyger_claws_gangster3_ranged3_sidewinder_ma", t"Character.jpn_tyger_claws_martial_fmelee2_katana_ma_rare"];
      case 4:
        return female
          ? [t"Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"]
          : [t"Character.jpn_tyger_claws_kunoichi_fmelee3_fists_ma_elite", t"Character.nid_tyger_claws_biker3_shotgun3_zhuo_ma_elite"];
      case 5:
        return female
          ? [t"Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"]
          : [t"Character.jpn_tyger_claws_ozeki_hmelee3_kanabo_mb", t"Character.nid_tyger_claws_biker3_shotgun3_zhuo_ma_elite"];
    }
    return [];
  }

  // Body from a record name: female records end in _wa (sometimes followed by _rare/_elite).
  public static func IsFemaleRecordName(name: String) -> Bool {
    return StrContains(name, "_wa_") || StrEndsWith(name, "_wa") || StrContains(name, "_w_");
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
    failed += RNRules.Expect("female record", RNRules.IsFemaleRecordName("Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite") ? 1 : 0, 1);
    failed += RNRules.Expect("male record", RNRules.IsFemaleRecordName("Character.lch_tyger_claws_biker1_ranged1_saratoga_ma") ? 1 : 0, 0);
    let r2 = RNRules.ChromeForRank(2, false);
    failed += RNRules.Expect("chrome rank 2 exists", ArraySize(r2), 3);
    let r1 = RNRules.ChromeForRank(1, false);
    failed += RNRules.Expect("rank 1 keeps his record", ArraySize(r1), 0);
    // Saved names must never change: legacy index 0/0 and a new-style name.
    failed += RNRules.Expect("legacy name", Equals(RNNames.LegacyFull(0, 0), "\"Razorwire\" Mori") ? 1 : 0, 1);
    failed += RNRules.Expect("format", Equals(RNNames.Format(n"TygerClaws", false, 0, 0, 0, 0), "Kenji \"Razorwire\" Mori") ? 1 : 0, 1);
    for f in RNNames.Factions() {
      let m = RNNames.Male(f);
      let w = RNNames.Female(f);
      let fam = RNNames.Family(f);
      let n = RNNames.Nicks(f);
      let ok = ArraySize(m) >= 25 && ArraySize(w) >= 25 && ArraySize(fam) >= 25 && ArraySize(n) >= 50;
      failed += RNRules.Expect("name lists for " + NameToString(f), ok ? 1 : 0, 1);
    }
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
