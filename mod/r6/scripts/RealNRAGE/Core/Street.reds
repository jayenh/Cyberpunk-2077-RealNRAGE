module RealNRAGE.Core

import RealNRAGE.Nemesis.*

// Phase 2: how the street sees V. District standing per faction, truces, the people V knows (vendors), and the
// texts V gets. Saved in the game save like the nemesis records (persistent fields, no Strings: text is built
// from templates when shown). Game events reach it through Nemesis/Director.reds and the hooks.

// One faction's view of V in one district (a District record; an empty id is the faction's city-wide view).
public class RNStanding {
  public persistent let gang: CName;
  public persistent let district: TweakDBID;
  // How much they fear V (0..100) and respect V (-100..100; below zero they want V dead).
  public persistent let fear: Int32;
  public persistent let respect: Int32;
  // City-wide entry only (Core/Heat.reds): a contract on V is out; when V last hurt them; jobs V did for them.
  public persistent let contract: Bool;
  public persistent let lastHurt: Float;
  public persistent let jobs: Int32;
}

public class RNTruce {
  public persistent let gang: CName;
  public persistent let until: Float;
}

// Someone V knows who is not a gang member: for now the vendors V trades with.
public class RNPerson {
  public persistent let id: Int32;
  // The Vendor record (its name and shop).
  public persistent let vendorID: TweakDBID;
  public persistent let district: TweakDBID;
  public persistent let met: Int32;
  public persistent let like: Int32;
  public persistent let fear: Int32;
  public persistent let informant: Bool;
  public persistent let lastVisit: Float;
  public persistent let lastTip: Float;
  // Talking to them (Nemesis/Talk.reds): when they last refused V, and last sold V a lead.
  public persistent let lastRefused: Float;
  public persistent let lastSold: Float;
  // Phase 4: a character the game already names (Claire at the Afterlife...) keeps that name: the mod never renames them.
  // charID is their Character record; named is set when its display name is their own rather than a shop's.
  public persistent let charID: TweakDBID;
  public persistent let named: Bool;
  // What they remember (Phase 4): RNMemory flags, and when V last hurt them or last did the neighbourhood a favour.
  public persistent let memory: Int32;
  public persistent let lastHurt: Float;
  public persistent let lastHelped: Float;
  // When this person last spread news of V to the district (rumours), game hours.
  public persistent let lastRumour: Float;
  // A favour they asked of V: hurt a member of favourGang before favourUntil and they pay.
  public persistent let favourGang: CName;
  public persistent let favourUntil: Float;
  public persistent let lastFavour: Float;
  public persistent let lastThanks: Float;
  // Light romance (Phase 4c): fond of V (set at like 70+ after 6 visits, lost below 30), and when they last texted.
  public persistent let fond: Bool;
  public persistent let lastFondText: Float;

  // The game's own name for a named character, else a name made from their id; the shop is Role().
  public func Name() -> String {
    if this.named {
      let c = TweakDBInterface.GetCharacterRecord(this.charID);
      if IsDefined(c) {
        let n = GetLocalizedTextByKey(c.DisplayName());
        if NotEquals(n, "") {
          return n;
        }
      }
      // A named character is never given a made-up name.
      return this.Role();
    }
    return RNVendorNames.Of(this.id);
  }

  // Is this display name a person's own (not the shop's name or a generic title)?
  public static func OwnName(own: String, role: String) -> Bool {
    let u = StrUpper(own);
    if Equals(u, "") || Equals(u, StrUpper(role)) {
      return false;
    }
    // A shop's generic title ("Food Vendor", "Clerk") is not a person's name.
    if StrContains(u, "VENDOR") || StrContains(u, "CLERK") || StrContains(u, "MERCHANT") || StrContains(u, "DEALER")
      || StrContains(u, "SELLER") || StrContains(u, "BARTENDER") || StrContains(u, "SHOPKEEPER") || Equals(u, "RIPPERDOC") {
      return false;
    }
    return true;
  }

  // What they are: the Vendor record's name ("Clothing Vendor").
  public func Role() -> String {
    let r = TweakDBInterface.GetVendorRecord(this.vendorID);
    if IsDefined(r) {
      let n = GetLocalizedText(r.LocalizedName());
      if NotEquals(n, "") {
        return n;
      }
    }
    return "Vendor";
  }

  public func Label() -> String {
    return this.Name() + ", " + this.Role();
  }
}

// Things a person can remember about V (RNPerson.memory bits).
public abstract class RNMemory {
  public static func Threatened() -> Int32 { return 1; }
  public static func Helped() -> Int32 { return 2; }
  public static func Has(memory: Int32, flag: Int32) -> Bool { return (memory / flag) % 2 == 1; }
  public static func With(memory: Int32, flag: Int32) -> Int32 { return RNMemory.Has(memory, flag) ? memory : memory + flag; }
}

// A text message to V. kind is an RNTextKind; recId a nemesis (or 0), personId a person (or 0).
public class RNText {
  public persistent let kind: Int32;
  public persistent let recId: Int32;
  public persistent let personId: Int32;
  public persistent let gang: CName;
  public persistent let time: Float;
  public persistent let variant: Int32;
}

public abstract class RNTextKind {
  // A nemesis taunts V (after cheating death or climbing).
  public static func Taunt() -> Int32 { return 1; }
  // A spared nemesis joins V's crew.
  public static func Joined() -> Int32 { return 2; }
  // An informant warns V that a hunter is coming.
  public static func Warning() -> Int32 { return 3; }
  // An informant gives V a lead.
  public static func Lead() -> Int32 { return 4; }
  // A vendor becomes V's informant.
  public static func Informant() -> Int32 { return 5; }
  // A faction accepts V's tribute.
  public static func Truce() -> Int32 { return 6; }
  // A nemesis takes V's money and drops the grudge.
  public static func PaidOff() -> Int32 { return 7; }
  // A crew member died fighting for V (sent by another crew member, or unsigned).
  public static func CrewLost() -> Int32 { return 8; }
  // Full heat (Core/Heat.reds). The faction puts a contract on V (sent by the faction).
  public static func Contract() -> Int32 { return 9; }
  // Someone V knows sold V out to a faction with a contract (sent by the person).
  public static func SoldOut() -> Int32 { return 10; }
  // A faction thanks V for hurting its enemy, with a lead on recId (sent by the faction).
  public static func Job() -> Int32 { return 11; }
  // recId holds a crew member hostage (variant: the crew member's id).
  public static func Hostage() -> Int32 { return 12; }
  // recId killed the hostage (variant: the crew member's id).
  public static func HostageDead() -> Int32 { return 13; }
  // recId is after the price another faction (gang) put on V.
  public static func Bounty() -> Int32 { return 14; }
  // A faction takes back recId, the defector V sent home (sent by the faction).
  public static func SentBack() -> Int32 { return 15; }
  // A faction thanks V for giving up recId (sent by the faction).
  public static func GaveUp() -> Int32 { return 16; }
  // A faction lifts its contract on V (sent by the faction).
  public static func ContractOff() -> Int32 { return 17; }
  // A friend thanks V for helping the neighbourhood (Phase 4); asks a favour; pays for it.
  public static func Thanks() -> Int32 { return 18; }
  public static func Favour() -> Int32 { return 19; }
  public static func FavourDone() -> Int32 { return 20; }
  // Light romance: a fond person's warm text, and one when V has stayed away for days.
  public static func Fond() -> Int32 { return 21; }
  public static func Miss() -> Int32 { return 22; }
  // A district fixer passes on a gang's job: the gang wants a rival of theirs gone (owner 20:55). The variant holds
  // the fixer (1000s) and the wording (below 1000); see RNFixer.
  public static func FixerJob() -> Int32 { return 23; }
  // The fixer who knows a gang tells V its heat moved to another stage (owner 23:03). The variant holds the fixer,
  // the stages and the wording (RNHeatTextRules.Encode).
  public static func FixerHeat() -> Int32 { return 24; }
  // A rank 3+ hunter's fair warning before the squad comes (owner 2026-12-08). The variant is the line in the gang's
  // pool (Core/HuntTexts.reds). Fair warnings sent by older builds were Taunt texts and stay so.
  public static func FairWarning() -> Int32 { return 25; }
  // Personal texts (owner 2026-12-09), in the sender's own voice by gang and personality (Core/HuntTexts.reds,
  // Core/GangTexts.reds); variant = persona * 100 + line. ImBack: a survivor took their seat back and isn't hunting
  // (replaces the old "X is alive, and back" notice). ImComing: the fair warning before a hunt (replaces
  // FairWarning for new texts). ImBackComing: back and hunting at once, sent instead of both.
  public static func ImBack() -> Int32 { return 26; }
  public static func ImComing() -> Int32 { return 27; }
  public static func ImBackComing() -> Int32 { return 28; }
  // A new head's first text to V after their boss died in a boss fight (owner 2026-12-10). variant = the dead boss's
  // record id * 1000 + the line in the gang's BossHeirText pool.
  public static func HeirText() -> Int32 { return 29; }

  public static func Personal(kind: Int32) -> Bool {
    return kind == RNTextKind.ImBack() || kind == RNTextKind.ImComing() || kind == RNTextKind.ImBackComing();
  }

  // Sent in the faction's name rather than a person's.
  public static func FromFaction(kind: Int32) -> Bool {
    return kind == RNTextKind.Truce() || kind == RNTextKind.Contract() || kind == RNTextKind.Job()
      || kind == RNTextKind.SentBack() || kind == RNTextKind.GaveUp() || kind == RNTextKind.ContractOff();
  }
}

// The fixers who pass on a gang's lead (owner 20:55). One per district, as in the game's own gig lists: Regina Jones
// Watson, Wakako Okada Westbrook, Padre Heywood, Dino Dinovic City Center, El Capitan Santo Domingo, Mr. Hands
// Pacifica and Dogtown, Dakota Smith the Badlands; Rogue anywhere else (and in the Afterlife).
public abstract class RNFixer {
  public static func Name(who: Int32) -> String {
    switch who {
      case 1: return "Regina Jones";
      case 2: return "Wakako Okada";
      case 3: return "Padre";
      case 4: return "Dino Dinovic";
      case 5: return "El Capitan";
      case 6: return "Mr. Hands";
      case 7: return "Dakota Smith";
    }
    return "Rogue";
  }

