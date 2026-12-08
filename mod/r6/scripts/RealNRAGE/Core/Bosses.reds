module RealNRAGE.Core

// Gang heads (rank 5 only) fight as bosses. When a head comes for V he is spawned from one of the game's own boss
// characters for his gang and body, so he brings that boss's model and moves (Royce's exoskeleton for the
// Maelstrom, Sasquatch for the Animals). His saved record keeps his normal elite chrome: the boss body is only
// borrowed for the fight, so nothing boss-specific is written to the save.
//
// Each candidate is checked in the game before use: the record must exist and belong to his gang (its
// Affiliation), so a guessed record from another faction is skipped and logged instead of used. A head with no
// usable boss record keeps his own record and still gets the boss health bar and boss rules (Hooks/BossHook.reds).
public abstract class RNBosses {
  public static func Candidates(gang: CName, female: Bool) -> array<TweakDBID> {
    let none: array<TweakDBID>;
    switch gang {
      case n"Maelstrom":
        return female
          ? [t"Character.gang_retaliation_enemies_maelstrom_fast_fmelee3_mantis_wa_elite_kab_02_boss"]
          : [t"Character.q003_maelstrom_royce_boss", t"Character.main_boss_royce", t"Character.q003_royce_boss"];
      case n"Animals":
        return female
          ? [t"Character.main_boss_sasquatch", t"Character.q110_animals_boss"]
          : [t"Character.animals_strong_melee_boss_hammer_only", t"Character.animals_strong_melee_boss_fist_only",
             t"Character.gang_retaliation_enemies_animals_elite3_hmelee3_fists_mba_elite_dtn_03_boss"];
      case n"TygerClaws":
        return female
          ? none
          : [t"Character.gang_retaliation_enemies_tyger_claws_martial_hmelee3_StrongArms_mb_jpn_12_boss",
             t"Character.ma_wbr_jpn_20_outpost_miniboss"];
      case n"Valentinos":
        return female
          ? none
          : [t"Character.gang_retaliation_enemies_valentinos_shotgun3_shotgun3_testera_ma_elite_gle_04_boss",
             t"Character.ma_hey_gle_02_outpost_miniboss"];
      case n"SixthStreet":
        return female
          ? none
          : [t"Character.gang_retaliation_enemies_sixthstreet_prepers3_shotgun3_carnage_ma_arr_11_boss",
             t"Character.ma_std_arr_03_outpost_miniboss"];
      case n"Scavengers":
        return female ? none : [t"Character.q001_scavenger_boss"];
      case n"VoodooBoys":
        return female ? none : [t"Character.ma_pac_cvi_12_outpost_miniboss", t"Character.ma_pac_wwd_02_outpost_miniboss"];
      case n"TheMox":
        return [t"Character.q105_lizzies_boss"];
      case n"Wraiths":
        return female ? none : [t"Character.mws_se5_03_enemy_boss", t"Character.ma_bls_se5_07_outpost_miniboss"];
      case n"Barghest":
        return female ? none : [t"Character.q304_kurt_miniboss"];
      case n"Arasaka":
        return female ? none : [t"Character.main_boss_oda", t"Character.Cyberninja_Oda", t"Character.q112_infiltration_arasaka_exo"];
      case n"Militech":
        return female ? none : [t"Character.q114_militech_response_exo"];
      case n"NCPD":
        return female
          ? [t"Character.q305_maxtac_miniboss_frifle_wa", t"Character.maxtac_sniper_wa_elite"]
          : [t"Character.q305_maxtac_miniboss_fshotgun_mb", t"Character.q305_maxtac_miniboss_mantis_ma", t"Character.maxtac_gunner_mb_elite"];
    }
    return none;
  }

  // The boss body for this head, the same one every time he comes (picked by his id). False: he has none and
  // fights in his own record.
  public static func Pick(gang: CName, female: Bool, recId: Int32, out id: TweakDBID) -> Bool {
    // Our own boss copies first (Core/OwnRecords.reds): the same bodies under the gang's own name.
    let own = RNOwnRecords.Bosses(gang, female);
    if ArraySize(own) > 0 {
      id = own[recId % ArraySize(own)];
      return true;
    }
    let valid: array<TweakDBID>;
    for c in RNBosses.Candidates(gang, female) {
      let r = TweakDBInterface.GetCharacterRecord(c);
      if !IsDefined(r) {
        RNLog("boss: record missing in this game version: " + TDBID.ToStringDEBUG(c));
      } else {
        let owner = r.Affiliation().EnumName();
        if Equals(owner, gang) {
          ArrayPush(valid, c);
        } else {
          RNLog("boss: skipping " + TDBID.ToStringDEBUG(c) + ", it belongs to " + NameToString(owner) + " not " + NameToString(gang));
        }
      }
    }
    if ArraySize(valid) == 0 {
      return false;
    }
    id = valid[recId % ArraySize(valid)];
    return true;
  }

  // Whether a boss body can ride in a car (as a passenger). Read from the record's flat rnRide (set by our own boss
  // records' tweak: false for big and exo bodies); any record without it, the borrowed game bosses included, can't.
  public static func CanRide(record: TweakDBID) -> Bool {
    let flat = record;
    TDBID.Append(flat, t".rnRide");
    return TweakDBInterface.GetBool(flat, false);
  }
}
