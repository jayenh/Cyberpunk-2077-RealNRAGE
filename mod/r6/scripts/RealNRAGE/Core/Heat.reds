module RealNRAGE.Core

// A full heat meter and the ways back down (owner, 04:29: every idea from the 04:23 list except changing V's face).
//
// When a faction's heat reaches ContractAt() it puts a contract on V, which holds until the heat falls below
// ContractEndsAt() (the last stage). While it holds:
//   hunts come as hit squads (a second ranked member and the faction's special: a netrunner, Arasaka's ninjas,
//   MaxTac for NCPD, Militech's heavy response unit);
//   its ordinary gangers on its own turf attack V on sight;
//   people V knows on its turf are too scared to help, one may sell V out, and vendors there charge more;
//   other factions send bounty hunters after the price on V's head;
//   it may jump one of V's crew and hold them at a hideout.
// Ways down: lay low (heat drains each world turn V leaves them alone), a sit-down through a fixer (tribute that
// also knocks the heat down a stage), work for them against an enemy at war, give up a rival's member to them, or
// send a defector home. Anyone with a grudge still hunts V, and a head still needs a lead, whatever the heat.
// Heat is stored on a fixed bar of 1000 units (0.1 percent each), so the bar and its percentages never depend on the
// Heat speed setting. The setting (fast 100, normal 500, slow 1000) only scales how many units each gain and each
// cooling step is worth: 1000 divided by the setting (10, 2 or 1). Stages sit at 10, 25, 45 and 70 percent.

public abstract class RNHeatRules {
  public static func ContractAt() -> Int32 { return RNStreetRules.HeatPct(90); }
  public static func ContractEndsAt() -> Int32 { return RNStreetRules.HeatPct(70); }

  public static func HasContract(heat: Int32, had: Bool) -> Bool {
    return had ? heat >= RNHeatRules.ContractEndsAt() : heat >= RNHeatRules.ContractAt();
  }

  // Lay low: per 6-hour world turn with no harm done to them for 12 game hours, heat drains this many points (each
  // CoolUnits of the bar), double away from their turf. Doubled from 1 / 2 (owner 23:14).
  public static func CoolPerTurn(onTheirTurf: Bool) -> Int32 {
    return onTheirTurf ? Max(0, RNData.Int("Heat.LayLowOnTurf", 2)) : Max(0, RNData.Int("Heat.LayLowOffTurf", 4));
  }
  // Heat gained is slowed by this: halved, rounded up, so a small gain still counts (a negative or zero stays as is).
  public static func Slow(n: Int32) -> Int32 {
    return n > 0 ? (n + 1) / 2 : n;
  }
  // Harm in the last this many game hours stops the draining.
  public static func QuietHours() -> Float { return 12.0; }
  // Once V has left a gang alone that long, the gang sends no new hunts until V hurts one of theirs again (owner 23:16).
  public static func QuietStopsHunts() -> Bool { return RNData.Int("Hunt.QuietAfterLayLow", 1) != 0; }
  // Fighting off what a gang sent (hunts, their squads, traffic that attacked on sight) does not restart the wait.
  public static func HuntFightsKeepTimer() -> Bool { return RNData.Int("Heat.HuntFightsKeepTimer", 1) != 0; }
  // Whether harm to someone counts as the gang's move: one of a hunt the gang sent (not a camp or rescue V went to),
  // a body left from one, or a rider of gang traffic that was hostile on sight before V touched it.
  public static func GangsMove(inHunt: Bool, vWentToThem: Bool, leftFromHunt: Bool, onSightRider: Bool) -> Bool {
    return (inHunt && !vWentToThem) || leftFromHunt || onSightRider;
  }
  public static func IsQuiet(now: Float, lastHurt: Float) -> Bool {
    return now - lastHurt >= RNHeatRules.QuietHours() * RNRules.Hour();
  }

  // A heat value cooled by n: fear falls toward 0, hatred (negative respect) toward 0.
  public static func CoolFear(fear: Int32, n: Int32) -> Int32 {
    return Max(0, fear - n);
  }
  public static func CoolRespect(respect: Int32, n: Int32) -> Int32 {
    return respect < 0 ? Min(0, respect + n) : respect;
  }

  // A sit-down: heat drops to the start of the stage below the current one.
  public static func SitDownTarget(heat: Int32) -> Int32 {
    let stage = RNStreetRules.Stage(heat);
    return stage <= 1 ? 0 : RNStreetRules.StageThreshold(stage - 1);
  }
  // A sit-down costs more the hotter it is.
  public static func SitDownExtra(heat: Int32) -> Int32 {
    return 6 * heat;
  }

