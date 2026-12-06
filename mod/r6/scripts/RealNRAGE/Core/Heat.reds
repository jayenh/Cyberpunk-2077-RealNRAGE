module RealNRAGE.Core

// A full heat meter and the ways back down (James, 04:29: every idea from the 04:23 list except changing V's face).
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
// The size of the heat bar in points, set from the Heat speed setting when the system starts or the setting changes.
// (A static field can't be assigned in redscript, so the size lives in a TweakDB flat, RealNRAGE.Heat.Bar.)
public abstract class RNHeatScale {
  public static func Size() -> Int32 { return TweakDBInterface.GetInt(t"RealNRAGE.Heat.Bar", 500); }
  public static func Set(size: Int32) -> Void { TweakDBManager.SetFlat(t"RealNRAGE.Heat.Bar", size); }
}

public abstract class RNHeatRules {
  public static func ContractAt() -> Int32 { return RNStreetRules.HeatPct(90); }
  public static func ContractEndsAt() -> Int32 { return RNStreetRules.HeatPct(70); }

  public static func HasContract(heat: Int32, had: Bool) -> Bool {
    return had ? heat >= RNHeatRules.ContractEndsAt() : heat >= RNHeatRules.ContractAt();
  }

  // Lay low: per world turn with no harm done to them, heat drains this much (double away from their turf).
  public static func CoolPerTurn(onTheirTurf: Bool) -> Int32 {
    return onTheirTurf ? 1 : 2;
  }
  // Heat gained is slowed by this: halved, rounded up, so a small gain still counts (a negative or zero stays as is).
  public static func Slow(n: Int32) -> Int32 {
    return n > 0 ? (n + 1) / 2 : n;
  }
  // Harm in the last this many game hours stops the draining.
  public static func QuietHours() -> Float { return 12.0; }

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
    return 6000 * heat / RNHeatScale.Size();
  }

  // Working for them: V downs a member of a faction they are at war with.
  public static func WorkFearDrop(killed: Bool) -> Int32 { return killed ? 4 : 3; }
  public static func WorkRespect(killed: Bool) -> Int32 { return killed ? 3 : 2; }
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
  // Chance the gang kills the crew member V hands over. The kill is permanent: no survival roll, no return (James 19:41).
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

  public static func SelfTest() -> Int32 {
    let keepMax = RNHeatScale.Size();
    RNHeatScale.Set(500);
    let failed = 0;
    if RNHeatRules.HasContract(449, false) || !RNHeatRules.HasContract(450, false) { failed += 1; }
    if !RNHeatRules.HasContract(350, true) || RNHeatRules.HasContract(349, true) { failed += 1; }
    if RNHeatRules.CoolFear(3, 4) != 0 || RNHeatRules.CoolRespect(-3, 4) != 0 || RNHeatRules.CoolRespect(20, 4) != 20 { failed += 1; }
    if RNHeatRules.SitDownTarget(475) != 225 || RNHeatRules.SitDownTarget(150) != 50 || RNHeatRules.SitDownTarget(25) != 0 { failed += 1; }
    RNHeatScale.Set(keepMax);
    if failed > 0 {
      RNLog("heat rules self-test: " + ToString(failed) + " FAILED");
    }
    return failed;
  }
}
