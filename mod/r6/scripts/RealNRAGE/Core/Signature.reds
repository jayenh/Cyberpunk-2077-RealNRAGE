module RealNRAGE.Core

// Boss signature moves (owner 2026-12-10). Every gang has 4. A member who becomes head rolls 2 of them, and which one
// comes at phase 2 (66% health) and which at phase 3 (33%), and keeps them for life (NemesisRecord.bossMoves, saved).
// A head from an older save rolls at the first boss fight. Nemesis/Director.reds (EnterBossPhase) runs a move.
//
// Weighed: a combination. What a move does to V or the boss is the game's own status effects (records: quickhacks
// enemy netrunners use on V, bleeding, burning, Sandevistan, camo, pain inhibitors; every name checked in the game's
// TweakDB), so they look and feel like the game's. Script decides who has which move and when it fires, and does
// what records can't: backup from out of sight, the crew shield, heals, teleports, armour, timed clean-up.
//
// A move is a set of parts (RNMovePart) plus effects put on V for Boss.PlayerEffectSeconds.
public abstract class RNMovePart {
  public static func Backup() -> Int32 { return 1; }    // crew comes in from out of sight
  public static func Shield() -> Int32 { return 2; }    // no damage while that crew stands
  public static func Berserk() -> Int32 { return 4; }   // berserk + power level
  public static func Heal() -> Int32 { return 8; }      // Boss.HealPercent of his health, once
  public static func Sande() -> Int32 { return 16; }    // Sandevistan for Boss.SandeSeconds
  public static func Camo() -> Int32 { return 32; }     // optical camo for Boss.CamoSeconds
  public static func Behind() -> Int32 { return 64; }   // reappears behind V
  public static func Close() -> Int32 { return 128; }   // dashes up to V
  public static func Armour() -> Int32 { return 256; }  // takes less damage for Boss.ArmourSeconds
  public static func Steady() -> Int32 { return 512; }  // pain inhibitors: no stagger, for Boss.SteadySeconds

  public static func Has(parts: Int32, p: Int32) -> Bool {
    return (parts / p) % 2 == 1;
  }
}

public abstract class RNSignature {
  public static func Count() -> Int32 { return 4; }

  // The move's name, as the phase notice and the boss bar show it.
  public static func Name(gang: CName, i: Int32) -> String {
    let n = RNSignature.Names(gang);
    return i >= 0 && i < ArraySize(n) ? n[i] : "";
  }

  public static func Names(gang: CName) -> array<String> {
    switch gang {
      case n"TygerClaws": return ["Clan Guard", "Blade Frenzy", "Ghost Step", "Poisoned Steel"];
      case n"Maelstrom": return ["Static Choir", "Overclock", "EMP Scream", "Chrome Plating"];
      case n"Valentinos": return ["Familia", "Santo's Fury", "Kerenzikov Dance", "Saint's Blessing"];
      case n"SixthStreet": return ["Hold the Line", "Last Stand", "Fire Mission", "Flak Jacket"];
      case n"Animals": return ["Primal Rage", "Second Wind", "Ground Slam", "Juiced"];
      case n"VoodooBoys": return ["Loa's Veil", "Spirit Mend", "Synapse Burn", "Blackout"];
      case n"Scavengers": return ["Pack Call", "Organ Harvest", "Chainsaw Frenzy", "Combat Stims"];
      case n"TheMox": return ["Second Wind", "Mox Fury", "Bouncer Call", "Mantis Lunge"];
      case n"Wraiths": return ["War Party", "Road Rage", "Dust Out", "Molotov Rain"];
      case n"Barghest": return ["Fire Team", "Dug In", "Target Painted", "Ballistic Plating"];
      case n"Arasaka": return ["Shadow Unit", "Kiroshi Overdrive", "Ghost Protocol", "Daemon Upload"];
      case n"Militech": return ["Defensive Perimeter", "Combat Overdrive", "Suppressing Fire", "Smartlink Hack"];
      case n"NCPD": return ["Precinct Shield", "Backup Requested", "Taser Round", "Riot Gear"];
    }
    let none: array<String>;
    return none;
  }