  // Working for them: V downs a member of a faction they are at war with. Smaller and capped since the owner 22:09 (one
  // Tyger Claw took 2% off Maelstrom, ten times a Maelstrom kill's gain): cooling-scale points, so at Normal 1 point is
  // 0.5% of the bar (Fast 1%, Slow 0.3%). Named member killed 2, ordinary killed 1, only downed 1; at most
  // EnemyCoolCapPerMinute points per gang per real minute. rules.yaml Heat.EnemyCool*.
  public static func WorkFearDrop(named: Bool, killed: Bool) -> Int32 {
    if !killed {
      return Max(0, RNData.Int("Heat.EnemyCoolDowned", 1));
    }
    return named ? Max(0, RNData.Int("Heat.EnemyCoolNamed", 2)) : Max(0, RNData.Int("Heat.EnemyCoolOrdinary", 1));
  }
  public static func EnemyCoolCap() -> Int32 { return Max(0, RNData.Int("Heat.EnemyCoolCapPerMinute", 2)); }
  // What is left of a drop of pts once used points already went this minute (never below 0).
  public static func TrimToCap(pts: Int32, used: Int32, cap: Int32) -> Int32 { return Max(0, Min(pts, cap - used)); }
  // Every this many jobs, they send V a lead on their enemy.
  public static func JobsPerLead() -> Int32 { return 3; }

  // Giving up a rival's member: the faction V helped cools, the betrayed one heats up.
  public static func GiveUpCool() -> Int32 { return 15; }
  public static func GiveUpRespect() -> Int32 { return 10; }
  public static func GiveUpBurn() -> Int32 { return 10; }
  // Percent that the one V gave up is killed by the faction V gave them to.
  public static func GiveUpKillPercent() -> Int32 { return 50; }

  // Sending a defector home.
  public static func SendBackCool() -> Int32 { return 25; }
  // Chance the gang kills the crew member V hands over. The kill is permanent: no survival roll, no return (owner 19:41).
  public static func SendBackKillPercent() -> Int32 { return 25; }
  public static func SendBackRespect() -> Int32 { return 15; }

  // Vendors on a contracted faction's turf.
  public static func VendorMarkup() -> Float { return 1.25; }

  // Per world turn, under a contract: chance of a sell-out, of a bounty hunter, of a crew member jumped.
  public static func SellOutPercent() -> Int32 { return 30; }
  public static func BountyPercent() -> Int32 { return 25; }
  public static func JumpPercent() -> Int32 { return 20; }
  // A jumped crew member is held this long; then they are dead.
  public static func HostageHours() -> Float { return 12.0; }
  public static func RansomCost(rank: Int32) -> Int32 { return 1500 + 500 * rank; }
  // Hate a bounty hunter starts with (enough to hunt).
  public static func BountyHate() -> Int32 { return 20; }

