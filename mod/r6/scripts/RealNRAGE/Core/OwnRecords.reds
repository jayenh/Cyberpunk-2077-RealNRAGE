module RealNRAGE.Core

// Data layer, step 1 (2026-12-07): the mod's own character records, made by TweakXL at start-up from the game's own
// (spike D1: a cloned record with another record's primaryEquipment spawned and fought with that weapon).
//
// - Tactics copies. A survivor who comes back "closing in" (V shot them) carries a shotgun, one who comes back "keeping
//   their distance" (V cut or beat them) a rifle. Each ranged gang record gets two copies,
//   RealNRAGE.Close.<record> and RealNRAGE.Range.<record>, with the weapons of a record of the same gang that carries
//   one. The copy keeps the original's body, look and affiliation, so the saved record and look are untouched.
//   Weighed against script: handing an NPC a weapon at run time was unreliable (spike S7), and records are what the
//   engine uses to equip NPCs anyway. Stat changes (armour, aim, resistances) stay in script: they are per person,
//   combine freely and never show.
// - Bosses (Build 35, the owner 2026-12-08: no recycled game bosses). Each faction's own boss for both sexes,
//   RealNRAGE.Boss.<Gang>.M0 / .F0, built from the gang's own fighter for the boss identity (Core/Bosses.reds).
//
// Clones are not hostile on their own: the spawn code sets attitude exactly as it does for the game's records.
// Switch the copies off with RealNRAGE.Records.Own: 0 in rules.yaml (the game's records are then used as before).
public abstract class RNOwnRecords {
  // 1: a close-range weapon (shotgun), 2: a long-range one (rifle or sniper), 0: anything else. From the record name.
  public static func WeaponKind(name: String) -> Int32 {
    for w in ["shotgun", "_carnage", "_testera", "_tactician", "_igla", "_zhuo", "_palica", "_crusher", "_satara"] {
      if StrContains(name, w) {
        return 1;
      }
    }
    for w in ["sniper", "_ajax", "_copperhead", "_sidewinder", "_achilles", "_grad", "_nekomata", "_masamune"] {
      if StrContains(name, w) {
        return 2;
      }
    }
    return 0;
  }

  // Melee fighters keep their own kit: their AI is built for it.
  public static func CanCarryGun(name: String) -> Bool {
    return !StrContains(name, "melee") && !StrContains(name, "_fists") && !StrContains(name, "_boss");
  }

  // "Character.x" -> "RealNRAGE.Close.x" (kind 1) or "RealNRAGE.Range.x" (kind 2).
  public static func TacticName(name: String, kind: Int32) -> String {
    if !StrBeginsWith(name, "Character.") || kind < 1 || kind > 2 {
      return "";
    }
    return (kind == 1 ? "RealNRAGE.Close." : "RealNRAGE.Range.") + StrAfterFirst(name, "Character.");
  }

  // The weapon a survivor's tactics call for (RNTactics.Phrase): 1 close in, 2 keep range, 0 none.
  public static func TacticKind(rec: ref<NemesisRecord>) -> Int32 {
    if rec.Adapted(RNCause.Gun()) || rec.Adapted(RNCause.Headshot()) {
      return 1;
    }
    if rec.Adapted(RNCause.Blade()) || rec.Adapted(RNCause.Blunt()) {
      return 2;
    }
    return 0;
  }

