module RealNRAGE.Core

// Gang heads (rank 5 only) fight as bosses of their own (owner 2026-12-08: bosses must not recycle the game's story
// bosses). Until Build 35 a head was spawned as a copy of Royce, Sasquatch, Oda and so on. Now every faction has its
// own boss identity, for both sexes, made by TweakXL at start-up (Core/OwnRecords.reds, RNOwnRecordsTweak):
//
// - Data layer (records): the boss is built from the gang's own fighters, picked by the identity's fighting style
//   (a Valentinos duellist starts from the gang's dual-pistol elite, a Tyger Claws Oyabun from their katana fighter),
//   raised to the game's Boss rarity, with abilities the game's AI already knows (Sandevistan, Kerenzikov, optical
//   camo, grenades, smoke, berserk...). The record keeps the gang's body, voice, faction and template, so the head's
//   own face can stay with him. A sex with no record of its own in the game (male Mox, female Militech) gets the
//   other sex's fighter on the gang's template for that body.
// - Script (Nemesis/BossFight.reds): health, phases at 66% and 33%, a short invulnerable beat at each phase, and the
//   identity's two phase moves (backup, a crew shield, enrage, a heal). Fights are tuned for 90 s minimum.
//
// Weighed: data for what the boss is (equipment, AI, abilities: the engine reads them from records, and run-time
// weapon swaps were unreliable in spike S7); script for how the fight changes, which records cannot express. Looks
// built from existing game parts come next (ArchiveXL, needs the asset pack on the PC).
//
// Record names: RealNRAGE.Boss.<Gang>.M0 and RealNRAGE.Boss.<Gang>.F0. Nothing boss-specific is written to the save.
public abstract class RNBosses {
  // The identity's title, shown in the phase notices ("La Patrona", "The Oyabun").
  public static func Title(gang: CName, female: Bool) -> String {
    switch gang {
      case n"Valentinos": return female ? "La Patrona" : "El Patrón";
      case n"SixthStreet": return "The Sergeant";
      case n"TygerClaws": return "The Oyabun";
      case n"TheMox": return "The Guardian";
      case n"Scavengers": return "The Butcher";
      case n"NCPD": return "The Lieutenant";
      case n"Militech": return "The Commander";
      case n"Wraiths": return "The Warlord";
      case n"Barghest": return "The Colonel";
      case n"VoodooBoys": return female ? "The Mambo" : "The Houngan";
      case n"Arasaka": return "The Shadow";
      case n"Animals": return "The Alpha";
      case n"Maelstrom": return "The Prophet of Chrome";
    }
    return "The Boss";
  }

  // The fighting style the boss record starts from: the first of the gang's records (highest tier first, this body)
  // whose name holds one of these, in this order. None found: the gang's top record of this body.
  public static func Styles(gang: CName, female: Bool) -> array<String> {
    switch gang {
      case n"Valentinos": return female ? ["_dual_", "sniper", "ranged2"] : ["_dual_", "shotgun3"];
      case n"SixthStreet": return ["shotgun3", "shotgun", "ranged2"];
      case n"TygerClaws": return ["katana", "fmelee"];
      case n"TheMox": return ["mantis", "fmelee"];
      case n"Scavengers": return ["butcher", "machete", "fmelee"];
      case n"NCPD": return ["shotgun3", "shotgun", "ranged2"];
      case n"Militech": return ["grenadier", "franged", "omaha"];
      case n"Wraiths": return female ? ["ranged3", "hammer"] : ["warrior3_shotgun3", "shotgun3"];
      case n"Barghest": return female ? ["franged", "handgun"] : ["elite3_shotgun3", "shotgun"];
      case n"VoodooBoys": return ["netrunner3", "netrunner"];
      case n"Arasaka": return ["ninja_fmelee3_mantis", "ninja", "katana"];
      case n"Animals": return ["hmelee3_fists", "hmelee3", "hmelee"];
      case n"Maelstrom": return female ? ["mantis", "fmelee"] : ["strong_gunner", "defender", "pulsar"];
    }
    let none: array<String>;
    return none;
  }