  // The fixer for a district's name (the game's own text; sub-districts and their parents both match).
  public static func For(district: String) -> Int32 {
    if StrContains(district, "Watson") || StrContains(district, "Kabuki") || StrContains(district, "Little China")
      || StrContains(district, "Northside") || StrContains(district, "Arasaka Waterfront") { return 1; }
    if StrContains(district, "Westbrook") || StrContains(district, "Japantown") || StrContains(district, "Charter Hill")
      || StrContains(district, "North Oak") { return 2; }
    if StrContains(district, "Heywood") || StrContains(district, "Wellsprings") || StrContains(district, "The Glen")
      || StrContains(district, "Vista Del Rey") || StrContains(district, "Vista del Rey") { return 3; }
    if StrContains(district, "City Center") || StrContains(district, "Downtown") || StrContains(district, "Corpo") { return 4; }
    if StrContains(district, "Santo Domingo") || StrContains(district, "Arroyo") || StrContains(district, "Rancho Coronado") { return 5; }
    if StrContains(district, "Pacifica") || StrContains(district, "Coastview") || StrContains(district, "West Wind")
      || StrContains(district, "Dogtown") { return 6; }
    if StrContains(district, "Badlands") { return 7; }
    return 8;
  }

  // The fixer who knows a gang best, by its home turf: Wakako the Tyger Claws, Regina Maelstrom, the Scavengers and
  // the Mox, Padre the Valentinos, El Capitan 6th Street, Mr. Hands the Animals, Voodoo Boys and Barghest, Dakota the
  // Wraiths, Dino Militech and the NCPD, Rogue Arasaka.
  public static func Home(gang: CName) -> Int32 {
    switch gang {
      case n"TygerClaws": return 2;
      case n"Maelstrom": return 1;
      case n"Scavengers": return 1;
      case n"TheMox": return 1;
      case n"Valentinos": return 3;
      case n"SixthStreet": return 5;
      case n"Animals": return 6;
      case n"VoodooBoys": return 6;
      case n"Barghest": return 6;
      case n"Wraiths": return 7;
      case n"Militech": return 4;
      case n"NCPD": return 4;
    }
    return 8;
  }
}

// Fixer texts when a gang's heat changes stage (owner 23:03). A change waits a few game minutes so a run of kills
// sends one text for where it ended, and a gang gets at most one such text per game hour; a change that ends back
// where it started sends nothing. Stages are 1 grey .. 5 gold (RNStreetRules.Stage).
public abstract class RNHeatTextRules {
  public static func On() -> Bool { return RNData.Int("Heat.FixerTexts", 1) != 0; }
  public static func SettleMinutes() -> Float { return RNData.Float("Heat.FixerTextSettleMinutes", 3.0); }
  public static func GapMinutes() -> Float { return RNData.Float("Heat.FixerTextGapMinutes", 60.0); }

  // Whether a pending change may go now (game seconds); last is when this gang's last stage text went (or < 0).
  public static func Due(now: Float, changedAt: Float, last: Float) -> Bool {
    return now - changedAt >= RNHeatTextRules.SettleMinutes() * 60.0 && (last < 0.0 || now - last >= RNHeatTextRules.GapMinutes() * 60.0);
  }

  public static func Encode(fixer: Int32, from: Int32, to: Int32, pick: Int32) -> Int32 {
    return fixer * 10000 + from * 1000 + to * 100 + pick % 100;
  }
  public static func Fixer(v: Int32) -> Int32 { return v / 10000; }
  public static func From(v: Int32) -> Int32 { return (v / 1000) % 10; }
  public static func To(v: Int32) -> Int32 { return (v / 100) % 10; }
  public static func Pick(v: Int32) -> Int32 { return v % 100; }

  // The line pool for a change: rising into stage to, or cooling into it (pools count stages from 0 grey).
  public static func Pool(fixer: Int32, from: Int32, to: Int32) -> Int32 {
    return RNLines.FixerHeat(fixer, to > from, to - 1);
  }

  // A pick of StandIn() or more is a line from Regina's stand-in pool (a gang whose own fixer V hasn't met).
  public static func StandIn() -> Int32 { return 50; }
  public static func Recent() -> Int32 { return 3; }

  // The line a text's variant stands for ("" if the pool is missing).
  public static func Line(v: Int32) -> String {
    let pick = RNHeatTextRules.Pick(v);
    let up = RNHeatTextRules.To(v) > RNHeatTextRules.From(v);
    let pool = pick >= RNHeatTextRules.StandIn()
      ? RNDialogue.Lines(RNLines.HeatStandIn(up, RNHeatTextRules.To(v) - 1))
      : RNDialogue.Lines(RNHeatTextRules.Pool(RNHeatTextRules.Fixer(v), RNHeatTextRules.From(v), RNHeatTextRules.To(v)));
    let i = pick >= RNHeatTextRules.StandIn() ? pick - RNHeatTextRules.StandIn() : pick;
    return ArraySize(pool) == 0 ? "" : pool[i % ArraySize(pool)];
  }

  // Same fixer and same change (direction and stage reached), whatever the gang: the lines it shares.
  public static func SameChange(a: Int32, b: Int32) -> Bool {
    return RNHeatTextRules.Fixer(a) == RNHeatTextRules.Fixer(b) && RNHeatTextRules.To(a) == RNHeatTextRules.To(b)
      && Equals(RNHeatTextRules.To(a) > RNHeatTextRules.From(a), RNHeatTextRules.To(b) > RNHeatTextRules.From(b));
  }

  // A pick among own (and, standing in, stand-in) lines that is none of recent; any if all are recent.
  public static func Choose(own: Int32, stand: Int32, recent: array<Int32>) -> Int32 {
    let all: array<Int32>;
    let fresh: array<Int32>;
    let i = 0;
    while i < own + stand {
      let c = i < own ? i : RNHeatTextRules.StandIn() + i - own;
      ArrayPush(all, c);
      if !ArrayContains(recent, c) {
        ArrayPush(fresh, c);
      }
      i += 1;
    }
    if ArraySize(fresh) > 0 {
      return fresh[RandRange(0, ArraySize(fresh))];
    }
    return ArraySize(all) > 0 ? all[RandRange(0, ArraySize(all))] : 0;
  }

  public static func SelfTest() -> Void {
    let failed = 0;
    let v = RNHeatTextRules.Encode(6, 2, 5, 7);
    failed += RNRules.Expect("heat texts: encode", RNHeatTextRules.Fixer(v) * 1000 + RNHeatTextRules.From(v) * 100 + RNHeatTextRules.To(v) * 10 + RNHeatTextRules.Pick(v), 6257);
    let small = 1000;
    let f = 1;
    while f <= 8 {
      let a = 2;
      while a <= 5 {
        let up = RNDialogue.Lines(RNHeatTextRules.Pool(f, a - 1, a));
        let down = RNDialogue.Lines(RNHeatTextRules.Pool(f, a, a - 1));
        small = Min(small, Min(ArraySize(up), ArraySize(down)));
        a += 1;
      }
      f += 1;
    }
    failed += RNRules.Expect("heat texts: every fixer has 3+ lines per change", small >= 3 ? 1 : 0, 1);
    let recent = [0, 1, 2];
    let tries = 0;
    let clash = 0;
    while tries < 20 {
      if ArrayContains(recent, RNHeatTextRules.Choose(4, 0, recent)) {
        clash += 1;
      }
      tries += 1;
    }
    failed += RNRules.Expect("heat texts: the last 3 lines are skipped", clash, 0);
    failed += RNRules.Expect("heat texts: stand-in picks", RNHeatTextRules.Choose(0, 3, recent) >= RNHeatTextRules.StandIn() ? 1 : 0, 1);
    let regina = RNDialogue.Lines(RNHeatTextRules.Pool(1, 1, 2));
    let stand = RNDialogue.Lines(RNLines.HeatStandIn(true, 1));
    failed += RNRules.Expect("heat texts: Regina 8+ and stand-in 3+ per change", ArraySize(regina) >= 8 && ArraySize(stand) >= 3 ? 1 : 0, 1);
    failed += RNRules.Expect("heat texts: stand-in line read back", StrLen(RNHeatTextRules.Line(RNHeatTextRules.Encode(1, 1, 2, RNHeatTextRules.StandIn() + 1))) > 0 ? 1 : 0, 1);
    failed += RNRules.Expect("heat texts: up and down pools differ", RNHeatTextRules.Pool(1, 2, 3) != RNHeatTextRules.Pool(1, 4, 3) ? 1 : 0, 1);
    failed += RNRules.Expect("heat texts: settle first", RNHeatTextRules.Due(100.0, 90.0, -1.0) ? 1 : 0, 0);
    failed += RNRules.Expect("heat texts: then send", RNHeatTextRules.Due(10000.0, 9000.0, -1.0) ? 1 : 0, 1);
    failed += RNRules.Expect("heat texts: one a game hour per gang", RNHeatTextRules.Due(10000.0, 9000.0, 9000.0) ? 1 : 0, 0);
    failed += RNRules.Expect("heat texts: every faction has a fixer", RNFixer.Home(n"TygerClaws") * RNFixer.Home(n"Arasaka") * RNFixer.Home(n"Wraiths"), 2 * 8 * 7);
    if failed == 0 {
      RNLog("heat texts self-test passed");
    }
  }
}

// The rules for all of the above, pure (no game calls), checked by RNStreetRules.SelfTest at startup.
public abstract class RNStreetRules {
  public static func FearFromBeating() -> Int32 { return 15; }
  public static func FearFromInterrogation() -> Int32 { return 20; }
  public static func FearFromSparing() -> Int32 { return 5; }
  public static func HateFromSparing() -> Int32 { return -10; }

  // Seconds V must leave a beaten nemesis alive for it to count as sparing him.
  public static func SpareSeconds() -> Float { return 25.0; }
  // Seconds V must hold a grabbed ganger before he talks.
  public static func InterrogateSeconds() -> Float { return 3.0; }

