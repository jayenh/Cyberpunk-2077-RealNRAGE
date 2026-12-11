module RealNRAGE.Core

// The nemesis rules, as pure functions: no game calls, so RNRules.SelfTest() can check them at startup.
// Tuning lives here. Phase 1 later moves the knobs into Mod Settings.
public abstract class RNRules {
  public static func MaxRank() -> Int32 { return 5; }
  // Fewer, more memorable hunters (owner, 05:01).
  public static func MaxLivingNemeses() -> Int32 { return 8; }

  // One game hour in game-time seconds.
  public static func Hour() -> Float { return 3600.0; }

  // Factions that make nemeses: the gangs, then the corps and the police.
  public static func NemesisFactions() -> array<CName> {
    return [n"TygerClaws", n"Maelstrom", n"Valentinos", n"SixthStreet", n"Animals", n"VoodooBoys", n"Scavengers",
      n"TheMox", n"Wraiths", n"Barghest", n"Arasaka", n"Militech", n"NCPD"];
  }

  // The faction a nemesis moves to when he joins V's crew. Not a nemesis faction: the world tick, hunts and the
  // hierarchies all skip it.
  public static func CrewGang() -> CName { return n"VCrew"; }

  public static func IsNemesisFaction(gang: CName) -> Bool {
    for f in RNRules.NemesisFactions() {
      if Equals(f, gang) {
        return true;
      }
    }
    return false;
  }

  // " of the Tyger Claws", " of Arasaka".
  public static func FactionOf(gang: CName) -> String {
    if Equals(gang, n"Arasaka") || Equals(gang, n"Militech") {
      return " of " + RNRules.FactionName(gang);
    }
    return " of the " + RNRules.FactionName(gang);
  }

  public static func FactionName(gang: CName) -> String {
    switch gang {
      case n"TygerClaws": return "Tyger Claws";
      case n"SixthStreet": return "6th Street";
      case n"VoodooBoys": return "Voodoo Boys";
      case n"TheMox": return "Mox";
      case n"VCrew": return "V's crew";
    }
    return NameToString(gang);
  }

  // Rank titles, 1 (lowest) to 5 (head of the gang). Written for this mod.
  public static func Titles(gang: CName) -> array<String> {
    switch gang {
      case n"Maelstrom": return ["Scrap Rat", "Chromehead", "Wireboss", "Overseer", "Voice of the Static"];
      case n"Valentinos": return ["Soldado", "Hermano", "Teniente", "Capitan", "Patron"];
      case n"SixthStreet": return ["Recruit", "Private", "Sergeant", "Captain", "Commander"];
      case n"Animals": return ["Pup", "Brawler", "Alpha", "Pack Leader", "Apex"];
      case n"VoodooBoys": return ["Runner", "Initiate", "Houngan", "Elder", "Voice of the Loa"];
      case n"Scavengers": return ["Picker", "Cutter", "Butcher", "Boss", "Ataman"];
      case n"TheMox": return ["Rookie", "Bouncer", "Enforcer", "Lieutenant", "Matriarch"];
      case n"Wraiths": return ["Drifter", "Raider", "Road Captain", "Warlord", "Ghost King"];
      case n"Barghest": return ["Private", "Corporal", "Sergeant", "Lieutenant", "Colonel"];
      case n"Arasaka": return ["Guard", "Operative", "Shadow Agent", "Section Chief", "Director"];
      case n"Militech": return ["Rifleman", "Ranger", "Specialist", "Field Commander", "General"];
      case n"NCPD": return ["Patrol Officer", "Corporal", "Sergeant", "Lieutenant", "Precinct Captain"];
      case n"VCrew": return ["Crew", "Crew", "Crew", "Crew", "Crew"];
    }
    return ["Street Soldier", "Enforcer", "Lieutenant", "Captain", "Blade of the Clan"];
  }

  public static func Title(gang: CName, rank: Int32) -> String {
    let t = RNRules.Titles(gang);
    if rank >= 1 && rank <= ArraySize(t) {
      return t[rank - 1];
    }
    return "Rank " + ToString(rank);
  }