  // Abilities added to the boss record. Every name was found in the game's 2.5 TweakDB (2026-12-08), and each is
  // checked again before use.
  public static func Abilities(gang: CName) -> array<TweakDBID> {
    switch gang {
      case n"Valentinos": return [t"Ability.HasKerenzikov", t"Ability.HasDodge", t"Ability.IsAggressive"];
      case n"SixthStreet": return [t"Ability.CanUseGrenades", t"Ability.CanUseSmokeGrenades", t"Ability.CanCallReinforcements"];
      case n"TygerClaws": return [t"Ability.HasSandevistan", t"Ability.CanUseOpticalCamo", t"Ability.HasDodge"];
      case n"TheMox": return [t"Ability.CanBlock", t"Ability.CanParry", t"Ability.HasBerserk"];
      case n"Scavengers": return [t"Ability.HasBerserk", t"Ability.IsReckless", t"Ability.CanUseGrenades"];
      case n"NCPD": return [t"Ability.CanUseGrenades", t"Ability.CanCallReinforcements", t"Ability.CanUseSmokeGrenades"];
      case n"Militech": return [t"Ability.CanUseGrenades", t"Ability.CanUseSmokeGrenades", t"Ability.HasDodge"];
      case n"Wraiths": return [t"Ability.IsReckless", t"Ability.HasBerserk", t"Ability.CanUseGrenades"];
      case n"Barghest": return [t"Ability.CanUseSmokeGrenades", t"Ability.CanCallReinforcements", t"Ability.CanUseGrenades"];
      case n"VoodooBoys": return [t"Ability.CanQuickhack", t"Ability.CanUseOpticalCamo"];
      case n"Arasaka": return [t"Ability.CanUseOpticalCamo", t"Ability.HasSandevistan", t"Ability.HasKerenzikov"];
      case n"Animals": return [t"Ability.HasBerserk", t"Ability.HasChargeJump", t"Ability.IsAggressive"];
      case n"Maelstrom": return [t"Ability.HasBerserk", t"Ability.CanUseGrenades", t"Ability.IsReckless"];
    }
    let none: array<TweakDBID>;
    return none;
  }

  // The phase moves at 66% (phase 2) and 33% (phase 3) health: RNBossMove.
  public static func Move(gang: CName, phase: Int32) -> Int32 {
    let two = phase == 2;
    switch gang {
      case n"Valentinos": return two ? RNBossMove.Backup() : RNBossMove.Enrage();
      case n"SixthStreet": return two ? RNBossMove.Shield() : RNBossMove.Enrage();
      case n"TygerClaws": return two ? RNBossMove.Enrage() : RNBossMove.Shield();
      case n"TheMox": return two ? RNBossMove.Heal() : RNBossMove.Enrage();
      case n"Scavengers": return two ? RNBossMove.Backup() : RNBossMove.Heal();
      case n"NCPD": return two ? RNBossMove.Shield() : RNBossMove.Backup();
      case n"Militech": return two ? RNBossMove.Shield() : RNBossMove.Enrage();
      case n"Wraiths": return two ? RNBossMove.Enrage() : RNBossMove.Backup();
      case n"Barghest": return two ? RNBossMove.Backup() : RNBossMove.Shield();
      case n"VoodooBoys": return two ? RNBossMove.Shield() : RNBossMove.Heal();
      case n"Arasaka": return two ? RNBossMove.Backup() : RNBossMove.Enrage();
      case n"Animals": return two ? RNBossMove.Enrage() : RNBossMove.Heal();
      case n"Maelstrom": return two ? RNBossMove.Shield() : RNBossMove.Enrage();
    }
    return RNBossMove.Enrage();
  }

  // A body with no fighter record of its own in the game (male Mox, female Militech): the boss record keeps the
  // other sex's fighter and wears the gang's template for this body (tweaks/RealNRAGE/bosses.yaml), and so its
  // rig and looks.
  public static func Swapped(gang: CName, female: Bool) -> Bool {
    return (Equals(gang, n"TheMox") && !female) || (Equals(gang, n"Militech") && female);
  }

  public static func RecordName(gang: CName, female: Bool) -> String {
    return "RealNRAGE.Boss." + NameToString(gang) + (female ? ".F0" : ".M0");
  }

  // Big bodies (man_big and the heavy rigs) have no seat animations in most cars: their bosses always come on foot.
  public static func IsBigBody(recordName: String) -> Bool {
    return StrContains(recordName, "_mb_") || StrEndsWith(recordName, "_mb") || StrContains(recordName, "_mba")
      || StrContains(recordName, "_wba") || StrContains(recordName, "_mm_") || StrEndsWith(recordName, "_mm");
  }

