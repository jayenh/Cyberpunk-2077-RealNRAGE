module RealNRAGE.Nemesis

import RealNRAGE.Core.*

// A gang head's boss fight (Build 35, the owner 2026-12-08: bosses unique, powerful, challenging, 90 s minimum).
// What the boss IS comes from his own record (Core/Bosses.reds, Core/OwnRecords.reds). How the fight changes is here:
//   phase 1 (full health) -> phase 2 at Boss.PhaseTwoPercent -> phase 3 at Boss.PhaseThreePercent.
// Each phase opens with a few seconds where he takes no damage (Hooks/HitHook.reds asks BossTakesNoDamage), a notice
// with his title and the signature move he rolled for that phase (Core/Signature.reds): backup from out of sight, a crew shield (no
// damage while his crew stands, capped at Boss.ShieldSeconds), enrage (berserk + power level) or a one-off heal.
// Script, not data: records can't watch health or react to it. Nothing here is saved.
public class RNBossFight extends IScriptable {
  public let npcId: EntityID;
  public let recId: Int32;
  public let gang: CName;
  public let female: Bool;
  public let title: String;
  public let phase: Int32;
  // Real seconds (engine time).
  public let spawnedAt: Float;
  public let firstHitAt: Float;
  public let invulnUntil: Float;
  public let shieldFrom: Float;
  public let shieldUntil: Float;
  public let shieldTotal: Float;
  public let crew: array<EntityID>;
  public let healed: Bool;
  public let enraged: Bool;
  public let over: Bool;
  // Last health seen, percent (for the log and the boss state dev key).
  public let health: Float;
  // His two signature moves (Core/Signature.reds, NemesisRecord.bossMoves) and the one in use.
  public let moves: Int32;
  public let move: Int32;
  // Armour moves: until when, and the percent of each hit he shrugs off.
  public let armourUntil: Float;
  public let armourPercent: Float;
  // Effects the fight put on V or the boss, taken off when their time is up or the fight ends.
  public let fxTarget: array<EntityID>;
  public let fxId: array<TweakDBID>;
  public let fxUntil: array<Float>;

  public func Describe() -> String {
    return NameToString(this.gang) + (this.female ? " F" : " M") + " phase " + ToString(this.phase) + " health "
      + FloatToStringPrec(this.health, 0) + "%" + (this.shieldUntil > 0.0 ? " shield" : "") + (this.enraged ? " enraged" : "")
      + (this.healed ? " healed" : "");
  }
}

public class RNBossTick extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.TickBossFight();
    }
  }
}

// Once a second after a boss dies: V walking up to the body takes the shard (Core/BossRewards.reds).
public class RNShardTick extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.TickShard();
    }
  }
}