  // Seats in each gang's hierarchy, a pyramid: one head, two under them, and so on. Nobody moves up a rank unless a
  // seat there is empty. Rank 1 has no hard limit (every ganger V crosses joins there), but each gang keeps at least
  // BaseRecruits() named members at rank 1 so there is always someone to step up.
  public static func Seats(rank: Int32) -> Int32 {
    switch rank {
      case 5: return 1;
      case 4: return 2;
      case 3: return 3;
      case 2: return 5;
    }
    return 999;
  }

  public static func BaseRecruits() -> Int32 { return 8; }

  // Members a fully staffed gang has: 1 + 2 + 3 + 5 + 8 = 19.
  public static func FullRoster() -> Int32 { return 19; }

  // A seat is open for someone of this rank to climb into.
  public static func CanRankUp(rank: Int32, countAbove: Int32) -> Bool {
    return rank < RNRules.MaxRank() && countAbove < RNRules.Seats(rank + 1);
  }

  // Off-screen life (Phase 3). Every WorldTickHours game hours each faction rolls for something to happen:
  // a feud with a rival faction, an NCPD arrest (gangs only), or a member dying of other causes. Deaths and arrests
  // open seats; the rank below steps up (see NemesisDirector.FillSeat).
  // The owner 20:40: the world ticks every game hour instead of every 6, with each chance divided by EventSlices (6) so the
  // average over 6 hours is unchanged but events come singly. Slow things (relations, ties, heat, informant tips,
  // resettling) still turn once per SlowHours.
  public static func WorldTickHours() -> Float { return 1.0; }
  public static func SlowHours() -> Float { return 6.0; }
  public static func EventSlices() -> Int32 { return 6; }
  // Pace control: fewer than QuietEvents events in the last 6 hours -> chances x1.5; BusyEvents or more -> x0.5.
  public static func QuietEvents() -> Int32 { return 3; }
  public static func BusyEvents() -> Int32 { return 10; }
  public static func FeudPercent() -> Int32 { return 20; }
  public static func FeudKillPercent() -> Int32 { return 40; }
  // Someone with history with V rarely dies in someone else's fight: V's story keeps its characters.
  public static func FeudKillPercentStory() -> Int32 { return 10; }
  public static func ArrestPercent() -> Int32 { return 5; }
  public static func OtherDeathPercent() -> Int32 { return 3; }
  public static func MaxEvents() -> Int32 { return 150; }

  // Each faction's sworn enemies, written for this mod. Feuds are only fought between rivals.
  public static func Rivals(f: CName) -> array<CName> {
    switch f {
      case n"TygerClaws": return [n"Maelstrom", n"TheMox", n"Valentinos"];
      case n"Maelstrom": return [n"TygerClaws", n"Scavengers", n"Militech"];
      case n"Valentinos": return [n"SixthStreet", n"TygerClaws", n"Animals"];
      case n"SixthStreet": return [n"Valentinos", n"Wraiths", n"Animals"];
      case n"Animals": return [n"VoodooBoys", n"Valentinos", n"SixthStreet"];
      case n"VoodooBoys": return [n"Animals", n"Arasaka", n"Scavengers"];
      case n"Scavengers": return [n"Maelstrom", n"VoodooBoys", n"NCPD"];
      case n"TheMox": return [n"TygerClaws", n"Scavengers"];
      case n"Wraiths": return [n"SixthStreet", n"Barghest", n"NCPD"];
      case n"Barghest": return [n"Wraiths", n"Militech"];
      case n"Arasaka": return [n"Militech", n"VoodooBoys"];
      case n"Militech": return [n"Arasaka", n"Barghest", n"Maelstrom"];
      case n"NCPD": return [n"Maelstrom", n"Scavengers", n"Wraiths"];
    }
    return [];
  }

  // Who steps into an empty seat: hatred for V counts (V's nemeses rise fastest), and so does standing earned
  // in the gang's own wars.
  public static func Merit(hate: Int32, renown: Int32) -> Int32 {
    return hate + 2 * renown;
  }

  // Percent of a gang's generated members who are women.
  public static func FemalePercent(gang: CName) -> Int32 {
    if RNRules.WomenOnly(gang) {
      return 100;
    }
    switch gang {
      case n"Animals": return 30;
    }
    return 35;
  }