  // The gang record a boss starts from (also used at run time to know the body, so it must stay deterministic).
  public static func Base(gang: CName, female: Bool) -> TweakDBID {
    let none: TweakDBID;
    let body = RNBosses.Swapped(gang, female) ? !female : female;
    for style in RNBosses.Styles(gang, female) {
      let t = 5;
      while t >= 1 {
        for id in RNChrome.Tier(gang, t, body) {
          if StrContains(TDBID.ToStringDEBUG(id), style) && IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
            return id;
          }
        }
        t -= 1;
      }
    }
    let t2 = 5;
    while t2 >= 1 {
      for id in RNChrome.Tier(gang, t2, body) {
        if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
          return id;
        }
      }
      t2 -= 1;
    }
    return none;
  }

  // The boss record for this head. False: none (TweakXL missing, or Records.Own 0): he fights in his own record and
  // still gets the boss bar, boss rules and the boss fight script.
  public static func Pick(gang: CName, female: Bool, out id: TweakDBID) -> Bool {
    let own = TDBID.Create(RNBosses.RecordName(gang, female));
    if IsDefined(TweakDBInterface.GetCharacterRecord(own)) {
      id = own;
      return true;
    }
    return false;
  }

  // Our boss record -> gang and sex. False for any other record.
  public static func Parse(record: TweakDBID, out gang: CName, out female: Bool) -> Bool {
    let s = TDBID.ToStringDEBUG(record);
    if !StrBeginsWith(s, "RealNRAGE.Boss.") {
      return false;
    }
    let rest = StrAfterFirst(s, "RealNRAGE.Boss.");
    gang = StringToName(StrBeforeFirst(rest, "."));
    female = StrEndsWith(rest, ".F0");
    return true;
  }

  // May this boss arrive in a vehicle (as a passenger, never the driver)? Only our own boss records on a body with
  // seat animations; any other record (the old borrowed boss bodies included) and big bodies always come on foot.
  // RealNRAGE.Boss.Ride: 0 sends every boss on foot.
  public static func CanRide(record: TweakDBID) -> Bool {
    if RNData.Int("Boss.Ride", 1) == 0 {
      return false;
    }
    let gang: CName;
    let female: Bool;
    if !RNBosses.Parse(record, gang, female) {
      return false;
    }
    let base = RNBosses.Base(gang, female);
    return TDBID.IsValid(base) && !RNBosses.IsBigBody(TDBID.ToStringDEBUG(base));
  }

  public static func SelfTest() -> Bool {
    let g: CName;
    let f: Bool;
    return RNBosses.IsBigBody("Character.maelstrom_strong_gunner2_defender_mb_rare")
      && RNBosses.IsBigBody("Character.animals_elite3_hmelee3_fists_mba_elite")
      && !RNBosses.IsBigBody("Character.rey_valentinos_elite3_ranged3_dual_ma_elite")
      && !RNBosses.IsBigBody("Character.the_mox_elite3_fmelee3_mantis_wa_elite")
      && Equals(RNBosses.RecordName(n"TheMox", false), "RealNRAGE.Boss.TheMox.M0")
      && RNBosses.Parse(t"RealNRAGE.Boss.TygerClaws.F0", g, f) && Equals(g, n"TygerClaws") && f
      && !RNBosses.Parse(t"Character.main_boss_royce", g, f)
      && RNBosses.Swapped(n"TheMox", false) && !RNBosses.Swapped(n"TheMox", true);
  }
}

// What a boss does when he reaches a phase (Nemesis/BossFight.reds).
public abstract class RNBossMove {
  // Calls gang backup in from out of sight.
  public static func Backup() -> Int32 { return 1; }
  // Calls backup and takes no damage until they are down (or Boss.ShieldSeconds pass).
  public static func Shield() -> Int32 { return 2; }
  // Berserk: hits harder, presses V.
  public static func Enrage() -> Int32 { return 3; }
  // Patches up once (Boss.HealPercent of his health).
  public static func Heal() -> Int32 { return 4; }

  public static func Name(m: Int32) -> String {
    switch m {
      case 1: return "backup";
      case 2: return "shield";
      case 3: return "enrage";
      case 4: return "heal";
    }
    return "none";
  }
}