  // What the boss does (RNMovePart bits).
  public static func Parts(gang: CName, i: Int32) -> Int32 {
    let b = RNMovePart.Backup();
    let s = RNMovePart.Shield();
    let z = RNMovePart.Berserk();
    let h = RNMovePart.Heal();
    let sv = RNMovePart.Sande();
    let c = RNMovePart.Camo();
    let a = RNMovePart.Armour();
    let st = RNMovePart.Steady();
    let p: array<Int32>;
    switch gang {
      case n"TygerClaws": p = [s, z + sv, c + RNMovePart.Behind(), 0]; break;
      case n"Maelstrom": p = [s, z, 0, a]; break;
      case n"Valentinos": p = [b, z, sv, h + st]; break;
      case n"SixthStreet": p = [s, z, b, a]; break;
      case n"Animals": p = [z, h, 0, a + sv]; break;
      case n"VoodooBoys": p = [s, h, 0, 0]; break;
      case n"Scavengers": p = [b, h, z, a + st]; break;
      case n"TheMox": p = [h, z, b, sv + RNMovePart.Close()]; break;
      case n"Wraiths": p = [b, z, c, 0]; break;
      case n"Barghest": p = [b, s, b, a]; break;
      case n"Arasaka": p = [b, z, c + RNMovePart.Behind(), 0]; break;
      case n"Militech": p = [s, z, 0, 0]; break;
      case n"NCPD": p = [s, b, 0, a]; break;
    }
    return i >= 0 && i < ArraySize(p) ? p[i] : 0;
  }

  // What it does to V: the game's own effects (enemy netrunner quickhacks, bleeding, burning...).
  public static func OnV(gang: CName, i: Int32) -> array<TweakDBID> {
    let none: array<TweakDBID>;
    switch gang {
      case n"TygerClaws": if i == 3 { return [t"BaseStatusEffect.PlayerBleeding", t"BaseStatusEffect.PlayerPoisoned"]; } break;
      case n"Maelstrom": if i == 2 { return [t"AIQuickHackStatusEffect.HackCyberware", t"AIQuickHackStatusEffect.HackBlind"]; } break;
      case n"SixthStreet": if i == 2 { return [t"AIQuickHackStatusEffect.HackReveal"]; } break;
      case n"Animals": if i == 2 { return [t"AIQuickHackStatusEffect.HackLocomotion", t"BaseStatusEffect.PlayerExhausted"]; } break;
      case n"VoodooBoys":
        if i == 2 { return [t"AIQuickHackStatusEffect.HackOverheat"]; }
        if i == 3 { return [t"AIQuickHackStatusEffect.HackBlind", t"AIQuickHackStatusEffect.HackWeaponMalfunction"]; }
        break;
      case n"Scavengers": if i == 2 { return [t"BaseStatusEffect.PlayerBleeding"]; } break;
      case n"Wraiths":
        if i == 2 { return [t"AIQuickHackStatusEffect.HackBlind"]; }
        if i == 3 { return [t"BaseStatusEffect.PlayerBurning"]; }
        break;
      case n"Barghest": if i == 2 { return [t"AIQuickHackStatusEffect.HackReveal"]; } break;
      case n"Arasaka": if i == 3 { return [t"AIQuickHackStatusEffect.HackCyberware", t"AIQuickHackStatusEffect.HackLocomotion"]; } break;
      case n"Militech":
        if i == 2 { return [t"AIQuickHackStatusEffect.HackLocomotion", t"BaseStatusEffect.PlayerExhausted"]; }
        if i == 3 { return [t"AIQuickHackStatusEffect.HackWeaponMalfunction"]; }
        break;
      case n"NCPD": if i == 2 { return [t"BaseStatusEffect.PlayerElectrocuted", t"AIQuickHackStatusEffect.HackLocomotion"]; } break;
    }
    return none;
  }

  // Armour moves: percent of each hit's damage he shrugs off.
  public static func ArmourPercent(gang: CName) -> Float {
    return Equals(gang, n"Maelstrom") ? RNData.Float("Boss.ArmourPercentChrome", 70.0) : RNData.Float("Boss.ArmourPercent", 60.0);
  }

