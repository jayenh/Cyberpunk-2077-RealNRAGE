module RealNRAGE.Core

// Fear and intimidation of a captive (James 14:01, 15:43). Pure rules, checked by RNFearRules.SelfTest at startup.
// A captive's fear is 0..100 and lives only while V is dealing with them. It starts from how the faction already
// feels about V and rises with what V does to them; what they will give up depends on fear against their resistance.
public abstract class RNFearRules {
  // Where fear starts: a third of the faction's fear of V (0..100), +10 if V beat them before, never above 40.
  public static func Start(factionFear: Int32, beatenBefore: Bool) -> Float {
    return Cast<Float>(Min(40, factionFear / 3 + (beatenBefore ? 10 : 0)));
  }

  // How hard they hold out: 10 per rank, up to 25 for how loyal they are to their gang (their own character),
  // up to 20 for how much they hate V, plus 20 more if the grudge is deep, less 10 if V once spared them. A plain
  // ganger (rank 0) has none of the rank part.
  public static func Resistance(rank: Int32, hate: Int32, spared: Int32, loyalty: Int32) -> Int32 {
    return Max(0, 10 * Max(rank, 0) + loyalty / 4 + Min(20, hate / 5) + (hate >= 60 ? 20 : 0) - (spared > 0 ? 10 : 0));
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

  // 3: one who will not talk, however frightened (only shown once they have refused).
  public static func BandWord(band: Int32) -> String {
    if band <= 0 {
      return "HOLDING OUT";
    }
    if band >= 3 {
      return "WON'T TALK";
    }
    return band == 1 ? "WAVERING" : "BREAKING";
  }

  // What V does, in fear, on average: per second while it goes on, or per hit. Each is multiplied by how that
  // person takes it (their profile) and by a fresh random amount, and each is capped for that person (James 16:04:
  // standing there pointing a gun must not fill the bar, and it must not work the same on everyone).
  public static func AimPerSecond() -> Float { return 2.5; }
  public static func ChromePerSecond() -> Float { return 1.8; }
  public static func HitMin() -> Float { return 4.0; }
  public static func HitMax() -> Float { return 14.0; }
  public static func DecayPerSecond() -> Float { return 0.6; }
  // They hold out less the second time round: a refusal costs fear.
  public static func RefusalCost() -> Float { return 10.0; }
  // After a refusal V can ask again only once fear has risen this much above where it was.
  public static func AskAgainRise() -> Float { return 12.0; }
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
    // Profiles are the same every time for the same person, and differ between people.
    failed += RNRules.Expect("profile steady", RNFearProfile.Make(77, 2).capAim == RNFearProfile.Make(77, 2).capAim ? 1 : 0, 1);
    let differ = 0;
    let s = 1;
    while s <= 60 {
      if RNFearProfile.Make(s, 1).aimK != RNFearProfile.Make(s + 1, 1).aimK { differ += 1; }
      s += 1;
    }
    failed += RNRules.Expect("profiles differ", differ > 40 ? 1 : 0, 1);
    // Some people never talk, more of them the higher they stand, never everyone.
    let iron0 = 0;
    let iron5 = 0;
    s = 1;
    while s <= 400 {
      if RNFearProfile.Make(s, 0).iron { iron0 += 1; }
      if RNFearProfile.Make(s, 5).iron { iron5 += 1; }
      s += 1;
    }
    failed += RNRules.Expect("some never talk", iron0 > 5 && iron0 < 100 ? 1 : 0, 1);
    failed += RNRules.Expect("higher ranks more", iron5 > iron0 ? 1 : 0, 1);
    // The caps can't add up to filling the bar from nothing.
    let worst = 0.0;
    s = 1;
    while s <= 400 {
      let p = RNFearProfile.Make(s, 1);
      worst = MaxF(worst, p.capAim + p.capHit + p.capChrome);
      s += 1;
    }
    failed += RNRules.Expect("caps stay under 100", worst < 100.0 ? 1 : 0, 1);
    failed += RNRules.Expect("fear start caps", Cast<Int32>(RNFearRules.Start(100, true)), 40);
    failed += RNRules.Expect("fear start", Cast<Int32>(RNFearRules.Start(24, false)), 8);
    failed += RNRules.Expect("plain ganger resistance", RNFearRules.Resistance(0, 0, 0, 0), 0);
    failed += RNRules.Expect("captain resistance", RNFearRules.Resistance(4, 0, 0, 0), 40);
    failed += RNRules.Expect("loyal resistance", RNFearRules.Resistance(0, 0, 0, 100), 25);
    failed += RNRules.Expect("grudge resistance", RNFearRules.Resistance(2, 80, 0, 0), 20 + 16 + 20);
    failed += RNRules.Expect("spared resistance", RNFearRules.Resistance(2, 0, 1, 0), 10);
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

// How one person takes being scared, from a seed that is theirs alone (a named member's id, or a plain ganger's
// entity hash): the same every time V meets them, different from everyone else (James 16:04). Nothing is saved.
public class RNFearProfile {
  // How strongly each kind of threat works on them (0.3 shrugs it off, 1.7 is badly shaken by it).
  public let aimK: Float;
  public let hitK: Float;
  public let chromeK: Float;
  // The most each kind of threat can ever add to their fear.
  public let capAim: Float;
  public let capHit: Float;
  public let capChrome: Float;
  // Their loyalty to the gang, 0..100 (adds to how hard they hold out).
  public let loyalty: Int32;
  // One of the few who will never talk, however frightened: only jacking in gets anything out of them.
  public let iron: Bool;

  public static func Make(seed: Int32, rank: Int32) -> ref<RNFearProfile> {
    let p = new RNFearProfile();
    p.aimK = 0.3 + 1.4 * Cast<Float>(RNMind.Trait(seed, 4)) / 100.0;
    p.hitK = 0.3 + 1.4 * Cast<Float>(RNMind.Trait(seed, 5)) / 100.0;
    p.chromeK = 0.3 + 1.4 * Cast<Float>(RNMind.Trait(seed, 6)) / 100.0;
    p.capAim = 8.0 + 0.25 * Cast<Float>(RNMind.Trait(seed, 8));
    p.capHit = 6.0 + 0.25 * Cast<Float>(RNMind.Trait(seed, 9));
    p.capChrome = 4.0 + 0.15 * Cast<Float>(RNMind.Trait(seed, 10));
    p.loyalty = RNMind.Trait(seed, 2);
    // 8% of plain gangers, 4% more for every rank.
    p.iron = RNMind.Trait(seed, 7) < 8 + 4 * Max(rank, 0);
    return p;
  }
}

// What V has done to one captive so far: not saved, kept while V is around them.
public class RNFearState {
  public let fear: Float;
  public let aimGained: Float;
  public let hitGained: Float;
  public let chromeGained: Float;
  public let refusals: Int32;
  public let at: Float;
}