  // The record to spawn this survivor from: our copy with the weapon their tactics call for, if TweakXL made one;
  // else their own record.
  public static func ForTactics(rec: ref<NemesisRecord>) -> TweakDBID {
    let copy = RNOwnRecords.TacticName(TDBID.ToStringDEBUG(rec.recordID), RNOwnRecords.TacticKind(rec));
    if NotEquals(copy, "") {
      let id = TDBID.Create(copy);
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        return id;
      }
    }
    return rec.recordID;
  }

  public static func SelfTest() -> Bool {
    return RNOwnRecords.WeaponKind("Character.nid_tyger_claws_biker3_shotgun3_zhuo_ma_elite") == 1
      && RNOwnRecords.WeaponKind("Character.lch_maelstrom_fast_sniper2_grad_ma") == 2
      && RNOwnRecords.WeaponKind("Character.jpn_tyger_claws_gangster2_ranged2_shingen_ma") == 0
      && RNOwnRecords.CanCarryGun("Character.jpn_tyger_claws_gangster2_ranged2_shingen_ma")
      && !RNOwnRecords.CanCarryGun("Character.lch_tyger_claws_biker1_melee1_baseball_ma")
      && Equals(RNOwnRecords.TacticName("Character.a_b", 1), "RealNRAGE.Close.a_b")
      && Equals(RNOwnRecords.TacticName("Character.a_b", 2), "RealNRAGE.Range.a_b")
      && Equals(RNOwnRecords.TacticName("Vehicle.a_b", 2), "")
      && RNBosses.SelfTest();
  }
}

// Only compiled where TweakXL is installed.
@if(ModuleExists("TweakXL"))
public class RNOwnRecordsTweak extends ScriptableTweak {
  protected cb func OnApply() -> Void {
    if TweakDBInterface.GetInt(t"RealNRAGE.Records.Own", 1) == 0 {
      RNLog("own records: off (RealNRAGE.Records.Own: 0)");
      return;
    }
    let tactics = 0;
    let bosses = 0;
    for gang in RNRules.NemesisFactions() {
      tactics += this.MakeTactics(gang);
      bosses += this.MakeBosses(gang, false) + this.MakeBosses(gang, true);
    }
    RNLog("own records: " + ToString(tactics) + " tactics copies, " + ToString(bosses) + " boss copies");
  }

  private func Exists(id: TweakDBID) -> Bool {
    return IsDefined(TweakDBInterface.GetCharacterRecord(id));
  }

  // Every record of the gang, with its tier (1..5).
  private func GangRecords(gang: CName, out ids: array<TweakDBID>, out tiers: array<Int32>) -> Void {
    let t = 1;
    while t <= 5 {
      for female in [false, true] {
        for id in RNChrome.Tier(gang, t, female) {
          if !ArrayContains(ids, id) && this.Exists(id) {
            ArrayPush(ids, id);
            ArrayPush(tiers, t);
          }
        }
      }
      t += 1;
    }
  }

  private func MakeTactics(gang: CName) -> Int32 {
    let ids: array<TweakDBID>;
    let tiers: array<Int32>;
    this.GangRecords(gang, ids, tiers);
    let made = 0;
    let i = 0;
    while i < ArraySize(ids) {
      let name = TDBID.ToStringDEBUG(ids[i]);
      if RNOwnRecords.CanCarryGun(name) {
        let own = RNOwnRecords.WeaponKind(name);
        let kind = 1;
        while kind <= 2 {
          if own != kind {
            let donor = this.Donor(ids, tiers, kind, tiers[i]);
            let copy = RNOwnRecords.TacticName(name, kind);
            if TDBID.IsValid(donor) && NotEquals(copy, "") && !this.Exists(TDBID.Create(copy))
              && TweakDBManager.CloneRecord(StringToName(copy), ids[i]) {
              TweakDBManager.SetFlat(TDBID.Create(copy + ".primaryEquipment"), TweakDBInterface.GetFlat(TDBID.Create(TDBID.ToStringDEBUG(donor) + ".primaryEquipment")));
              TweakDBManager.UpdateRecord(TDBID.Create(copy));
              made += 1;
            }
          }
          kind += 1;
        }
      }
      i += 1;
    }
    return made;
  }

  // The gang's record carrying that kind of weapon, nearest in tier to the one being copied.
  private func Donor(ids: array<TweakDBID>, tiers: array<Int32>, kind: Int32, tier: Int32) -> TweakDBID {
    let best: TweakDBID;
    let bestGap = 99;
    let i = 0;
    while i < ArraySize(ids) {
      let name = TDBID.ToStringDEBUG(ids[i]);
      if RNOwnRecords.WeaponKind(name) == kind && RNOwnRecords.CanCarryGun(name) {
        let gap = Abs(tiers[i] - tier);
        if gap < bestGap {
          best = ids[i];
          bestGap = gap;
        }
      }
      i += 1;
    }
    return best;
  }