  // The one-line tell in the phase notice: what V should do about it.
  public static func Tell(gang: CName, i: Int32) -> String {
    let parts = RNSignature.Parts(gang, i);
    let onV = RNSignature.OnV(gang, i);
    if RNMovePart.Has(parts, RNMovePart.Shield()) {
      return "Take the crew down first.";
    }
    if RNMovePart.Has(parts, RNMovePart.Behind()) {
      return "Watch your back.";
    }
    if RNMovePart.Has(parts, RNMovePart.Close()) {
      return "Here they come.";
    }
    if RNMovePart.Has(parts, RNMovePart.Armour()) {
      return "Your hits barely land. Wait it out.";
    }
    if RNMovePart.Has(parts, RNMovePart.Heal()) {
      return "Back on their feet.";
    }
    if RNMovePart.Has(parts, RNMovePart.Backup()) {
      return "Backup inbound.";
    }
    if ArraySize(onV) > 0 {
      return "You're hit by it.";
    }
    if RNMovePart.Has(parts, RNMovePart.Camo()) {
      return "Gone from sight.";
    }
    return "Watch yourself.";
  }

  // A new head's roll: two different moves, the first for phase 2, the second for phase 3. Saved as
  // (first + 1) * 10 + (second + 1), so 0 means not rolled yet.
  public static func Roll() -> Int32 {
    let a = RandRange(0, RNSignature.Count());
    let b = RandRange(0, RNSignature.Count() - 1);
    if b >= a {
      b += 1;
    }
    return (a + 1) * 10 + (b + 1);
  }

  // The move this head uses at phase 2 or 3 (0 to 3), or -1.
  public static func ForPhase(code: Int32, phase: Int32) -> Int32 {
    if code < 11 {
      return -1;
    }
    return (phase == 2 ? code / 10 : code % 10) - 1;
  }

  // Rolls the head's two moves if they have none yet. True if it rolled.
  public static func Ensure(rec: ref<NemesisRecord>) -> Bool {
    if !IsDefined(rec) || rec.bossMoves >= 11 {
      return false;
    }
    rec.bossMoves = RNSignature.Roll();
    RNLog("signature moves: " + rec.Name() + " (" + NameToString(rec.gang) + ") rolls " + RNSignature.Describe(rec.gang, rec.bossMoves));
    return true;
  }

  // A lead on a head tells V both their moves (GANGS page). Rolls them first if need be.
  public static func LearnFromLead(rec: ref<NemesisRecord>) -> Void {
    if !IsDefined(rec) || !RNRules.IsBossRank(rec.rank) {
      return;
    }
    RNSignature.Ensure(rec);
    rec.bossMovesKnown = 3;
  }

  // V saw this phase's move in a fight.
  public static func LearnPhase(rec: ref<NemesisRecord>, phase: Int32) -> Void {
    if IsDefined(rec) && rec.bossMoves >= 11 && (phase == 2 || phase == 3) {
      let bit = phase == 2 ? 1 : 2;
      if (rec.bossMovesKnown / bit) % 2 == 0 {
        rec.bossMovesKnown += bit;
      }
    }
  }

  // One short line on what a move does, built from what it really does (so it never drifts from the code).
  public static func Summary(gang: CName, i: Int32) -> String {
    let parts = RNSignature.Parts(gang, i);
    let bits: array<String>;
    if RNMovePart.Has(parts, RNMovePart.Shield()) { ArrayPush(bits, "hides behind a crew, no damage until they fall"); }
    else if RNMovePart.Has(parts, RNMovePart.Backup()) { ArrayPush(bits, "calls in a crew"); }
    if RNMovePart.Has(parts, RNMovePart.Berserk()) { ArrayPush(bits, "goes berserk"); }
    if RNMovePart.Has(parts, RNMovePart.Heal()) { ArrayPush(bits, "heals a quarter of their health"); }
    if RNMovePart.Has(parts, RNMovePart.Sande()) { ArrayPush(bits, "Sandevistan speed"); }
    if RNMovePart.Has(parts, RNMovePart.Camo()) { ArrayPush(bits, "optical camo"); }
    if RNMovePart.Has(parts, RNMovePart.Behind()) { ArrayPush(bits, "reappears behind V"); }
    if RNMovePart.Has(parts, RNMovePart.Close()) { ArrayPush(bits, "lunges at V"); }
    if RNMovePart.Has(parts, RNMovePart.Armour()) { ArrayPush(bits, "shrugs off most damage"); }
    if RNMovePart.Has(parts, RNMovePart.Steady()) { ArrayPush(bits, "can't be staggered"); }
    for id in RNSignature.OnV(gang, i) {
      ArrayPush(bits, RNSignature.EffectWords(id));
    }
    let out = "";
    for b in bits {
      out += (StrLen(out) > 0 ? ", " : "") + b;
    }
    return StrLen(out) > 0 ? StrUpper(StrLeft(out, 1)) + StrMid(out, 1) + "." : "";
  }