  // A spared nemesis who fears V more than he hates V may leave his faction for V. Heads never do.
  public static func JoinPercent(rank: Int32, hate: Int32, fear: Int32, spared: Int32) -> Int32 {
    if rank >= 4 || fear <= hate || spared <= 0 {
      return 0;
    }
    return RNRules.Clamp(15 * spared + (fear - hate) / 2, 0, 75);
  }

  public static func MaxCrew() -> Int32 { return 4; }

  // Chance (percent) a downed ganger agrees to ride with V when asked (owner 20:19). Fear-based and very low even at
  // full fear, so it cannot be spammed to get exactly who V wants: at most 6, less for higher ranks, none for
  // faction heads or when hate outweighs fear.
  public static func RecruitPercent(rank: Int32, hate: Int32, fear: Int32) -> Int32 {
    if rank >= 4 || fear <= hate {
      return 0;
    }
    return RNRules.Clamp((fear - hate) / 15 - rank, 0, 6);
  }

  // Faction heads (owner, 22:40): never join V's crew; never come out into the world (hunting V or as a tracked
  // lead) until V has a lead on them AND the faction takes V seriously city-wide (feared or an enemy at this level).
  // Only their rank-4 lieutenants know where they are, and even those very rarely give them up.
  public static func HeadRevealPercent() -> Int32 { return 4; }

  // How seriously a faction takes V city-wide: its fear of V, or its enmity (negative respect), whichever is higher.
  public static func Notoriety(cityFear: Int32, cityRespect: Int32) -> Int32 {
    return Max(cityFear, -cityRespect);
  }

  // The heat meter (owner, 22:42 and 22:44): a faction's notoriety for V climbs through five stages. Each stage
  // puts a higher rank of its hierarchy out in the world (sightings, tracked leads) and makes its ordinary gangers
  // tougher. It never stops a member with a grudge from hunting V (except the head, who also needs a lead).
  //   stage 1 from 0: recruits; 2 from 10: rank 2; 3 from 25: rank 3; 4 from 45: rank 4; 5 from 70: the head.
  // City-wide heat is stored on a fixed bar of 1000 units, whatever the Heat speed setting (owner 21:04; see Heat.reds).
  // Stages sit at 10, 25, 45 and 70 percent of it (district standing stays 0 to 100).
  public static func HeatMax() -> Int32 { return 1000; }

  // A percentage of the bar, in units.
  public static func HeatPct(pct: Int32) -> Int32 { return 10 * pct; }

  public static func StageThreshold(stage: Int32) -> Int32 {
    switch RNRules.Clamp(stage, 1, 5) {
      case 1: return 0;
      case 2: return RNStreetRules.HeatPct(10);
      case 3: return RNStreetRules.HeatPct(25);
      case 4: return RNStreetRules.HeatPct(45);
    }
    return RNStreetRules.HeatPct(70);
  }

  public static func Stage(notoriety: Int32) -> Int32 {
    let s = 1;
    while s < 5 && notoriety >= RNStreetRules.StageThreshold(s + 1) {
      s += 1;
    }
    return s;
  }

  public static func StageLabel(stage: Int32) -> String {
    switch stage {
      case 2: return "A problem";
      case 3: return "A threat";
      case 4: return "Public enemy";
      case 5: return "All-out war";
    }
    return "On their radar";
  }

  // The rank a stage lets out is the stage number itself.
  public static func StandingForRank(rank: Int32) -> Int32 {
    return RNStreetRules.StageThreshold(rank);
  }

  // Ordinary (game-spawned) gangers of the faction get tougher with each stage above the first.
  public static func GangerLevelBonus(stage: Int32) -> Float {
    return 2.0 * Cast<Float>(RNRules.Clamp(stage, 1, 5) - 1);
  }

  public static func GangerHealthMultiplier(stage: Int32) -> Float {
    return 1.0 + 0.1 * Cast<Float>(RNRules.Clamp(stage, 1, 5) - 1);
  }

  // ---- Who is about, and who can be revealed (owner, 13:59) ----
  // The heat stage is a colour, the same as the rank frames: grey 1, green 2, blue 3, purple 4, gold 5.

  // Questioning someone of rank questioned (a plain ganger counts as 1) can only give up the next rank up if the
  // faction's heat has reached the questioned rank's colour: a grey at grey heat can give up a green, a green
  // questioned before green heat has no chance of giving up a blue. Never a shortcut up the ladder.
  public static func MayRevealAbove(questionedRank: Int32, stage: Int32) -> Bool {
    return Max(questionedRank, 1) <= stage;
  }

  // The highest rank a vendor or informant can sell a lead on: one above the heat colour, never the head.
  public static func LeadRankCap(stage: Int32) -> Int32 {
    return Min(RNRules.Clamp(stage, 1, 5) + 1, RNRules.MaxRank() - 1);
  }

  // Street groups: ordinary gangers hanging out with one or two named members. Chance each director tick (10 s)
  // while V is on foot, out of combat and nothing else is going on, in hundredths of a percent.
  public static func StreetGroupChance() -> Int32 { return 2200; }
  // Game hours before the next group after one is gone.
  public static func StreetGroupCooldownHours() -> Float { return 0.25; }
  // A street group sometimes has rivals nearby, who start a fight with them (owner 17:08): percent, how far off.
  public static func ClashPercent() -> Int32 { return RNData.Int("Street.ClashPercent", 30); }
  public static func WarClashPercent() -> Int32 { return RNData.Int("Street.WarClashPercent", 65); }
  public static func WarBandPercent() -> Int32 { return RNData.Int("Street.WarBandPercent", 70); }
  // Phase 5: how often a street group has a car at the kerb (when Gang vehicles is on), and which cars (all exist in 2.5).
  public static func CarPercent() -> Int32 { return RNData.Int("Street.CarPercent", 40); }
  public static func ClashDistance() -> Float { return 16.0; }
  // Fights V witnesses between factions count for their relations, up to this many an in-game hour; each may give
  // V a lead on the winning side's members.
  public static func BrawlsPerHour() -> Int32 { return 4; }
  public static func BrawlLeadPercent() -> Int32 { return 35; }
  // Only a fight this close to V counts as seen.
  public static func BrawlSeenDistance() -> Float { return 150.0; }
  // V this far away: the group goes.
  public static func StreetGroupLeaveDistance() -> Float { return 250.0; }
  // How far from V a group turns up.
  public static func StreetGroupMinDistance() -> Float { return 32.0; }
  public static func StreetGroupMaxDistance() -> Float { return 55.0; }
  // Ordinary gangers with them.
  public static func StreetGroupGangers(roll: Int32) -> Int32 { return 2 + roll % 2; }
  // Named members in a group: one, sometimes two.
  public static func StreetGroupNamed(roll: Int32) -> Int32 { return roll < 35 ? 2 : 1; }
  // How far each one in a knot of size n stands from its middle: two face each other about 1.4 m apart.
  public static func StreetKnotRadius(n: Int32) -> Float { return n <= 2 ? 0.7 : 0.55 + 0.2 * Cast<Float>(n); }
  // The group notices V (turns to watch) inside this, and goes back to talking once V is past the forget distance.
  public static func StreetNoticeDistance() -> Float { return 15.0; }
  public static func StreetForgetDistance() -> Float { return 20.0; }
  public static func StreetWatchSeconds() -> Float { return 0.5; }
  // Anger builds while V crowds them: inside 6 m it grows by the seconds there, twice as fast inside 3 m, and V with
  // a weapon out inside 12 m adds as much again. It cools at the same rate otherwise. They turn on V at the limit
  // (about 3 s standing close, 1.5 s in their faces, 1 s armed up close).
  public static func StreetCloseDistance() -> Float { return 6.0; }
  public static func StreetFaceDistance() -> Float { return 3.0; }
  public static func StreetArmedDistance() -> Float { return 12.0; }
  public static func StreetAnger(anger: Float, d: Float, armed: Bool, dt: Float) -> Float {
    let add = 0.0;
    if d <= RNStreetRules.StreetFaceDistance() {
      add += 2.0 * dt;
    } else if d <= RNStreetRules.StreetCloseDistance() {
      add += dt;
    }
    if armed && d <= RNStreetRules.StreetArmedDistance() {
      add += d <= RNStreetRules.StreetCloseDistance() ? 4.0 * dt : 1.5 * dt;
    }
    if add > 0.0 {
      return anger + add;
    }
    return MaxF(0.0, anger - dt);
  }

  // The rank of a named member on the street: the heat colour most of the time, now and then a lower one. Never
  // the head (heads are only met at their hideout, once revealed). roll is 0..99.
  public static func StreetRank(stage: Int32, roll: Int32) -> Int32 {
    let top = RNRules.Clamp(stage, 1, RNRules.MaxRank() - 1);
    if top == 1 || roll < 65 {
      return top;
    }
    return 1 + roll % (top - 1);
  }

  // Hurting a revealed member (one V has a lead on) stirs their faction far more than an ordinary fight: fear added
  // to the faction's heat on the first hit, on beating them, and on killing them.
  public static func FearForHurtingRevealed(rank: Int32) -> Int32 { return 2 + Max(rank, 1); }
  public static func FearForBeatingRevealed(rank: Int32) -> Int32 { return 6 + 3 * Max(rank, 1); }
  public static func FearForKillingRevealed(rank: Int32) -> Int32 { return 10 + 5 * Max(rank, 1); }

  public static func RankMayComeOut(rank: Int32, cityFear: Int32, cityRespect: Int32) -> Bool {
    return RNStreetRules.Notoriety(cityFear, cityRespect) >= RNStreetRules.StandingForRank(rank);
  }

  public static func HeadStandingMet(cityFear: Int32, cityRespect: Int32) -> Bool {
    return RNStreetRules.RankMayComeOut(RNRules.MaxRank(), cityFear, cityRespect);
  }
  // Crew members who come to back V up when a hunter arrives.
  public static func CrewPerHunt() -> Int32 { return 2; }

  // A grabbed ganger talks more readily the more his faction fears V here, and less the higher he stands.
  public static func TalkPercent(rank: Int32, standingFear: Int32) -> Int32 {
    return RNRules.Clamp(75 + standingFear / 4 - 12 * rank, 15, 100);
  }

