module RealNRAGE.Core

// Fear and intimidation of a captive (James 14:01, 15:43). Pure rules, checked by RNFearRules.SelfTest at startup.
// A captive's fear is 0..100 and lives only while V is dealing with them. It starts from how the faction already
// feels about V and rises with what V does to them; what they will give up depends on fear against their resistance.
public abstract class RNFearRules {
  // Where fear starts: half the faction's fear of V (0..100), +15 if V beat them before, never above 60.
  public static func Start(factionFear: Int32, beatenBefore: Bool) -> Float {
    return Cast<Float>(Min(60, factionFear / 2 + (beatenBefore ? 15 : 0)));
  }

  // How hard they hold out: 10 per rank, up to 20 for how much they hate V, plus 20 more if the grudge is deep,
  // less 10 if V once spared them. A plain ganger (rank 0) has none of the rank part.
  public static func Resistance(rank: Int32, hate: Int32, spared: Int32) -> Int32 {
    return Max(0, 10 * Max(rank, 0) + Min(20, hate / 5) + (hate >= 60 ? 20 : 0) - (spared > 0 ? 10 : 0));
  }

  // The chance they talk, 5..95.
  public static func Chance(fear: Float, resistance: Int32) -> Int32 {
    return RNRules.Clamp(Cast<Int32>(fear) - resistance + 30, 5, 95);
  }

  // The word shown instead of a number (James 15:43): 0 holding out, 1 wavering, 2 breaking.
  public static func Band(chance: Int32) -> Int32 {
    if chance < 35 {
      return 0;
    }
    return chance < 65 ? 1 : 2;
  }

  public static func BandWord(band: Int32) -> String {
    if band <= 0 {
      return "HOLDING OUT";
    }
    return band == 1 ? "WAVERING" : "BREAKING";
  }

  // What V does, in fear. Per second while it goes on, or once.
  public static func AimPerSecond() -> Float { return 6.0; }
  public static func ChromePerSecond() -> Float { return 4.0; }
  public static func HitOnce() -> Float { return 12.0; }
  public static func NearbyKillOnce() -> Float { return 10.0; }
  public static func DecayPerSecond() -> Float { return 1.5; }
  // They hold out less the second time round: a refusal costs fear.
  public static func RefusalCost() -> Float { return 10.0; }
  // After a refusal V can ask again only once fear has risen this much above where it was.
  public static func AskAgainRise() -> Float { return 20.0; }
  // Within this many metres of V a captive feels what V is doing to them.
  public static func Reach() -> Float { return 4.0; }

  // A captive who breaks (the "breaking" band) gives something besides the next rung up.
  // 0 eddies, 1 stash, 2 guards (the number of guards at their lead's hideout, which really is how many turn up).
  public static func Extra(roll: Int32) -> Int32 {
    if roll < 40 {
      return 0;
    }
    return roll < 75 ? 1 : 2;
  }

  public static func EddiesGiven(rank: Int32, roll: Int32) -> Int32 {
    return 100 * Max(rank, 1) + roll;
  }

  public static func StashGiven(rank: Int32, roll: Int32) -> Int32 {
    return 350 * Max(rank, 1) + 3 * roll;
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    failed += RNRules.Expect("fear start caps", Cast<Int32>(RNFearRules.Start(100, true)), 60);
    failed += RNRules.Expect("fear start", Cast<Int32>(RNFearRules.Start(24, false)), 12);
    failed += RNRules.Expect("plain ganger resistance", RNFearRules.Resistance(0, 0, 0), 0);
    failed += RNRules.Expect("captain resistance", RNFearRules.Resistance(4, 0, 0), 40);
    failed += RNRules.Expect("grudge resistance", RNFearRules.Resistance(2, 80, 0), 20 + 16 + 20);
    failed += RNRules.Expect("spared resistance", RNFearRules.Resistance(2, 0, 1), 10);
    failed += RNRules.Expect("chance floor", RNFearRules.Chance(0.0, 90), 5);
    failed += RNRules.Expect("chance cap", RNFearRules.Chance(100.0, 0), 95);
    failed += RNRules.Expect("chance", RNFearRules.Chance(30.0, 20), 40);
    failed += RNRules.Expect("band low", RNFearRules.Band(34), 0);
    failed += RNRules.Expect("band mid", RNFearRules.Band(35), 1);
    failed += RNRules.Expect("band high", RNFearRules.Band(65), 2);
    failed += RNRules.Expect("extra eddies", RNFearRules.Extra(0), 0);
    failed += RNRules.Expect("extra stash", RNFearRules.Extra(40), 1);
    failed += RNRules.Expect("extra guards", RNFearRules.Extra(99), 2);
    return failed;
  }
}
