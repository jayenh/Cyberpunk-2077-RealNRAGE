import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// Notes every NPC that V damages, so a later death or defeat can be put down to V, and how V hurt him (RNCause) for
// unconfirmed kills, comebacks and titles. A named nemesis badly hurt by V may run (NemesisDirector.OnHurtByV).
// Hook: DamageSystem.ProcessPipeline(hitEvent, cache), which every hit goes through.
@wrapMethod(DamageSystem)
private final func ProcessPipeline(hitEvent: ref<gameHitEvent>, cache: ref<CacheData>) -> Void {
  wrappedMethod(hitEvent, cache);

  let instigator = hitEvent.attackData.GetInstigator();
  let target = hitEvent.target;
  if IsDefined(instigator) && IsDefined(target) && instigator.IsPlayer() && !target.IsPlayer() {
    let core = RealNRAGESystem.Get(target.GetGame());
    if IsDefined(core) {
      let certain = Equals(hitEvent.attackData.GetAttackType(), gamedataAttackType.ForceKill);
      core.NoteHitByV(target.GetEntityID(), RNHitCause(hitEvent), certain);
      let npc = target as ScriptedPuppet;
      if IsDefined(npc) && !npc.IsDead() {
        NemesisDirector.Get(target.GetGame()).OnHurtByV(npc);
      }
    }
  }
}

// How a hit hurt: explosions, quickhacks and headshots first, then the damage type, then the weapon.
public func RNHitCause(hitEvent: ref<gameHitEvent>) -> Int32 {
  let data = hitEvent.attackData;
  let kind = data.GetAttackType();
  if Equals(kind, gamedataAttackType.Explosion) || Equals(kind, gamedataAttackType.PressureWave) {
    return RNCause.Explosion();
  }
  if Equals(kind, gamedataAttackType.Hack) {
    return RNCause.Hack();
  }
  let ranged = Equals(kind, gamedataAttackType.Ranged) || Equals(kind, gamedataAttackType.Thrown);
  if ranged && data.HasFlag(hitFlag.Headshot) {
    return RNCause.Headshot();
  }
  let dmg = gamedataDamageType.Physical;
  if IsDefined(hitEvent.attackComputed) {
    dmg = hitEvent.attackComputed.GetDominatingDamageType();
  }
  switch dmg {
    case gamedataDamageType.Thermal: return RNCause.Fire();
    case gamedataDamageType.Electric: return RNCause.Shock();
    case gamedataDamageType.Chemical: return RNCause.Toxin();
  }
  if ranged {
    return RNCause.Gun();
  }
  if Equals(kind, gamedataAttackType.Melee) || Equals(kind, gamedataAttackType.QuickMelee) || Equals(kind, gamedataAttackType.StrongMelee)
    || Equals(kind, gamedataAttackType.WhipAttack) || Equals(kind, gamedataAttackType.ChargedWhipAttack) || Equals(kind, gamedataAttackType.GuardBreak) {
    return RNIsBladeHit(data) ? RNCause.Blade() : RNCause.Blunt();
  }
  // Damage over time, effects: leave the cause as it was.
  return RNCause.Unknown();
}

public func RNIsBladeHit(data: ref<AttackData>) -> Bool {
  let weapon = data.GetWeapon();
  if !IsDefined(weapon) || !IsDefined(weapon.GetWeaponRecord()) {
    return false;
  }
  let t = weapon.GetWeaponRecord().ItemType().Type();
  return Equals(t, gamedataItemType.Wea_Katana) || Equals(t, gamedataItemType.Wea_ShortBlade) || Equals(t, gamedataItemType.Wea_LongBlade)
    || Equals(t, gamedataItemType.Wea_Knife) || Equals(t, gamedataItemType.Wea_Axe) || Equals(t, gamedataItemType.Wea_Machete)
    || Equals(t, gamedataItemType.Wea_Chainsword) || Equals(t, gamedataItemType.Wea_Sword) || Equals(t, gamedataItemType.Cyb_MantisBlades)
    || Equals(t, gamedataItemType.Cyb_NanoWires);
}
