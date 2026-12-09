module RealNRAGE.Core

// The boss hunt (James 2026-12-08): a gang's head (rank 5) comes for V himself once
//   1. the gang's city-wide heat is at the contract mark, 90% or more (the point where they put a contract and
//      bounties on V), and
//   2. the gang is worn down: every rank under the head is missing at least its share of members (purple rank 4 at
//      least 1 of 2, blue rank 3 at least 2 of 3, green rank 2 at least 3 of 5, grey recruits at least 4 of 8). Worse
//      than that at any rank still counts; every one of the four must meet its minimum, and
//   3. the gang's boss-hunt cooldown is over. It starts when the boss sets out and lasts 48 game hours (James
//      2026-12-09; rules.yaml Boss.CooldownGameHours). It is its own setting, longer than the 12 game hours an empty
//      seat is held before the ladder refills it (RNStoryRules.VacancyHours, unchanged), so by the time the boss could
//      come again the roster has refilled and V has to wear the gang down again. The cooldown belongs to the gang,
//      not the person: killing the boss does not reset it, and the heir who takes the seat waits it out too.
// A member counts as missing when their seat has nobody active in it: dead, presumed dead (seat still held for them)
// or simply empty. Recruits (rank 1) have no seat limit; the 8 are RNRules.BaseRecruits().
// Pure rules, checked by RNBossHuntRules.SelfTest at startup. Numbers can be changed in rules.yaml (Boss.*).
public abstract class RNBossHuntRules {
  // How many must be missing at a rank (1 to 4) for the boss to come.
  public static func MissingNeeded(rank: Int32) -> Int32 {
    switch rank {
      case 4: return Max(0, RNData.Int("Boss.MissingPurple", 1));
      case 3: return Max(0, RNData.Int("Boss.MissingBlue", 2));
      case 2: return Max(0, RNData.Int("Boss.MissingGreen", 3));
    }
    return Max(0, RNData.Int("Boss.MissingGrey", 4));
  }

  // The full count at a rank: its seats, or the base recruits for rank 1.
  public static func FullAt(rank: Int32) -> Int32 {
    return rank <= 1 ? RNRules.BaseRecruits() : RNRules.Seats(rank);
  }

  // Missing at a rank, with this many active members there (never below 0: rank 1 can hold more than 8).
  public static func Missing(rank: Int32, active: Int32) -> Int32 {
    return Max(0, RNBossHuntRules.FullAt(rank) - active);
  }

  // The heat the boss needs: the contract mark (90% of the bar).
  public static func HeatNeeded() -> Int32 {
    return RNHeatRules.ContractAt();
  }

  // Game hours between boss hunts for one gang (James 2026-12-09: 48, was the 12 h seat refill). Never shorter than
  // the seat refill, so the roster is always whole again before the boss can come back.
  public static func CooldownHours() -> Float {
    return MaxF(RNStoryRules.VacancyHours(), RNData.Float("Boss.CooldownGameHours", 48.0));
  }

  // Percent that a questioned or jacked blue (rank 3) or purple (rank 4) gives up the head once the gang's heat has
  // reached gold (stage 5, 70%). Below gold a purple keeps the old, very rare chance (RNStreetRules.HeadRevealPercent).
  public static func LeadPercent(rank: Int32) -> Int32 {
    if rank >= 4 {
      return RNRules.Clamp(RNData.Int("Boss.LeadPercentPurple", 50), 0, 100);
    }
    if rank == 3 {
      return RNRules.Clamp(RNData.Int("Boss.LeadPercentBlue", 25), 0, 100);
    }
    return 0;
  }

  // Whether a questioned member of this rank may name the head at this heat stage.
  public static func GoldLead(rank: Int32, stage: Int32) -> Bool {
    return stage >= 5 && (rank == 3 || rank == 4);
  }

  // Whether the roster is worn down enough: active[i] is the active count at rank i + 1 (ranks 1 to 4).
  public static func DepletedEnough(active: array<Int32>) -> Bool {
    let r = 1;
    while r <= 4 {
      let a = r - 1 < ArraySize(active) ? active[r - 1] : 0;
      if RNBossHuntRules.Missing(r, a) < RNBossHuntRules.MissingNeeded(r) {
        return false;
      }
      r += 1;
    }
    return true;
  }

  public static func RankWord(rank: Int32) -> String {
    switch rank {
      case 4: return "purple";
      case 3: return "blue";
      case 2: return "green";
    }
    return "grey";
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    failed += RNRules.Expect("boss: seats 2/3/5/8", RNBossHuntRules.FullAt(4) * 1000 + RNBossHuntRules.FullAt(3) * 100 + RNBossHuntRules.FullAt(2) * 10 + RNBossHuntRules.FullAt(1), 2358);
    failed += RNRules.Expect("boss: exactly the minimum counts", RNBossHuntRules.DepletedEnough([4, 2, 1, 1]) ? 1 : 0, 1);
    failed += RNRules.Expect("boss: worse everywhere counts", RNBossHuntRules.DepletedEnough([0, 0, 0, 0]) ? 1 : 0, 1);
    failed += RNRules.Expect("boss: one purple short blocks", RNBossHuntRules.DepletedEnough([4, 2, 1, 2]) ? 1 : 0, 0);
    failed += RNRules.Expect("boss: one recruit short blocks", RNBossHuntRules.DepletedEnough([5, 2, 1, 1]) ? 1 : 0, 0);
    failed += RNRules.Expect("boss: extra recruits never count as missing", RNBossHuntRules.Missing(1, 12), 0);
    failed += RNRules.Expect("boss: gold lead from blue and purple only", (RNBossHuntRules.GoldLead(3, 5) ? 1 : 0) + (RNBossHuntRules.GoldLead(4, 5) ? 2 : 0) + (RNBossHuntRules.GoldLead(2, 5) ? 4 : 0) + (RNBossHuntRules.GoldLead(4, 4) ? 8 : 0), 3);
    failed += RNRules.Expect("boss: hunts at 90%", RNBossHuntRules.HeatNeeded(), 900);
    return failed;
  }
}