  // A contract hit squad's specialists, on top of the usual backup: the faction's netrunner where the game has one,
  // Arasaka's ninjas, MaxTac for NCPD, Militech's heavy response unit. Empty for factions with none: they send an
  // extra elite member instead (Director). Checked against TweakDB when spawned.
  public static func Specials(gang: CName) -> array<TweakDBID> {
    switch gang {
      case n"Maelstrom": return [t"Character.maelstrom_netrunner_netrunner2_lexington_ma"];
      case n"VoodooBoys": return [t"Character.bou_voodooboys_netrunner2_netrunner2_lexington_wa_rare", t"Character.bou_voodooboys_netrunner3_netrunner3_quasar_wa_elite"];
      case n"Scavengers": return [t"Character.bou_scavenger_netrunner2_netrunner2_nova_wa_rare"];
      case n"Barghest": return [t"Character.bou_kurtz_netrunner2_netrunner2_lexington_ma_rare"];
      case n"Arasaka": return [t"Character.arasaka_ninja_fmelee3_katana_ma_elite", t"Character.arasaka_ninja_fmelee3_mantis_wa_elite", t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare"];
      case n"NCPD": return [t"Character.maxtac_gunner_mb_elite", t"Character.maxtac_sniper_wa_elite"];
      case n"Militech": return [t"Character.q114_militech_response_exo"];
    }
    let none: array<TweakDBID>;
    return none;
  }

  // The Heat speed setting (0 normal, 1 fast, 2 slow) as a bar size on the old 1-100 scale: fast 100 is the old
  // system, normal 500 five times slower, slow 1000 ten times slower (owner 19:50, 2026-12-07).
  public static func BarSize(pace: Int32) -> Int32 {
    if pace == 1 { return RNData.Int("Heat.BarFast", 100); }
    if pace == 2 { return RNData.Int("Heat.BarSlow", 1000); }
    return RNData.Int("Heat.BarNormal", 500);
  }
  // Units of the fixed 1000-unit bar one old-scale point is worth: 1000 / bar size (10, 2, 1). Every gain and every
  // cooling step is in old-scale points and goes through this once; stage cut-offs and the contract mark are
  // percentages of the bar and are not scaled again (that would slow things twice).
  public static func UnitsPerPoint(barSize: Int32) -> Int32 {
    return Max(1, 1000 / Max(barSize, 1));
  }
  // Cooling has its own, softer scale (owner 19:50: slow, but never frustrating): bar units per old-scale point of
  // cooling, fast 10 (the old system), normal 5 (2x slower), slow 3 (about 3.3x slower). Gains keep 10 / 2 / 1.
  public static func CoolUnits(pace: Int32) -> Int32 {
    if pace == 1 { return Max(1, RNData.Int("Heat.CoolFast", 10)); }
    if pace == 2 { return Max(1, RNData.Int("Heat.CoolSlow", 3)); }
    return Max(1, RNData.Int("Heat.CoolNormal", 5));
  }
  // How many times slower than the old 1-100 system a bar size is.
  public static func Slowdown(barSize: Int32) -> Float {
    return 10.0 / Cast<Float>(RNHeatRules.UnitsPerPoint(barSize));
  }
  public static func SpeedLine(pace: Int32, name: String) -> String {
    let size = RNHeatRules.BarSize(pace);
    let u = RNHeatRules.UnitsPerPoint(size);
    let c = RNHeatRules.CoolUnits(pace);
    // Laying low off their turf from stage 2 (10%) to 0: steps of CoolPerTurn(false) points, 6 game hours each.
    let per = Max(1, RNHeatRules.CoolPerTurn(false) * c);
    let steps = (RNStreetRules.HeatPct(10) + per - 1) / per;
    return name + " " + ToString(size) + ": gain " + FloatToStringPrec(Cast<Float>(u) / 10.0, 1) + "% a point ("
      + FloatToStringPrec(RNHeatRules.Slowdown(size), 1) + "x slower than the old bar), cooling "
      + FloatToStringPrec(Cast<Float>(c) / 10.0, 1) + "% a point (" + FloatToStringPrec(10.0 / Cast<Float>(c), 1)
      + "x slower), 10% to 0 laying low in " + ToString(steps * 6) + " game hours";
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    // Fast is the old system, normal 5 times slower, slow 10 times slower.
    if RNHeatRules.UnitsPerPoint(100) != 10 || RNHeatRules.UnitsPerPoint(500) != 2 || RNHeatRules.UnitsPerPoint(1000) != 1 { failed += 1; }
    if RNHeatRules.Slowdown(100) != 1.0 || RNHeatRules.Slowdown(500) != 5.0 || RNHeatRules.Slowdown(1000) != 10.0 { failed += 1; }
    // Cooling is never slower than gains at the same speed (it is the softer scale).
    let p = 0;
    while p < 3 {
      if RNHeatRules.CoolUnits(p) < RNHeatRules.UnitsPerPoint(RNHeatRules.BarSize(p)) { failed += 1; }
      p += 1;
    }
    // A stage takes the same share of the bar at every speed: 10 percent is 100 units.
    if RNStreetRules.StageThreshold(2) != 100 || RNStreetRules.HeatPct(90) != 900 { failed += 1; }
    if RNHeatRules.HasContract(899, false) || !RNHeatRules.HasContract(900, false) { failed += 1; }
    if !RNHeatRules.HasContract(700, true) || RNHeatRules.HasContract(699, true) { failed += 1; }
    // Laying low away from their turf is twice as quick as on it.
    if RNHeatRules.CoolPerTurn(false) != 2 * RNHeatRules.CoolPerTurn(true) { failed += 1; }
    if RNHeatRules.CoolFear(3, 4) != 0 || RNHeatRules.CoolRespect(-3, 4) != 0 || RNHeatRules.CoolRespect(20, 4) != 20 { failed += 1; }
    if RNHeatRules.TrimToCap(2, 0, 2) != 2 || RNHeatRules.TrimToCap(2, 1, 2) != 1 || RNHeatRules.TrimToCap(1, 2, 2) != 0 || RNHeatRules.TrimToCap(1, 5, 2) != 0 { failed += 1; }
    // Hunt fights are the gang's move; camps and rescues V went to are V's.
    if !RNHeatRules.GangsMove(true, false, false, false) || RNHeatRules.GangsMove(true, true, false, false)
      || !RNHeatRules.GangsMove(false, false, false, true) || RNHeatRules.GangsMove(false, false, false, false) { failed += 1; }
    // A gang goes quiet 12 game hours after V last hurt one of theirs, not before.
    if RNHeatRules.IsQuiet(100000.0, 100000.0 - 11.0 * RNRules.Hour()) || !RNHeatRules.IsQuiet(100000.0, 100000.0 - 12.0 * RNRules.Hour()) { failed += 1; }
    if RNHeatRules.SitDownTarget(950) != 450 || RNHeatRules.SitDownTarget(300) != 100 || RNHeatRules.SitDownTarget(50) != 0 { failed += 1; }
    if failed > 0 {
      RNLog("heat rules self-test: " + ToString(failed) + " FAILED");
    }
    return failed;
  }
}