  // Standing changes for what V does in a district.
  public static func FearForBeating() -> Int32 { return 4; }
  public static func RespectForBeating() -> Int32 { return -2; }
  public static func FearForKilling() -> Int32 { return 6; }
  public static func RespectForKilling() -> Int32 { return -5; }
  public static func RespectForSparing() -> Int32 { return 5; }
  public static func FearForInterrogating() -> Int32 { return 3; }
  public static func RespectForTribute() -> Int32 { return 15; }

  // Labels: 0 Unknown, 1 Known, 2 Respected, 3 Feared, 4 Enemy.
  public static func Standing(fear: Int32, respect: Int32) -> Int32 {
    if respect <= -40 && fear < 40 {
      return 4;
    }
    if fear >= 40 && fear >= respect {
      return 3;
    }
    if respect >= 40 {
      return 2;
    }
    if respect <= -40 {
      return 4;
    }
    return fear != 0 || respect != 0 ? 1 : 0;
  }

  public static func StandingLabel(s: Int32) -> String {
    switch s {
      case 1: return "Known";
      case 2: return "Respected";
      case 3: return "Feared";
      case 4: return "Enemy";
    }
    return "Unknown";
  }

  // Chance a due hunter puts it off while V is in this district: fear makes them hesitate; respect calls off the
  // small fry. Enemies never hesitate.
  public static func PostponePercent(rank: Int32, fear: Int32, respect: Int32) -> Int32 {
    let s = RNStreetRules.Standing(fear, respect);
    if s == 3 {
      return RNRules.Clamp(fear / 2 - 5 * rank, 0, 60);
    }
    if s == 2 && rank <= 2 {
      return 50;
    }
    return 0;
  }

  public static func PostponeHours() -> Float { return 2.0; }

  // Diplomacy prices, in eddies.
  public static func TributeCost(totalHate: Int32) -> Int32 {
    return 1000 + 40 * totalHate;
  }

  public static func PayOffCost(rank: Int32, hate: Int32) -> Int32 {
    return 500 * RNRules.Clamp(rank, 1, 5) + 30 * hate;
  }

  public static func TruceHours() -> Float { return 24.0; }
  // Tribute cools every grudge in the faction by this much.
  public static func TributeCooling() -> Int32 { return 15; }

  // Vendors: like grows once per game day V visits; at InformantLike they start passing V information.
  public static func LikePerVisit() -> Int32 { return 6; }
  public static func InformantLike() -> Int32 { return 30; }
  public static func WarnPercent() -> Int32 { return 60; }
  // Each world tick (6 game hours), the chance an informant has a lead for V, at most once a game day each.
  public static func TipPercent() -> Int32 { return 35; }

  // Buying a lead from an informant in CONTACTS (shares the once-a-game-day limit with their own tips).
  public static func InformantLeadCost() -> Int32 { return 750; }

  public static func MaxTexts() -> Int32 { return 30; }
  public static func MaxPeople() -> Int32 { return 60; }
  // Favours (Phase 4): friends at like 40+ ask, at most once per 36 game hours each, 25% per visit; pay 400; 18 hours to do it.
  public static func TextCategory(kind: Int32) -> Int32 {
    if kind == RNTextKind.Thanks() { return RNLines.TextThanks(); }
    if kind == RNTextKind.Favour() { return RNLines.TextFavour(); }
    if kind == RNTextKind.Fond() { return RNLines.TextFond(); }
    if kind == RNTextKind.Miss() { return RNLines.TextMiss(); }
    return RNLines.TextFavourDone();
  }
  public static func FavourLike() -> Int32 { return 40; }
  public static func FondLike() -> Int32 { return 70; }
  public static func FondVisits() -> Int32 { return 6; }
  public static func FondHours() -> Float { return 48.0; }
  public static func MissHours() -> Float { return 120.0; }
  public static func FavourPay() -> Int32 { return 400; }
  public static func FavourHours() -> Float { return 18.0; }
  public static func FavourGapHours() -> Float { return 36.0; }

  // Phase 4: a vendor's opinion of V (like minus half their dread of V... a shopkeeper V terrorised hates trading with V)
  // sets the price: up to 10% off for a friend, up to 15% more for someone V wronged. Nobody V has not met changes.
  public static func OpinionPrice(opinion: Int32) -> Float {
    if opinion >= 20 {
      return 1.0 - 0.001 * Cast<Float>(Min(opinion, 100));
    }
    if opinion <= -20 {
      return 1.0 + 0.0015 * Cast<Float>(Min(-opinion, 100));
    }
    return 1.0;
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    failed += RNRules.Expect("heads never defect", RNStreetRules.JoinPercent(5, 0, 100, 3), 0);
    failed += RNRules.Expect("street: far away cools", Cast<Int32>(RNStreetRules.StreetAnger(1.0, 20.0, false, 0.5) * 10.0), 5);
    failed += RNRules.Expect("street: close builds", Cast<Int32>(RNStreetRules.StreetAnger(0.0, 5.0, false, 0.5) * 10.0), 5);
    failed += RNRules.Expect("street: in their faces", Cast<Int32>(RNStreetRules.StreetAnger(0.0, 2.0, false, 0.5) * 10.0), 10);
    failed += RNRules.Expect("street: armed close", Cast<Int32>(RNStreetRules.StreetAnger(0.0, 5.0, true, 0.5) * 10.0), 25);
    failed += RNRules.Expect("street: armed at 10 m", Cast<Int32>(RNStreetRules.StreetAnger(0.0, 10.0, true, 0.5) * 10.0), 7);
    failed += RNRules.Expect("looks: family", StrLen(RNLooks.Family("gang__animals_mb_grunt__lvl1_01")), 24);
    failed += RNRules.Expect("looks: no family", StrLen(RNLooks.Family("default")), 0);
    failed += RNRules.Expect("looks: body ma", Equals(RNLooks.Body("Character.jpn_tyger_claws_gangster2_ranged2_shingen_ma"), "ma") ? 1 : 0, 1);
    failed += RNRules.Expect("looks: body mba", Equals(RNLooks.Body("Character.animals_bouncer2_hmelee2_fists_mba_rare"), "mba") ? 1 : 0, 1);
    failed += RNRules.Expect("looks: body wa", Equals(RNLooks.Body("Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"), "wa") ? 1 : 0, 1);
    failed += RNRules.Expect("no defecting while hate wins", RNStreetRules.JoinPercent(2, 60, 50, 2), 0);
    failed += RNRules.Expect("defecting needs sparing", RNStreetRules.JoinPercent(2, 0, 60, 0), 0);
    failed += RNRules.Expect("spared and afraid", RNStreetRules.JoinPercent(2, 20, 60, 1), 35);
    failed += RNRules.Expect("shop place", RNSpawnSpot.ShopPlace("LittleChina_MistysShop") ? 1 : 0, 1);
    failed += RNRules.Expect("street is not a shop", RNSpawnSpot.ShopPlace("Kabuki") ? 1 : 0, 0);
    failed += RNRules.Expect("recruit: low even when terrified", RNStreetRules.RecruitPercent(1, 20, 100), 4);
    failed += RNRules.Expect("recruit: never a head", RNStreetRules.RecruitPercent(4, 0, 100), 0);
    failed += RNRules.Expect("recruit: hate wins", RNStreetRules.RecruitPercent(1, 50, 40), 0);
    failed += RNRules.Expect("recruit: crew cap", RNStreetRules.MaxCrew(), 4);
    failed += RNRules.Expect("talk floor", RNStreetRules.TalkPercent(5, 0), 15);
    failed += RNRules.Expect("plain ganger talks", RNStreetRules.TalkPercent(0, 0), 75);
    failed += RNRules.Expect("feared", RNStreetRules.Standing(50, -20), 3);
    failed += RNRules.Expect("respected", RNStreetRules.Standing(10, 50), 2);
    failed += RNRules.Expect("enemy", RNStreetRules.Standing(10, -50), 4);
    failed += RNRules.Expect("unknown", RNStreetRules.Standing(0, 0), 0);
    failed += RNRules.Expect("enemies never hesitate", RNStreetRules.PostponePercent(1, 10, -60), 0);
    failed += RNRules.Expect("tribute price", RNStreetRules.TributeCost(100), 5000);
    failed += RNRules.Expect("head stays hidden from a stranger", RNStreetRules.HeadStandingMet(100, 0) ? 1 : 0, 0);
    failed += RNRules.Expect("head comes out at war", RNStreetRules.HeadStandingMet(700, 0) ? 1 : 0, 1);
    failed += RNRules.Expect("head comes out for an enemy", RNStreetRules.HeadStandingMet(0, -750) ? 1 : 0, 1);
    failed += RNRules.Expect("head stays in at stage 4", RNStreetRules.HeadStandingMet(699, 0) ? 1 : 0, 0);
    failed += RNRules.Expect("recruits always come out", RNStreetRules.RankMayComeOut(1, 0, 50) ? 1 : 0, 1);
    failed += RNRules.Expect("rank 3 needs 25%", (RNStreetRules.RankMayComeOut(3, RNStreetRules.HeatPct(25) - 1, 0) ? 1 : 0) + (RNStreetRules.RankMayComeOut(3, RNStreetRules.HeatPct(25), 0) ? 2 : 0), 2);
    failed += RNRules.Expect("grey at grey heat gives up a green", RNStreetRules.MayRevealAbove(1, 1) ? 1 : 0, 1);
    failed += RNRules.Expect("green before green heat gives nothing", RNStreetRules.MayRevealAbove(2, 1) ? 1 : 0, 0);
    failed += RNRules.Expect("plain ganger counts as grey", RNStreetRules.MayRevealAbove(0, 1) ? 1 : 0, 1);
    failed += RNRules.Expect("purple at purple heat can name the head", RNStreetRules.MayRevealAbove(4, 4) ? 1 : 0, 1);
    failed += RNRules.Expect("lead cap", RNStreetRules.LeadRankCap(1) * 100 + RNStreetRules.LeadRankCap(3) * 10 + RNStreetRules.LeadRankCap(5), 244);
    failed += RNRules.Expect("street rank at grey", RNStreetRules.StreetRank(1, 99), 1);
    failed += RNRules.Expect("street rank top", RNStreetRules.StreetRank(3, 10), 3);
    failed += RNRules.Expect("street rank lower", RNStreetRules.StreetRank(3, 99), 2);
    failed += RNRules.Expect("no head on the street", RNStreetRules.StreetRank(5, 0), 4);
    failed += RNRules.Expect("revealed kill heat", RNStreetRules.FearForKillingRevealed(2), 20);
    failed += RNRules.Expect("stages", RNStreetRules.Stage(0) * 10000 + RNStreetRules.Stage(100) * 1000 + RNStreetRules.Stage(449) * 100 + RNStreetRules.Stage(450) * 10 + RNStreetRules.Stage(1000), 12345);
    return failed;
  }
}

