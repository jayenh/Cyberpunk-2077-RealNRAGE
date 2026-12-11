module RealNRAGE.Core

import Codeware.Localization.*

// What a boss fight leaves behind (owner 2026-12-10):
// - a named weapon per gang (tweaks/RealNRAGE/bossweapons.yaml), dropped where the head falls when V kills them;
// - a shard on the body: eddies and leads on the gang's lieutenants, taken when V walks up to the body;
// - the gang's heat drops once the head is really dead (Core/LivingCity.reds, with the boss news);
// - the heir's first text to V names the dead boss (Core/Dialogue.reds pools BossHeirText<Gang>);
// - a head who survives a boss fight comes back with a counter to what hurt them most (NemesisRecord.bossCounter),
//   shown when the next fight starts and on the GANGS page.
//
// Weighed: a combination. The weapons are records (TweakXL), so the game treats them as its own items: stats, mods,
// iconic tier, the inventory and the stash. Their names come from Codeware localisation in script (RNLocalization),
// which needs no archive rebuild. Everything else is script: when and where, who, and how much.
public abstract class RNBossRewards {
  public static func WeaponRecord(gang: CName) -> TweakDBID {
    return TDBID.Create("RealNRAGE.Weapon." + NameToString(gang));
  }

  public static func WeaponName(gang: CName) -> String {
    switch gang {
      case n"TygerClaws": return "Oyabun's Edge";
      case n"Maelstrom": return "Static Prophet";
      case n"Valentinos": return "La Santa";
      case n"SixthStreet": return "Old Glory";
      case n"Animals": return "Alpha's Knuckles";
      case n"VoodooBoys": return "Loa's Whisper";
      case n"Scavengers": return "The Butcher's Chain";
      case n"TheMox": return "Guardian's Carnage";
      case n"Wraiths": return "Warlord's Tomahawk";
      case n"Barghest": return "Colonel's Grad";
      case n"Arasaka": return "Shadow's Kenshin";
      case n"Militech": return "Commander's Ajax";
      case n"NCPD": return "Lieutenant's Unity";
    }
    return "";
  }

  public static func WeaponDescription(gang: CName) -> String {
    switch gang {
      case n"TygerClaws": return "The Oyabun's own blade. The clan wants it back, and it remembers who took it.";
      case n"Maelstrom": return "Wired straight into a Prophet of Chrome's nerves once. It still hums with the Static.";
      case n"Valentinos": return "Gold-chased and blessed at the shrine. The familia will light candles until it comes home.";
      case n"SixthStreet": return "Carried by a 6th Street commander through every block war since the Unification.";
      case n"Animals": return "Juiced knuckles off an Alpha. Every dent in them is somebody's jaw.";
      case n"VoodooBoys": return "A smart pistol the loa supposedly guide. The Voodoo Boys say it never misses a traitor.";
      case n"Scavengers": return "The Butcher's chainsword. Nobody asks what it was used on. Nobody needs to.";
      case n"TheMox": return "The Guardian's Carnage, in Mox colours. Lizzie's crew will know it on sight.";
      case n"Wraiths": return "A Warlord's tomahawk, notched for every convoy the Wraiths ever took.";
      case n"Barghest": return "The Colonel's own rifle. Dogtown's checkpoints have a standing order to recover it.";
      case n"Arasaka": return "Issued to a Shadow of the corporation. Officially it does not exist.";
      case n"Militech": return "A Commander's personal Ajax. Militech lists it as lost in action.";
      case n"NCPD": return "A precinct Lieutenant's sidearm. Every cop in Night City is looking for it.";
    }
    return "";
  }

  // The weapon left where the head falls. Only from a fight V took part in, and only if the record exists.
  public static func DropWeapon(npc: ref<ScriptedPuppet>, gang: CName) -> Bool {
    if !IsDefined(npc) || RNData.Int("Boss.DropWeapon", 1) == 0 {
      return false;
    }
    let id = RNBossRewards.WeaponRecord(gang);
    if !IsDefined(TweakDBInterface.GetItemRecord(id)) {
      RNLog("boss rewards: no weapon record " + TDBID.ToStringDEBUG(id) + " (bossweapons.yaml not loaded?)");
      return false;
    }
    let p = npc.GetWorldPosition();
    let at = new Vector4(p.X, p.Y, p.Z + 0.6, 1.0);
    GameInstance.GetLootManager(npc.GetGame()).SpawnItemDrop(npc, ItemID.FromTDBID(id), at, npc.GetWorldOrientation());
    RNLog("boss rewards: dropped " + RNBossRewards.WeaponName(gang));
    return true;
  }