  public static func EffectWords(id: TweakDBID) -> String {
    if id == t"AIQuickHackStatusEffect.HackCyberware" { return "glitches V's cyberware"; }
    if id == t"AIQuickHackStatusEffect.HackBlind" { return "blinds V"; }
    if id == t"AIQuickHackStatusEffect.HackReveal" { return "reveals V's position"; }
    if id == t"AIQuickHackStatusEffect.HackLocomotion" { return "slows V"; }
    if id == t"AIQuickHackStatusEffect.HackOverheat" { return "overheats V"; }
    if id == t"AIQuickHackStatusEffect.HackWeaponMalfunction" { return "jams V's weapon"; }
    if id == t"BaseStatusEffect.PlayerExhausted" { return "drains V's stamina"; }
    if id == t"BaseStatusEffect.PlayerBleeding" { return "makes V bleed"; }
    if id == t"BaseStatusEffect.PlayerPoisoned" { return "poisons V"; }
    if id == t"BaseStatusEffect.PlayerBurning" { return "sets V on fire"; }
    if id == t"BaseStatusEffect.PlayerElectrocuted" { return "shocks V"; }
    return "hits V";
  }

  // The boss's voice at a phase: a line from the game's own combat voice sets, matched to the move.
  public static func Bark(gang: CName, i: Int32) -> CName {
    let parts = RNSignature.Parts(gang, i);
    if RNMovePart.Has(parts, RNMovePart.Backup()) || RNMovePart.Has(parts, RNMovePart.Shield()) {
      return n"vo_enemy_group_call_for_help";
    }
    if RNMovePart.Has(parts, RNMovePart.Heal()) || RNMovePart.Has(parts, RNMovePart.Armour()) || RNMovePart.Has(parts, RNMovePart.Steady()) {
      return n"battlecry_morale";
    }
    if RNMovePart.Has(parts, RNMovePart.Berserk()) {
      return n"battlecry_curse";
    }
    return n"battlecry_single_enemy";
  }

  public static func Describe(gang: CName, code: Int32) -> String {
    return RNSignature.Name(gang, RNSignature.ForPhase(code, 2)) + " / " + RNSignature.Name(gang, RNSignature.ForPhase(code, 3));
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    for g in RNRules.NemesisFactions() {
      let names = RNSignature.Names(g);
      if ArraySize(names) != 4 {
        RNLog("signature self-test: " + NameToString(g) + " needs 4 moves");
        failed += 1;
      }
      let i = 0;
      while i < 4 {
        // Every move does something.
        let onV = RNSignature.OnV(g, i);
        if RNSignature.Parts(g, i) == 0 && ArraySize(onV) == 0 {
          RNLog("signature self-test: " + NameToString(g) + " move " + ToString(i) + " does nothing");
          failed += 1;
        }
        i += 1;
      }
    }
    let k = 0;
    while k < 50 {
      let c = RNSignature.Roll();
      let a = RNSignature.ForPhase(c, 2);
      let b = RNSignature.ForPhase(c, 3);
      if a < 0 || a > 3 || b < 0 || b > 3 || a == b {
        failed += 1;
      }
      k += 1;
    }
    failed += RNRules.Expect("signature: not rolled", RNSignature.ForPhase(0, 2), -1);
    failed += RNRules.Expect("signature: phase 3 of 24", RNSignature.ForPhase(24, 3), 3);
    return failed;
  }
}