public class RNStreetSystem extends ScriptableSystem {
  private persistent let m_standings: array<ref<RNStanding>>;
  private persistent let m_truces: array<ref<RNTruce>>;
  private persistent let m_people: array<ref<RNPerson>>;
  private persistent let m_texts: array<ref<RNText>>;
  private persistent let m_nextPersonId: Int32;
  // Saves from before Phase 2 get a starting standing from their history, once.
  private persistent let m_seeded: Bool;
  // 1 once the city-wide heat is on the fixed bar of 1000 units (owner 21:04); saves from before it hold 0 to 100.
  private persistent let m_heatUnits: Int32;
  // Heat stage changes waiting for their fixer text (not saved: a change lost to a reload is only a text).
  private let m_hsGang: array<CName>;
  private let m_hsFrom: array<Int32>;
  private let m_hsTo: array<Int32>;
  private let m_hsAt: array<Float>;
  private let m_hsSentGang: array<CName>;
  private let m_hsSentAt: array<Float>;

  public static func Get(game: GameInstance) -> ref<RNStreetSystem> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Core.RNStreetSystem") as RNStreetSystem;
  }

  // Older saves held city heat as 0 to 100; it is now 0 to 1000, so the same percentage carries over.
  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    if this.m_heatUnits == 0 {
      for s in this.m_standings {
        if !TDBID.IsValid(s.district) {
          s.fear = s.fear * 10;
          s.respect = s.respect * 10;
        }
      }
      this.m_heatUnits = 1;
      RNLog("heat: older save, city heat converted to the 1000-unit bar");
    }
  }

  public func OnAttach() -> Void {
    // The street rules' own self-test runs inside RNRules.SelfTest (Core/System.reds OnAttach).
    RNLog("traffic rules self-test: " + (RNTrafficRules.SelfTest() ? "all passed" : "FAILED"));
    RNLog("own records self-test: " + (RNOwnRecords.SelfTest() ? "all passed" : "FAILED"));
  }

  private func Now() -> Float {
    return GameInstance.GetTimeSystem(this.GetGameInstance()).GetGameTimeStamp();
  }

  // ---- districts ----

  // The district V is in, one level below the whole city (Watson, Westbrook, ...), or an empty id.
  public func CurrentDistrict() -> TweakDBID {
    let prevention = GameInstance.GetScriptableSystemsContainer(this.GetGameInstance()).Get(n"PreventionSystem") as PreventionSystem;
    if !IsDefined(prevention) {
      return TDBID.None();
    }
    let d = prevention.GetCurrentDistrict();
    if !IsDefined(d) {
      return TDBID.None();
    }
    let rec = d.GetDistrictRecord();
    if !IsDefined(rec) {
      return d.GetDistrictID();
    }
    // Walk up until the parent is the city itself.
    let guard = 0;
    while IsDefined(rec.ParentDistrict()) && IsDefined(rec.ParentDistrict().ParentDistrict()) && guard < 6 {
      rec = rec.ParentDistrict();
      guard += 1;
    }
    return rec.GetID();
  }

  // Where V is, one level below the district (Kabuki in Watson, Japantown in Westbrook), or the district when the
  // game has nothing smaller there, or an empty id. For the boss fight news (Core/BossNews.reds).
  public func CurrentSubDistrict() -> TweakDBID {
    let prevention = GameInstance.GetScriptableSystemsContainer(this.GetGameInstance()).Get(n"PreventionSystem") as PreventionSystem;
    if !IsDefined(prevention) || !IsDefined(prevention.GetCurrentDistrict()) {
      return TDBID.None();
    }
    let rec = prevention.GetCurrentDistrict().GetDistrictRecord();
    if !IsDefined(rec) {
      return this.CurrentDistrict();
    }
    // Walk up until the parent is the district (RNBossNews.TopDistrict): the sub-district V is in.
    let top = RNBossNews.TopDistrict(rec);
    let guard = 0;
    while IsDefined(rec.ParentDistrict()) && rec != top && rec.ParentDistrict() != top && guard < 8 {
      rec = rec.ParentDistrict();
      guard += 1;
    }
    return rec.GetID();
  }

  // Factions with a presence where V is (the game's own list per district, from the smallest area up).
  public func FactionsHere() -> array<CName> {
    let out: array<CName>;
    let prevention = GameInstance.GetScriptableSystemsContainer(this.GetGameInstance()).Get(n"PreventionSystem") as PreventionSystem;
    if !IsDefined(prevention) || !IsDefined(prevention.GetCurrentDistrict()) {
      return out;
    }
    let rec = prevention.GetCurrentDistrict().GetDistrictRecord();
    let guard = 0;
    while IsDefined(rec) && guard < 6 {
      let i = 0;
      while i < rec.GetGangsCount() {
        let g = rec.GetGangsItem(i);
        if IsDefined(g) {
          let name = g.EnumName();
          if RNRules.IsNemesisFaction(name) && !ArrayContains(out, name) {
            ArrayPush(out, name);
          }
        }
        i += 1;
      }
      rec = rec.ParentDistrict();
      guard += 1;
    }
    return out;
  }

  public func FactionStage(gang: CName) -> Int32 {
    let city = this.CityStanding(gang);
    return RNStreetRules.Stage(RNStreetRules.Notoriety(city.fear, city.respect));
  }

  public static func DistrictName(id: TweakDBID) -> String {
    if !TDBID.IsValid(id) {
      return "Night City";
    }
    let r = TweakDBInterface.GetDistrictRecord(id);
    if !IsDefined(r) {
      return "Night City";
    }
    let n = GetLocalizedText(r.LocalizedName());
    return NotEquals(n, "") ? n : "Night City";
  }

  // ---- standing ----

  public func StandingAt(gang: CName, district: TweakDBID) -> ref<RNStanding> {
    for s in this.m_standings {
      if Equals(s.gang, gang) && s.district == district {
        return s;
      }
    }
    if ArraySize(this.m_standings) == 0 {
      this.m_heatUnits = 1;
    }
    let s = new RNStanding();
    s.gang = gang;
    s.district = district;
    ArrayPush(this.m_standings, s);
    return s;
  }

  // Changes standing with a faction in the district V is in now, and city-wide (the faction's overall view of V).
  // gangStarted: the harm was done fighting off something the gang sent (a hunt, an on-sight attack): the heat counts,
  // but the lay-low wait is not restarted (owner 23:24).
  public func Shift(gang: CName, dFear: Int32, dRespect: Int32, opt gangStarted: Bool) -> Void {
    if !RNRules.IsNemesisFaction(gang) {
      return;
    }
    // Living City (LC3a): harm nobody saw leaves no heat (it waits in a pool until V is identified).
    let fearIn = dFear;
    let respIn = dRespect;
    let lc = RNLivingCity.Get(this.GetGameInstance());
    if IsDefined(lc) && (dFear > 0 || dRespect < 0) {
      let harm = lc.Recognise(gang, dFear, dRespect);
      fearIn = harm.fear;
      respIn = harm.respect;
    }
    // Heat builds at half speed (owner 16:26): fear gained and respect lost are halved (rounded up, never to zero).
    let df = RNHeatRules.Slow(fearIn);
    let dr = respIn < 0 ? -RNHeatRules.Slow(-respIn) : respIn;
    let here = this.StandingAt(gang, this.CurrentDistrict());
    here.fear = RNRules.Clamp(here.fear + df, 0, 100);
    here.respect = RNRules.Clamp(here.respect + dr, -100, 100);
    let city = this.StandingAt(gang, TDBID.None());
    // The city-wide bar is in units: each point of gain is worth 1000 / bar size units (the Heat speed setting).
    let mult = RealNRAGESystem.Get(this.GetGameInstance()).HeatMult();
    let was = this.Heat(gang);
    city.fear = RNRules.Clamp(city.fear + df * mult, 0, RNStreetRules.HeatMax());
    city.respect = RNRules.Clamp(city.respect + dr * mult, -RNStreetRules.HeatMax(), RNStreetRules.HeatMax());
    this.LogHeat(gang, was, "fear " + ToString(dFear) + " respect " + ToString(dRespect) + (fearIn < dFear ? " (partly unseen)" : (fearIn > dFear ? " (plus pooled)" : ""))
      + (gangStarted && RNHeatRules.HuntFightsKeepTimer() ? " (hunt fight, timer kept)" : ""));
    if (df > 0 || dr < 0) && !(gangStarted && RNHeatRules.HuntFightsKeepTimer()) {
      city.lastHurt = RealNRAGESystem.Get(this.GetGameInstance()).Now();
    }
    // Phase 3 rumours: word of what V did gets around the other factions on these streets (a quarter of the fear).
    let heard = RNTurfRules.RumourShare(df);
    if heard > 0 {
      for f in this.FactionsHere() {
        if NotEquals(f, gang) {
          let theirs = this.StandingAt(f, TDBID.None());
          theirs.fear = RNRules.Clamp(theirs.fear + heard * mult, 0, RNStreetRules.HeatMax());
        }
      }
    }
  }

  public func IsSeeded() -> Bool { return this.m_seeded; }
  public func MarkSeeded() -> Void { this.m_seeded = true; }

  public func StandingsFor(gang: CName) -> array<ref<RNStanding>> {
    let out: array<ref<RNStanding>>;
    for s in this.m_standings {
      if Equals(s.gang, gang) && TDBID.IsValid(s.district) {
        ArrayPush(out, s);
      }
    }
    return out;
  }

  // V has left this gang alone for the lay-low wait (12 game hours): it sends no new hunts (switch Hunt.QuietAfterLayLow).
  public func HuntsQuiet(gang: CName) -> Bool {
    return RNHeatRules.QuietStopsHunts() && RNHeatRules.IsQuiet(RealNRAGESystem.Get(this.GetGameInstance()).Now(), this.CityStanding(gang).lastHurt);
  }

  public func CityStanding(gang: CName) -> ref<RNStanding> {
    return this.StandingAt(gang, TDBID.None());
  }

  // ---- truces ----

  public func HasTruce(gang: CName) -> Bool {
    let now = this.Now();
    for t in this.m_truces {
      if Equals(t.gang, gang) && t.until > now {
        return true;
      }
    }
    return false;
  }

  public func TruceEnds(gang: CName) -> Float {
    for t in this.m_truces {
      if Equals(t.gang, gang) {
        return t.until;
      }
    }
    return 0.0;
  }

  public func SetTruce(gang: CName, hours: Float) -> Void {
    let until = this.Now() + hours * RNRules.Hour();
    for t in this.m_truces {
      if Equals(t.gang, gang) {
        t.until = until;
        return;
      }
    }
    let t = new RNTruce();
    t.gang = gang;
    t.until = until;
    ArrayPush(this.m_truces, t);
  }

  // ---- people ----

  // V opened a vendor's shop. Like grows once per game day; enough of it and they become V's informant.
  public func Visit(vendorID: TweakDBID, opt charID: TweakDBID, opt own: String) -> ref<RNPerson> {
    if !TDBID.IsValid(vendorID) {
      return null;
    }
    let now = this.Now();
    let p: ref<RNPerson>;
    for x in this.m_people {
      if x.vendorID == vendorID {
        p = x;
      }
    }
    if !IsDefined(p) {
      if ArraySize(this.m_people) >= RNStreetRules.MaxPeople() {
        this.ForgetOne();
      }
      this.m_nextPersonId += 1;
      p = new RNPerson();
      p.id = this.m_nextPersonId;
      p.vendorID = vendorID;
      p.district = this.CurrentDistrict();
      ArrayPush(this.m_people, p);
    }
    if TDBID.IsValid(charID) {
      // The display name as text (the NPC's own string is an unresolved key); worked out on every visit so a wrong guess heals.
      let rec = TweakDBInterface.GetCharacterRecord(charID);
      let shown = IsDefined(rec) ? GetLocalizedTextByKey(rec.DisplayName()) : own;
      let wasNamed = p.named;
      p.charID = charID;
      p.named = RNPerson.OwnName(shown, p.Role());
      if NotEquals(p.named, wasNamed) || p.met == 0 {
        RNLog("street: " + (p.named ? "named character " : "generic vendor ") + "'" + shown + "' (shop " + p.Role() + ")");
      }
    }
    p.met += 1;
    if p.met == 1 || now - p.lastVisit >= 24.0 * RNRules.Hour() {
      p.like = RNRules.Clamp(p.like + RNStreetRules.LikePerVisit(), -100, 100);
    }
    // They fear V as much as the street around them does.
    let worst = 0;
    for s in this.m_standings {
      if s.district == p.district && s.fear > worst {
        worst = s.fear;
      }
    }
    p.fear = worst / 2;
    p.lastVisit = now;
    if !p.informant && p.like >= RNStreetRules.InformantLike() {
      p.informant = true;
      p.lastTip = now;
      this.Send(RNTextKind.Informant(), 0, p.id, n"");
    }
    this.OfferFavour(p, now);
    if !p.fond && p.like >= RNStreetRules.FondLike() && p.met >= RNStreetRules.FondVisits() && !RealNRAGESystem.Get(this.GetGameInstance()).RomanceOff() {
      p.fond = true;
      p.lastFondText = now;
      RNLog("street: " + p.Name() + " has grown fond of V");
    }
    RNLog("street: visited " + p.Name() + ", met " + ToString(p.met) + ", like " + ToString(p.like)
      + ", fear " + ToString(p.fear) + (p.informant ? ", informant" : ""));
    return p;
  }

  // Makes room: the least-liked non-informant goes.
  private func ForgetOne() -> Void {
    let worst = -1;
    let i = 0;
    while i < ArraySize(this.m_people) {
      if !this.m_people[i].informant && (worst < 0 || this.m_people[i].like < this.m_people[worst].like) {
        worst = i;
      }
      i += 1;
    }
    if worst >= 0 {
      ArrayErase(this.m_people, worst);
    }
  }

  // V hurt or threatened a vendor (Phase 4): they remember, like drops, fear rises. At most once a minute.
  public func OnVendorHurt(vendorID: TweakDBID, charID: TweakDBID, own: String) -> Void {
    let p = this.Visit(vendorID, charID, own);
    let now = this.Now();
    if !IsDefined(p) || (p.lastHurt > 0.0 && now - p.lastHurt < 60.0) {
      return;
    }
    p.lastHurt = now;
    p.memory = RNMemory.With(p.memory, RNMemory.Threatened());
    p.like = RNRules.Clamp(p.like - 25, -100, 100);
    p.fear = RNRules.Clamp(p.fear + 20, 0, 100);
    // Word travels: others in the same district hear of it and think less of V (rumours).
    for o in this.m_people {
      if o.id != p.id && o.district == p.district {
        o.like = RNRules.Clamp(o.like - 4, -100, 100);
        o.fear = RNRules.Clamp(o.fear + 5, 0, 100);
      }
    }
    RNLog("street: " + p.Name() + " remembers being threatened (like " + ToString(p.like) + ")");
  }

  // Opinions fade (Phase 4a): every slow turn (6 game hours) like and fear drift toward 0, and the goodwill of a
  // well-liked person spreads to one neighbour in their district. Informants keep their like (they are friends).
  // Light romance (4c): a fond person texts now and then (every 48 hours at most, 25% per turn) and misses V after 5 days.
  // Fondness fades if V is disliked or the setting is switched off. Nothing is ever forced on V: just texts and greetings.
  private func FondTurn(p: ref<RNPerson>, off: Bool) -> Void {
    if !p.fond {
      return;
    }
    if off || p.like < 30 {
      p.fond = false;
      return;
    }
    let now = this.Now();
    if now - p.lastFondText < RNStreetRules.FondHours() * RNRules.Hour() {
      return;
    }
    if now - p.lastVisit >= RNStreetRules.MissHours() * RNRules.Hour() && RandRange(0, 100) < 50 {
      p.lastFondText = now;
      this.SendLine(RNTextKind.Miss(), p.id, n"");
    } else if RandRange(0, 100) < 25 {
      p.lastFondText = now;
      this.SendLine(RNTextKind.Fond(), p.id, n"");
    }
  }

  public func DriftTurn() -> Void {
    for p in this.m_people {
      if p.like > 0 && !p.informant {
        p.like -= 1;
      } else if p.like < 0 {
        p.like += 1;
      }
      if p.fear > 0 {
        p.fear -= 2;
      }
      this.FondTurn(p, RealNRAGESystem.Get(this.GetGameInstance()).RomanceOff());
      if p.like >= 50 && RandRange(0, 100) < 30 {
        for o in this.m_people {
          if o.id != p.id && o.district == p.district && o.like < 40 && o.like >= 0 {
            o.like = RNRules.Clamp(o.like + 2, -100, 100);
            RNLog("street: goodwill of " + p.Name() + " reaches " + o.Name());
            break;
          }
        }
      }
    }
  }

  // V beat a gang's member (Phase 4): people in this district are grateful, at most once a game hour each.
  public func OnHelped(gang: CName) -> Void {
    let now = this.Now();
    let here = this.CurrentDistrict();
    for p in this.m_people {
      // A favour asked of V, done.
      if NotEquals(p.favourGang, n"") && Equals(p.favourGang, gang) {
        if now <= p.favourUntil {
          GameInstance.GetTransactionSystem(this.GetGameInstance()).GiveMoney(GetPlayer(this.GetGameInstance()), RNStreetRules.FavourPay(), n"money");
          p.like = RNRules.Clamp(p.like + 8, -100, 100);
          this.SendLine(RNTextKind.FavourDone(), p.id, gang);
        }
        p.favourGang = n"";
      }
      if p.informant && p.district == here && p.like >= 30 && RandRange(0, 100) < 15
        && (p.lastThanks <= 0.0 || now - p.lastThanks >= 12.0 * RNRules.Hour()) {
        p.lastThanks = now;
        this.SendLine(RNTextKind.Thanks(), p.id, gang);
      }
      if p.district == here && (p.lastHelped <= 0.0 || now - p.lastHelped >= RNRules.Hour()) {
        p.lastHelped = now;
        p.memory = RNMemory.With(p.memory, RNMemory.Helped());
        p.like = RNRules.Clamp(p.like + 2, -100, 100);
      }
    }
  }

  // A friend with a favour to ask (Phase 4): a text names a faction around here.
  private func OfferFavour(p: ref<RNPerson>, now: Float) -> Void {
    if p.like < RNStreetRules.FavourLike() || NotEquals(p.favourGang, n"") || RandRange(0, 100) >= 25 {
      return;
    }
    if p.lastFavour > 0.0 && now - p.lastFavour < RNStreetRules.FavourGapHours() * RNRules.Hour() {
      return;
    }
    let here = this.FactionsHere();
    if ArraySize(here) == 0 {
      return;
    }
    p.favourGang = here[RandRange(0, ArraySize(here))];
    p.favourUntil = now + RNStreetRules.FavourHours() * RNRules.Hour();
    p.lastFavour = now;
    this.SendLine(RNTextKind.Favour(), p.id, p.favourGang);
  }

  // A text whose wording is line number variant of its dialogue category; never the line that kind used last.
  public func SendLine(kind: Int32, personId: Int32, gang: CName) -> Void {
    let pool = RNDialogue.Lines(RNStreetRules.TextCategory(kind));
    let n = ArraySize(pool);
    let last = -1;
    for t in this.m_texts {
      if t.kind == kind {
        last = t.variant;
      }
    }
    let v = RandRange(0, Max(n, 1));
    if v == last && n > 1 {
      v = (v + 1) % n;
    }
    this.SendVariant(kind, 0, personId, gang, v);
  }

  // How they feel about V: like, soured by fear (a frightened shopkeeper does not warm to V). 0 if never met.
  public func OpinionOf(vendorID: TweakDBID) -> Int32 {
    for x in this.m_people {
      if x.vendorID == vendorID {
        return x.like - x.fear / 2;
      }
    }
    return 0;
  }

  public func People() -> array<ref<RNPerson>> {
    return this.m_people;
  }

  public func FindPerson(id: Int32) -> ref<RNPerson> {
    for p in this.m_people {
      if p.id == id {
        return p;
      }
    }
    return null;
  }

  public func Informants() -> array<ref<RNPerson>> {
    let out: array<ref<RNPerson>>;
    for p in this.m_people {
      if p.informant {
        ArrayPush(out, p);
      }
    }
    return out;
  }

  public func AnyInformant() -> ref<RNPerson> {
    let list = this.Informants();
    if ArraySize(list) == 0 {
      return null;
    }
    return list[RandRange(0, ArraySize(list))];
  }

  // ---- texts ----

  // The fixer of the district V is in (1-8).
  public func FixerHere() -> Int32 {
    return RNFixer.For(RNStreetSystem.DistrictName(this.CurrentDistrict()));
  }

  // A gang's job for V, passed on by the fixer of the district V is in.
  // With Journal jobs on, the fixer's phone thread carries it (Nemesis/Journal.reds); the text is still kept here.
  public func SendFixerJob(recId: Int32, gang: CName) -> Void {
    let who = this.FixerHere();
    let phoned = RNJobs.Get(this.GetGameInstance()).Offer(who, recId);
    this.SendVariant(RNTextKind.FixerJob(), recId, 0, gang, who * 1000 + RandRange(0, 1000), phoned);
  }

  public func Send(kind: Int32, recId: Int32, personId: Int32, gang: CName) -> Void {
    this.SendVariant(kind, recId, personId, gang, RandRange(0, 3));
  }

  // variant picks the wording; a few kinds use it for an id instead (RNTextKind.Hostage: the crew member).
  // quiet: kept in CONTACTS but no pop-up (the phone already showed it).
  public func SendVariant(kind: Int32, recId: Int32, personId: Int32, gang: CName, variant: Int32, opt quiet: Bool) -> Void {
    let t = new RNText();
    t.kind = kind;
    t.recId = recId;
    t.personId = personId;
    t.gang = gang;
    t.time = this.Now();
    t.variant = variant;
    ArrayPush(this.m_texts, t);
    while ArraySize(this.m_texts) > RNStreetRules.MaxTexts() {
      ArrayErase(this.m_texts, 0);
    }
    let line = this.TextLine(t);
    if NotEquals(line, "") {
      RealNRAGESystem.Get(this.GetGameInstance()).AddEvent(RNEventKind.Message(), gang, n"", recId, personId, t.variant, kind);
      if quiet {
        return;
      }
      if RNTextKind.FromFaction(kind) && NotEquals(gang, n"") {
        RNNotify(this.GetGameInstance(), RNRules.FactionName(gang) + ":\nText: " + line);
      } else {
        RNNotify(this.GetGameInstance(), "Text from " + this.Sender(t) + "\n" + line);
      }
    }
  }

  public func Texts() -> array<ref<RNText>> {
    return this.m_texts;
  }

  public func Sender(t: ref<RNText>) -> String {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    if t.personId != 0 {
      let p = this.FindPerson(t.personId);
      return IsDefined(p) ? p.Name() : "Unknown";
    }
    if t.kind == RNTextKind.FixerJob() {
      return RNFixer.Name(t.variant / 1000);
    }
    if t.kind == RNTextKind.FixerHeat() {
      return RNFixer.Name(RNHeatTextRules.Fixer(t.variant));
    }
    let r = core.FindRecord(t.recId);
    if RNTextKind.FromFaction(t.kind) || !IsDefined(r) {
      return RNRules.FactionName(t.gang);
    }
    return r.Nick();
  }

  private func CrewName(id: Int32) -> String {
    let r = RealNRAGESystem.Get(this.GetGameInstance()).FindRecord(id);
    return IsDefined(r) ? r.Name() : "your friend";
  }

  // ---- full heat (Core/Heat.reds) ----

  public func Heat(gang: CName) -> Int32 {
    let city = this.CityStanding(gang);
    return RNStreetRules.Notoriety(city.fear, city.respect);
  }

  public func HasContract(gang: CName) -> Bool {
    return this.CityStanding(gang).contract;
  }

  // Brings the city-wide heat down to at most target (fear down, hatred toward zero).
  public func CapHeat(gang: CName, target: Int32) -> Void {
    let city = this.CityStanding(gang);
    city.fear = Min(city.fear, target);
    if city.respect < -target {
      city.respect = -target;
    }
  }

  public func Cool(gang: CName, n: Int32, respect: Int32, opt quietLog: Bool) -> Void {
    let city = this.CityStanding(gang);
    // Every way down (laying low, work for them, giving someone up, sending a defector home) uses the cooling scale.
    let mult = RealNRAGESystem.Get(this.GetGameInstance()).HeatCoolMult();
    let was = this.Heat(gang);
    city.fear = RNHeatRules.CoolFear(city.fear, n * mult);
    city.respect = RNRules.Clamp(RNHeatRules.CoolRespect(city.respect, n * mult) + respect * mult, -RNStreetRules.HeatMax(), RNStreetRules.HeatMax());
    // Laying low cools every turn: only a stage change is worth a line then.
    if !quietLog || RNStreetRules.Stage(was) != RNStreetRules.Stage(this.Heat(gang)) {
      this.LogHeat(gang, was, quietLog ? "laying low" : "cooled " + ToString(n));
    }
  }

  // A flat drop on the 1000-unit bar, whatever the Heat speed setting (the boss's death, owner 2026-12-10: half the bar).
  public func DropHeat(gang: CName, units: Int32, why: String) -> Void {
    let city = this.CityStanding(gang);
    let was = this.Heat(gang);
    city.fear = RNHeatRules.CoolFear(city.fear, units);
    city.respect = RNHeatRules.CoolRespect(city.respect, units);
    this.LogHeat(gang, was, why);
  }

  // One line per change of a faction's city-wide heat, so a play test log shows the whole story of the bar.
  private func LogHeat(gang: CName, was: Int32, why: String) -> Void {
    let now = this.Heat(gang);
    if now == was {
      return;
    }
    let s0 = RNStreetRules.Stage(was);
    let s1 = RNStreetRules.Stage(now);
    RNLog("heat: " + NameToString(gang) + " " + FloatToStringPrec(Cast<Float>(was) / 10.0, 1) + "% -> "
      + FloatToStringPrec(Cast<Float>(now) / 10.0, 1) + "% (" + why + ")" + (s0 != s1 ? ", stage " + ToString(s0) + " -> " + ToString(s1) : ""));
    if s0 != s1 {
      this.NoteStage(gang, s0, s1);
    }
  }

  // ---- fixer texts on heat stages (owner 23:03) ----

  private func NoteStage(gang: CName, from: Int32, to: Int32) -> Void {
    let i = ArrayFindFirst(this.m_hsGang, gang);
    if i >= 0 {
      this.m_hsTo[i] = to;
      this.m_hsAt[i] = this.Now();
      return;
    }
    ArrayPush(this.m_hsGang, gang);
    ArrayPush(this.m_hsFrom, from);
    ArrayPush(this.m_hsTo, to);
    ArrayPush(this.m_hsAt, this.Now());
  }

  // Called every Director tick: sends the stage texts that have settled and whose gang has not had one this hour.
  public func FlushHeatTexts() -> Void {
    let now = this.Now();
    let i = ArraySize(this.m_hsGang) - 1;
    while i >= 0 {
      let gang = this.m_hsGang[i];
      let j = ArrayFindFirst(this.m_hsSentGang, gang);
      let last = j >= 0 ? this.m_hsSentAt[j] : -1.0;
      if RNHeatTextRules.Due(now, this.m_hsAt[i], last) {
        let from = this.m_hsFrom[i];
        let to = this.m_hsTo[i];
        ArrayErase(this.m_hsGang, i);
        ArrayErase(this.m_hsFrom, i);
        ArrayErase(this.m_hsTo, i);
        ArrayErase(this.m_hsAt, i);
        if from == to {
          RNLog("heat text: " + NameToString(gang) + " ended back at stage " + ToString(to) + ", no text");
        } else if this.SendHeatText(gang, from, to) {
          if j >= 0 {
            this.m_hsSentAt[j] = now;
          } else {
            ArrayPush(this.m_hsSentGang, gang);
            ArrayPush(this.m_hsSentAt, now);
          }
        }
      }
      i -= 1;
    }
  }

  private func SendHeatText(gang: CName, from: Int32, to: Int32) -> Bool {
    if !RNHeatTextRules.On() {
      return false;
    }
    let home = RNFixer.Home(gang);
    let who = home;
    // Only a fixer V has met (their contact is open in the phone), else Regina; nobody before the story brings them in.
    let jobs = RNJobs.Get(this.GetGameInstance());
    if IsDefined(jobs) && jobs.Loaded() {
      who = jobs.FixerFor(home);
    }
    if who == 0 {
      RNLog("heat text: " + NameToString(gang) + " stage " + ToString(from) + " -> " + ToString(to) + ", no fixer met yet");
      return false;
    }
    let pool = RNDialogue.Lines(RNHeatTextRules.Pool(who, from, to));
    let n = ArraySize(pool);
    if n == 0 {
      return false;
    }
    // Standing in for a fixer V hasn't met, Regina also draws on her stand-in lines ("not my usual crowd").
    let standing = who != home;
    // Stored first: ArraySize on a call result reads an empty temporary (redscript 0.5.32).
    let stand = RNDialogue.Lines(RNLines.HeatStandIn(to > from, to - 1));
    let m = standing ? ArraySize(stand) : 0;
    // Never one of the last 3 lines this fixer sent for the same change, whichever gang it was about.
    let key = RNHeatTextRules.Encode(who, from, to, 0);
    let recent: array<Int32>;
    let k = ArraySize(this.m_texts) - 1;
    while k >= 0 && ArraySize(recent) < RNHeatTextRules.Recent() {
      let t = this.m_texts[k];
      if t.kind == RNTextKind.FixerHeat() && RNHeatTextRules.SameChange(t.variant, key) {
        ArrayPush(recent, RNHeatTextRules.Pick(t.variant));
      }
      k -= 1;
    }
    let pick = RNHeatTextRules.Choose(n, m, recent);
    RNLog("heat text: " + RNFixer.Name(who) + (standing ? " (standing in for " + RNFixer.Name(home) + ")" : "") + " on the "
      + RNRules.FactionName(gang) + ", stage " + ToString(from) + " -> " + ToString(to) + ", line " + ToString(pick));
    this.SendVariant(RNTextKind.FixerHeat(), 0, 0, gang, RNHeatTextRules.Encode(who, from, to, pick));
    return true;
  }

  // A hunter's fair warning ("I'm coming for you"): a random line from the gang's pool for the hunter's personality.
  public func SendFairWarning(recId: Int32, gang: CName) -> Void {
    let r = RealNRAGESystem.Get(this.GetGameInstance()).FindRecord(recId);
    if IsDefined(r) {
      this.SendPersonal(RNTextKind.ImComing(), r);
    }
  }

  // One of the personal texts (RNTextKind.ImBack / ImComing / ImBackComing) from a gang member, in their gang's voice
  // and their own personality, never one of the last few of the same kind that gang sent for that personality.
  public func SendPersonal(kind: Int32, r: ref<NemesisRecord>) -> Void {
    let persona = RNPersona.Of(r);
    let pool = RNPersonalTexts.Pool(r.gang, persona, RNGangTextType.OfKind(kind));
    let n = ArraySize(pool);
    if n == 0 {
      return;
    }
    let recent: array<Int32>;
    let k = ArraySize(this.m_texts) - 1;
    while k >= 0 && ArraySize(recent) < RNPersonalTexts.Recent() {
      let t = this.m_texts[k];
      if t.kind == kind && Equals(t.gang, r.gang) && RNPersonalTexts.Persona(t.variant) == persona {
        ArrayPush(recent, RNPersonalTexts.Index(t.variant));
      }
      k -= 1;
    }
    let pick = RNHuntTexts.Choose(n, recent);
    RNLog("personal text: " + r.Name() + " (" + RNRules.FactionName(r.gang) + ", " + RNPersona.Label(persona) + ") kind "
      + ToString(kind) + ", line " + ToString(pick) + " of " + ToString(n));
    this.SendVariant(kind, r.id, 0, r.gang, RNPersonalTexts.Encode(persona, pick));
  }

  // Dev key: the next stage text for the faction that hates V most goes now, one stage up (or down from gold).
  public func DevHeatText(gang: CName) -> Void {
    let s = RNStreetRules.Stage(this.Heat(gang));
    let to = s < 5 ? s + 1 : s - 1;
    if !this.SendHeatText(gang, s, to) {
      RNNotify(this.GetGameInstance(), "RealNRAGE dev: no fixer text (switched off, or no fixer met yet).");
    }
  }

  // A faction with a contract on V that holds a hideout in V's district (n"" if none).
  public func ContractTurfHere() -> CName {
    let here = this.CurrentDistrict();
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    if !IsDefined(turf) || !TDBID.IsValid(here) {
      return n"";
    }
    for f in RNRules.NemesisFactions() {
      if this.HasContract(f) {
        let ds = turf.Districts(f);
        if ArrayContains(ds, here) {
          return f;
        }
      }
    }
    return n"";
  }

  // The message itself, written fresh for this mod. Built when shown, so nothing but numbers is saved.
  public func TextLine(t: ref<RNText>) -> String {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let r = core.FindRecord(t.recId);
    let who = IsDefined(r) ? RNRules.Title(r.NameGang(), r.rank) + " " + r.Name() : "someone";
    let faction = RNRules.FactionName(IsDefined(r) ? r.NameGang() : t.gang);
    if t.kind == RNTextKind.FixerJob() {
      let pool = RNDialogue.Lines(RNLines.Fixer(t.variant / 1000));
      if ArraySize(pool) == 0 || !IsDefined(r) {
        return "";
      }
      let l = pool[(t.variant % 1000) % ArraySize(pool)];
      l = StrReplaceAll(l, "{nick}", r.Nick());
      l = StrReplaceAll(l, "{name}", r.Name());
      l = StrReplaceAll(l, "{title}", RNRules.Title(r.NameGang(), r.rank));
      l = StrReplaceAll(l, "{gang}", RNRules.FactionName(t.gang));
      l = StrReplaceAll(l, "{other}", RNRules.FactionName(r.NameGang()));
      return StrReplaceAll(l, "{cost}", ToString(300 + 150 * r.rank));
    }
    if t.kind == RNTextKind.FixerHeat() {
      return StrReplaceAll(RNHeatTextRules.Line(t.variant), "{gang}", RNRules.FactionName(t.gang));
    }
    if t.kind == RNTextKind.FairWarning() {
      return RNHuntTexts.Line(t.gang, t.variant);
    }
    if RNTextKind.Personal(t.kind) {
      return RNPersonalTexts.Line(t.gang, t.kind, t.variant);
    }
    if t.kind == RNTextKind.HeirText() {
      let pool = RNDialogue.Lines(RNBossRewards.HeirTextCat(t.gang));
      let dead = core.FindRecord(t.variant / 1000);
      if ArraySize(pool) == 0 || !IsDefined(r) {
        return "";
      }
      let l = pool[(t.variant % 1000) % ArraySize(pool)];
      l = StrReplaceAll(l, "{name}", IsDefined(dead) ? dead.Name() : "your last boss");
      return StrReplaceAll(l, "{boss}", RNBossNews.ShortTitle(t.gang, r.female));
    }
    if t.kind >= RNTextKind.Thanks() {
      let lines = RNDialogue.Lines(RNStreetRules.TextCategory(t.kind));
      if ArraySize(lines) == 0 {
        return "";
      }
      let l = lines[t.variant % ArraySize(lines)];
      l = StrReplaceAll(l, "{gang}", RNRules.FactionName(t.gang));
      l = StrReplaceAll(l, "{district}", RNStreetSystem.DistrictName(this.CurrentDistrict()));
      return StrReplaceAll(l, "{cost}", ToString(RNStreetRules.FavourPay()));
    }
    switch t.kind {
      case RNTextKind.Taunt():
        if t.variant == 0 { return "Still breathing, V. Bet that keeps you up at night."; }
        if t.variant == 1 { return "You should've made sure. Next time I make sure."; }
        return "Every scar's got your name on it. See you soon.";
      case RNTextKind.Joined():
        if t.variant == 0 { return "You could've finished me. You didn't. I'm done with the " + faction + ". Need muscle? I'm yours."; }
        if t.variant == 1 { return "The " + faction + " would've left me to bleed. You didn't. Call, I'll come."; }
        return "Owe you one. More than one. I'm out of the " + faction + ". If it gets loud, I'll be there.";
      case RNTextKind.Warning():
        if t.variant == 0 { return "Heads up. " + who + " of the " + faction + " is asking where you are."; }
        if t.variant == 1 { return "Saw " + who + "'s crew loading up. They're coming for you. Soon."; }
        return "Word is " + who + " wants you dead tonight. Watch your back.";
      case RNTextKind.Lead():
        if t.variant == 0 { return "Got something for you. " + who + " of the " + faction + " has been hanging around. Check your contacts."; }
        if t.variant == 1 { return "Heard where " + who + " lays low. It's yours, check your contacts."; }
        return "A name for you: " + who + ", " + faction + ". Don't say where you heard it.";
      case RNTextKind.Informant():
        if t.variant == 0 { return "You've been good to me. I hear things in this shop. You'll hear them too."; }
        if t.variant == 1 { return "Customers talk. If they talk about you, I'll let you know."; }
        return "You keep coming back, so I'll keep my ears open for you. Deal?";
      case RNTextKind.Truce():
        return "Money's good. We'll leave you be. For now.";
      case RNTextKind.PaidOff():
        if t.variant == 0 { return "Eddies talk. Fine. We're square."; }
        return "Didn't think you'd pay. Guess we're done, V.";
      case RNTextKind.CrewLost():
        return who + " didn't make it. Went down fighting for you.";
      case RNTextKind.Contract():
        if t.variant == 0 { return "There's a price on your head, V. Every one of us on the street wants to collect."; }
        return "You pushed too far. The contract's out. Sleep light.";
      case RNTextKind.ContractOff():
        return "Contract's off. Don't make us put it back.";
      case RNTextKind.SoldOut():
        if t.variant == 0 { return "I'm sorry, V. They came to the shop. I told them where you'd be."; }
        return "They'd have killed me. I gave them your route. Get out of there.";
      case RNTextKind.Job():
        return "You're hurting the " + faction + ". We noticed. One of theirs, on us: " + who + ". It's in your Leads" + (IsDefined(r) && r.bounty > 0 ? ", and we pay " + ToString(r.bounty) + " eddies when you get them." : ".");
      case RNTextKind.Hostage():
        return "We've got " + this.CrewName(t.variant) + ". Our place. Come and get them, or pay. You've got till morning.";
      case RNTextKind.HostageDead():
        return "You took too long. " + this.CrewName(t.variant) + " is gone.";
      case RNTextKind.Bounty():
        return "The " + RNRules.FactionName(t.gang) + " are paying good money for you. Nothing personal.";
      case RNTextKind.SentBack():
        return "We'll take " + who + " off your hands. Cold, V. We'll remember it.";
      case RNTextKind.GaveUp():
        return "Good doing business. " + who + " won't be a problem much longer.";
    }
    return "";
  }
}