  // The gang's top record of a body (tier 5 down to 3), for its display name and as a boss body of last resort.
  private func Top(gang: CName, female: Bool) -> TweakDBID {
    let none: TweakDBID;
    let t = 5;
    while t >= 3 {
      for id in RNChrome.Tier(gang, t, female) {
        if this.Exists(id) {
          return id;
        }
      }
      t -= 1;
    }
    return none;
  }

  // The gang's own boss (Core/Bosses.reds): a copy of the fighter its identity starts from, at the Boss rarity, with
  // the identity's abilities and the display name of the gang's top record. Bodies with no fighter of their own
  // (bosses.yaml) are only given those flats here.
  private func MakeBosses(gang: CName, female: Bool) -> Int32 {
    let name = RNBosses.RecordName(gang, female);
    let base = RNBosses.Base(gang, female);
    if !TDBID.IsValid(base) {
      RNLog("own records: no fighter to build the " + NameToString(gang) + (female ? " female" : " male") + " boss from");
      return 0;
    }
    if RNBosses.FromYaml(gang, female) {
      // Made by tweaks/RealNRAGE/bosses.yaml (a template path is set there, where its type is certain).
      if !this.Exists(TDBID.Create(name)) {
        RNLog("own records: " + name + " missing (tweaks/RealNRAGE/bosses.yaml not loaded?)");
        return 0;
      }
    } else if this.Exists(TDBID.Create(name)) || !TweakDBManager.CloneRecord(StringToName(name), base) {
      return 0;
    }
    TweakDBManager.SetFlat(TDBID.Create(name + ".rarity"), ToVariant(t"NPCRarity.Boss"));
    if RNData.Int("Boss.OwnLooks", 1) == 1 {
      // The boss's own outfit (tools/assets/bosslooks.py): an appearance ArchiveXL adds to the gang's templates.
      TweakDBManager.SetFlat(TDBID.Create(name + ".appearanceName"), ToVariant(StringToName(RNBosses.LookName(gang, female))));
    }
    let abilities = TweakDBInterface.GetForeignKeyArray(TDBID.Create(name + ".abilities"));
    for a in RNBosses.Abilities(gang) {
      if TDBID.IsValid(a) && IsDefined(TweakDBInterface.GetRecord(a)) && !ArrayContains(abilities, a) {
        ArrayPush(abilities, a);
      }
    }
    TweakDBManager.SetFlat(TDBID.Create(name + ".abilities"), ToVariant(abilities));
    let top = this.Top(gang, female);
    if !TDBID.IsValid(top) {
      top = base;
    }
    TweakDBManager.SetFlat(TDBID.Create(name + ".displayName"), TweakDBInterface.GetFlat(TDBID.Create(TDBID.ToStringDEBUG(top) + ".displayName")));
    if RNBosses.Swapped(gang, female) {
      // The fighter this boss is copied from is the other sex, and so is its voice: take the voice of a fighter of
      // the boss's own sex (RNBosses.VoiceDonor), so barks and combat lines match the body.
      let donor = RNBosses.Base(RNBosses.VoiceDonor(gang), female);
      if TDBID.IsValid(donor) && !RNBosses.Swapped(RNBosses.VoiceDonor(gang), female) {
        let voice = TweakDBInterface.GetFlat(TDBID.Create(TDBID.ToStringDEBUG(donor) + ".voiceTag"));
        TweakDBManager.SetFlat(TDBID.Create(name + ".voiceTag"), voice);
        RNLog("own records: " + name + " speaks with the voice of " + TDBID.ToStringDEBUG(donor));
      } else {
        RNLog("own records: no " + (female ? "female" : "male") + " voice found for " + name + ", it keeps the other sex's voice");
      }
    }
    TweakDBManager.UpdateRecord(TDBID.Create(name));
    RNLog("own records: " + name + " from " + TDBID.ToStringDEBUG(base) + (RNBosses.Swapped(gang, female) ? " (template swapped)" : ""));
    return 1;
  }
}