  public static func ShardEddies() -> Int32 { return Max(0, RNData.Int("Boss.ShardEddies", 5000)); }
  public static func ShardLeads() -> Int32 { return RNRules.Clamp(RNData.Int("Boss.ShardLeads", 2), 0, 4); }
  // Heat the gang loses when its head really dies: a flat drop on the 1000-unit bar (500 = half the bar).
  public static func HeatDropOnDeath() -> Int32 { return Max(0, RNData.Int("Boss.HeatDropOnDeath", 500)); }
  // Metres from the body that count as V taking the shard, and how long the shard waits (real seconds).
  public static func ShardReach() -> Float { return 3.0; }
  public static func ShardWaitSeconds() -> Float { return 600.0; }

  // ---- counters: a survivor comes back ready for what hurt them most ----

  public static func CounterName(cause: Int32) -> String {
    switch cause {
      case 1: return "Ballistic Weave";
      case 9: return "Ballistic Weave";
      case 2: return "Blade Reflexes";
      case 3: return "Blade Reflexes";
      case 4: return "Fireproof Skin";
      case 5: return "Grounded Chrome";
      case 6: return "Toxin Filters";
      case 7: return "Black ICE";
      case 10: return "Black ICE";
      case 8: return "Blast Plating";
    }
    return "";
  }

  public static func CounterSummary(cause: Int32) -> String {
    switch cause {
      case 1: return "shrugs off gunfire";
      case 9: return "shrugs off gunfire";
      case 2: return "shrugs off melee, can't be staggered";
      case 3: return "shrugs off melee, can't be staggered";
      case 4: return "resists fire";
      case 5: return "resists shock";
      case 6: return "resists toxins";
      case 7: return "resists quickhacks";
      case 10: return "resists quickhacks";
      case 8: return "resists explosions";
    }
    return "";
  }

  public static func CounterStat(cause: Int32) -> gamedataStatType {
    switch cause {
      case 1: return gamedataStatType.PhysicalResistance;
      case 9: return gamedataStatType.PhysicalResistance;
      case 2: return gamedataStatType.MeleeResistance;
      case 3: return gamedataStatType.MeleeResistance;
      case 4: return gamedataStatType.ThermalResistance;
      case 5: return gamedataStatType.ElectricResistance;
      case 6: return gamedataStatType.ChemicalResistance;
      case 7: return gamedataStatType.QuickhackResistance;
      case 10: return gamedataStatType.QuickhackResistance;
      case 8: return gamedataStatType.ExplosionResistance;
    }
    return gamedataStatType.Invalid;
  }

  public static func CounterAmount() -> Float { return RNData.Float("Boss.CounterResistance", 50.0); }

  public static func HeirTextCat(gang: CName) -> Int32 {
    let order = RNBossNews.Order();
    let slot = ArrayFindFirst(order, gang);
    return slot < 0 ? 0 : RNLines.BossHeirTextTygerClaws() + slot;
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    for g in RNBossNews.Order() {
      if StrLen(RNBossRewards.WeaponName(g)) == 0 || StrLen(RNBossRewards.WeaponDescription(g)) == 0 {
        failed += 1;
      }
      let lines = RNDialogue.Lines(RNBossRewards.HeirTextCat(g));
      if ArraySize(lines) != 5 {
        failed += 1;
      }
    }
    failed += RNRules.Expect("boss rewards: heir text pools", RNLines.BossHeirTextNCPD() - RNLines.BossHeirTextTygerClaws() + 1, 13);
    let c = 1;
    while c <= RNCause.Count() {
      if StrLen(RNBossRewards.CounterName(c)) == 0 {
        failed += 1;
      }
      c += 1;
    }
    return failed;
  }
}

// Codeware localisation: the names and descriptions of our own items (RealNRAGE-* keys in the records).
public class RNLocalization extends ModLocalizationProvider {
  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    return new RNTextsEnglish();
  }

  public func GetFallback() -> CName {
    return n"en-us";
  }
}

public class RNTextsEnglish extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    for g in RNBossNews.Order() {
      this.Text("RealNRAGE-Weapon-" + NameToString(g), RNBossRewards.WeaponName(g));
      this.Text("RealNRAGE-Weapon-" + NameToString(g) + "-Desc", RNBossRewards.WeaponDescription(g));
    }
  }
}