  // Nameplate frame colour by rank, in the game's own loot-rarity order so it reads at a glance:
  // 1 grey, 2 green, 3 blue, 4 purple, 5 gold. The dev hierarchy window (init.lua) uses the same colours.
  public static func RankColor(rank: Int32) -> Color {
    switch RNRules.Clamp(rank, 1, RNRules.MaxRank()) {
      case 2: return new Color(Cast<Uint8>(90u), Cast<Uint8>(220u), Cast<Uint8>(100u), Cast<Uint8>(255u));
      case 3: return new Color(Cast<Uint8>(70u), Cast<Uint8>(160u), Cast<Uint8>(255u), Cast<Uint8>(255u));
      case 4: return new Color(Cast<Uint8>(190u), Cast<Uint8>(90u), Cast<Uint8>(255u), Cast<Uint8>(255u));
      case 5: return new Color(Cast<Uint8>(255u), Cast<Uint8>(190u), Cast<Uint8>(40u), Cast<Uint8>(255u));
    }
    return new Color(Cast<Uint8>(200u), Cast<Uint8>(200u), Cast<Uint8>(200u), Cast<Uint8>(255u));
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
  // Survival when V didn't make sure of the kill (owner, 05:01, after Shadow of Mordor: stories need people who come
  // back). A plain ganger 10%; a named nemesis 40% + 5 per rank - 10 per earlier survival, 10..65%; a head never
  // below 25%. Each comeback costs them, so every story still ends.
  public static func CheatDeathPercent(rank: Int32, scars: Int32) -> Int32 {
    if rank <= 0 {
      return 10;
    }
    let p = RNRules.Clamp(40 + 5 * rank - 10 * scars, 10, 65);
    // A faction head always has a real chance to survive, however often he has cheated death before, and whoever
    // killed him (owner, 22:31: "Bosses should always have a chance to survive").
    if RNRules.IsBossRank(rank) {
      return Max(p, RNRules.BossSurvivePercent());
    }
    return p;
  }

  public static func BossSurvivePercent() -> Int32 { return 25; }

  // Hours until he comes after V again: the more he hates V, the sooner.
  public static func ReturnDelayHours(hate: Int32) -> Int32 {
    return RNRules.Clamp(12 - hate / 10, 2, 12);
  }

  // Gangers he brings with him.
  public static func BackupCount(rank: Int32) -> Int32 {
    return RNRules.Clamp(rank - 1, 0, 4);
  }

  // Health multiplier applied when he spawns (1.0 = unchanged). It climbs steeply towards the top of the ladder:
  // a recruit is a ganger, a captain is tough, and the head is a boss fight (RNBossRules.HealthMultiplier instead).
  public static func HealthMultiplier(rank: Int32) -> Float {
    switch RNRules.Clamp(rank, 1, RNRules.MaxRank()) {
      case 1: return 1.0;
      case 2: return 1.25;
      case 3: return 1.6;
      case 4: return 2.5;
    }
    return 4.0;
  }


  // Only the head of a faction fights as a boss (boss body, boss health bar, boss rules).
  public static func IsBossRank(rank: Int32) -> Bool {
    return rank >= RNRules.MaxRank();
  }

  // Level added to his record's level when he spawns.
  public static func LevelBonus(rank: Int32) -> Float {
    return 1.0 * Cast<Float>(RNRules.Clamp(rank, 1, RNRules.MaxRank()) - 1);
  }

  // The Mox are women only, from the bottom rank to the head (owner, 2026-12-11).
  public static func WomenOnly(gang: CName) -> Bool {
    return Equals(gang, n"TheMox");
  }

  // May someone of this sex hold a place in this gang's hierarchy?
  public static func MayJoin(gang: CName, female: Bool) -> Bool {
    return female || !RNRules.WomenOnly(gang);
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
    failed += RNRules.Expect("cheat death, rank 3", RNRules.CheatDeathPercent(3, 0), 55);
    failed += RNRules.Expect("cheat death, rank 1", RNRules.CheatDeathPercent(1, 0), 45);
    failed += RNRules.Expect("cheat death floor", RNRules.CheatDeathPercent(1, 5), 10);
    failed += RNRules.Expect("cheat death cap", RNRules.CheatDeathPercent(9, 0), 65);
    failed += RNRules.Expect("a head always may survive", RNRules.CheatDeathPercent(5, 10), 25);
    failed += RNRules.Expect("return delay, no hate", RNRules.ReturnDelayHours(0), 12);
    failed += RNRules.Expect("return delay, max hate", RNRules.ReturnDelayHours(100), 2);
    failed += RNRules.Expect("backup rank 1", RNRules.BackupCount(1), 0);
    failed += RNRules.Expect("backup rank 5", RNRules.BackupCount(5), 4);
    failed += RNRules.Expect("recruit health unchanged", RNRules.HealthMultiplier(1) == 1.0 ? 1 : 0, 1);
    failed += RNRules.Expect("health climbs with rank", RNRules.HealthMultiplier(4) > RNRules.HealthMultiplier(3) && RNRules.HealthMultiplier(5) > RNRules.HealthMultiplier(4) ? 1 : 0, 1);
    failed += RNRules.Expect("only the head is a boss", (RNRules.IsBossRank(5) ? 1 : 0) + (RNRules.IsBossRank(4) ? 1 : 0), 1);
    failed += RNRules.Expect("female record", RNRules.IsFemaleRecordName("Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite") ? 1 : 0, 1);
    failed += RNRules.Expect("male record", RNRules.IsFemaleRecordName("Character.lch_tyger_claws_biker1_ranged1_saratoga_ma") ? 1 : 0, 0);
    failed += RNRules.Expect("Mox women only", RNRules.FemalePercent(n"TheMox"), 100);
    failed += RNRules.Expect("no men in the Mox", RNRules.MayJoin(n"TheMox", false) ? 1 : 0, 0);
    failed += RNRules.Expect("men in other gangs", RNRules.MayJoin(n"Valentinos", false) ? 1 : 0, 1);
    let r2 = RNChrome.ForRank(n"TygerClaws", 2, false);
    failed += RNRules.Expect("chrome rank 2 exists", ArraySize(r2), 3);
    let r1 = RNChrome.ForRank(n"TygerClaws", 1, false);
    failed += RNRules.Expect("rank 1 keeps his record", ArraySize(r1), 0);
    for g in RNRules.NemesisFactions() {
      let t = RNRules.Titles(g);
      failed += RNRules.Expect("titles for " + NameToString(g), ArraySize(t), 5);
      let top = RNChrome.ForRank(g, 5, true);
      let topM = RNChrome.ForRank(g, 5, false);
      failed += RNRules.Expect("some chrome for " + NameToString(g), ArraySize(top) + ArraySize(topM) > 0 ? 1 : 0, 1);
    }
    failed += RNStreetRules.SelfTest();
    failed += RNTurfRules.SelfTest();
    failed += RNMind.SelfTest();
    failed += RNHeatRules.SelfTest();
    failed += RNBossHuntRules.SelfTest();
    failed += RNBossNews.SelfTest();
    failed += RNSignature.SelfTest();
    failed += RNBossRewards.SelfTest();
    failed += RNFearRules.SelfTest();
    // Stories (05:01): titles, adaptation bits, escapes.
    let titles = RNEpithets.All();
    let tCauses = RNEpithets.Causes();
    failed += RNRules.Expect("title list size", ArraySize(titles), RNEpithets.Count());
    failed += RNRules.Expect("a cause per title", ArraySize(tCauses), ArraySize(titles));
    failed += RNRules.Expect("lots of titles", ArraySize(titles) >= 300 ? 1 : 0, 1);
    failed += RNRules.Expect("title text", Equals(RNEpithets.Text(1), titles[0]) ? 1 : 0, 1);
    failed += RNRules.Expect("no title", StrLen(RNEpithets.Text(0)), 0);
    let c = 1;
    while c < RNCause.Count() {
      let n = 0;
      for tc in tCauses {
        if tc == c {
          n += 1;
        }
      }
      failed += RNRules.Expect("titles for cause " + ToString(c), n >= 30 ? 1 : 0, 1);
      c += 1;
    }
    failed += RNRules.Expect("bit 3", RNStoryRules.Bit(3), 8);
    let probe = new NemesisRecord();
    probe.Adapt(RNCause.Fire());
    probe.Adapt(RNCause.Fire());
    probe.Adapt(RNCause.Hack());
    failed += RNRules.Expect("adapted fire", probe.Adapted(RNCause.Fire()) ? 1 : 0, 1);
    failed += RNRules.Expect("adapted hack", probe.Adapted(RNCause.Hack()) ? 1 : 0, 1);
    failed += RNRules.Expect("not adapted gun", probe.Adapted(RNCause.Gun()) ? 1 : 0, 0);
    failed += RNRules.Expect("adapt bits", probe.adapted, 16 + 128);
    failed += RNRules.Expect("cold ones run", RNStoryRules.EscapePercent(20, 2), 45);
    failed += RNRules.Expect("hot-heads fight", RNStoryRules.EscapePercent(80, 2), 10);
    failed += RNRules.Expect("headshots are certain", RNCause.IsCertain(RNCause.Headshot()) ? 1 : 0, 1);
    failed += RNRules.Expect("guns are not", RNCause.IsCertain(RNCause.Gun()) ? 1 : 0, 0);
    failed += RNRules.Expect("one head per gang", RNRules.Seats(5), 1);
    failed += RNRules.Expect("roster adds up", RNRules.Seats(5) + RNRules.Seats(4) + RNRules.Seats(3) + RNRules.Seats(2) + RNRules.BaseRecruits(), RNRules.FullRoster());
    failed += RNRules.Expect("no climb into a full rank", RNRules.CanRankUp(3, 2) ? 1 : 0, 0);
    failed += RNRules.Expect("climb into an open seat", RNRules.CanRankUp(3, 1) ? 1 : 0, 1);
    for f in RNRules.NemesisFactions() {
      for r in RNRules.Rivals(f) {
        failed += RNRules.Expect("rival " + NameToString(r) + " of " + NameToString(f) + " is a faction", RNRules.IsNemesisFaction(r) ? 1 : 0, 1);
      }
    }
    failed += RNRules.Expect("head can't climb", RNRules.CanRankUp(5, 0) ? 1 : 0, 0);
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

// Boss fights (Nemesis/BossFight.reds, Build 35). The owner 2026-12-08: 90 s minimum with good gear. rules.yaml Boss.*.
public abstract class RNBossRules {
  // Health of a gang head fighting as a boss, against the gang fighter his boss record is built from.
  public static func HealthMultiplier() -> Float { return Cast<Float>(Max(1, RNData.Int("Boss.HealthMultiplier", 10))); }
  // Phase thresholds (percent of health): phase 2 and phase 3.
  public static func PhaseTwo() -> Float { return Cast<Float>(RNData.Int("Boss.PhaseTwoPercent", 66)); }
  public static func PhaseThree() -> Float { return Cast<Float>(RNData.Int("Boss.PhaseThreePercent", 33)); }
  // Seconds he takes no damage as a phase starts (he braces, calls out, changes pace).
  public static func PhaseInvulnerableSeconds() -> Float { return Cast<Float>(Max(0, RNData.Int("Boss.PhaseInvulnerableSeconds", 3))); }
  // Crew shield: the longest it holds even if V can't reach the backup.
  public static func ShieldSeconds() -> Float { return Cast<Float>(Max(5, RNData.Int("Boss.ShieldSeconds", 25))); }
  // Heal move: percent of his health, once per fight.
  public static func HealPercent() -> Float { return Cast<Float>(RNData.Int("Boss.HealPercent", 25)); }
  // Backup and shield moves: how many gang fighters come.
  public static func BackupCount() -> Int32 { return RNRules.Clamp(RNData.Int("Boss.BackupCount", 2), 1, 4); }
  // Enrage: extra power level while enraged (hits harder).
  public static func EnragePowerLevel() -> Float { return Cast<Float>(RNData.Int("Boss.EnragePowerLevel", 5)); }
  // Signature moves (Core/Signature.reds): how long each part lasts, in seconds, and how far a blink lands from V.
  public static func SandeSeconds() -> Float { return MaxF(1.0, RNData.Float("Boss.SandeSeconds", 6.0)); }
  public static func CamoSeconds() -> Float { return MaxF(1.0, RNData.Float("Boss.CamoSeconds", 5.0)); }
  public static func SteadySeconds() -> Float { return MaxF(1.0, RNData.Float("Boss.SteadySeconds", 20.0)); }
  public static func ArmourSeconds() -> Float { return MaxF(1.0, RNData.Float("Boss.ArmourSeconds", 15.0)); }
  public static func PlayerEffectSeconds() -> Float { return MaxF(1.0, RNData.Float("Boss.PlayerEffectSeconds", 6.0)); }
  public static func BlinkDistance() -> Float { return MaxF(1.5, RNData.Float("Boss.BlinkDistance", 3.0)); }
}
