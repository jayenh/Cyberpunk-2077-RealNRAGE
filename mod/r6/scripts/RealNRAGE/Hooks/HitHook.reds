import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// Notes every NPC that V damages, so a later death or defeat can be put down to V, and how V hurt him (RNCause) for
// unconfirmed kills, comebacks and titles. A named nemesis badly hurt by V may run (NemesisDirector.OnHurtByV).
// Hook: DamageSystem.ProcessPipeline(hitEvent, cache), which every hit goes through.
@wrapMethod(DamageSystem)
private final func ProcessPipeline(hitEvent: ref<gameHitEvent>, cache: ref<CacheData>) -> Void {
  // A blow (not a shot) on the captive V is intimidating does no damage: it frightens, it doesn't finish them.
  let hitBy = hitEvent.attackData.GetInstigator();
  if IsDefined(hitBy) && hitBy.IsPlayer() && IsDefined(hitEvent.target) && !hitEvent.target.IsPlayer() {
    let kind = hitEvent.attackData.GetAttackType();
    let melee = Equals(kind, gamedataAttackType.Melee) || Equals(kind, gamedataAttackType.QuickMelee) || Equals(kind, gamedataAttackType.StrongMelee)
      || Equals(kind, gamedataAttackType.Direct) || Equals(kind, gamedataAttackType.GuardBreak);
    if melee && NemesisDirector.Get(hitEvent.target.GetGame()).IsCaptive(EntityID.GetHash(hitEvent.target.GetEntityID())) {
      hitEvent.attackData.AddFlag(hitFlag.DealNoDamage, n"RealNRAGE captive");
    }
  }
  // A boss bracing at a new phase, or hanging back behind his crew shield, takes no damage (Nemesis/BossFight.reds).
  if IsDefined(hitEvent.target) && !hitEvent.target.IsPlayer() {
    let boss = NemesisDirector.Get(hitEvent.target.GetGame());
    if IsDefined(boss) && boss.BossTakesNoDamage(hitEvent.target) {
      hitEvent.attackData.AddFlag(hitFlag.DealNoDamage, n"RealNRAGE boss");
    }
  }
  wrappedMethod(hitEvent, cache);
  // An armoured boss (signature move) shrugs off part of the hit (Nemesis/Director.reds BossArmourAfterHit).
  if IsDefined(hitEvent.target) && !hitEvent.target.IsPlayer() && IsDefined(hitEvent.attackComputed) {
    let armoured = NemesisDirector.Get(hitEvent.target.GetGame());
    if IsDefined(armoured) {
      armoured.BossArmourAfterHit(hitEvent.target, hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health));
    }
  }

  let instigator = hitEvent.attackData.GetInstigator();
  let target = hitEvent.target;
  if IsDefined(instigator) && IsDefined(target) && instigator.IsPlayer() && !target.IsPlayer() {
    // Gang traffic V hit, with anything: its riders turn on V (play test 22:00).
    let director = NemesisDirector.Get(target.GetGame());
    if IsDefined(director) {
      director.OnTrafficHit(target, RNHitCause(hitEvent));
    }
    let core = RealNRAGESystem.Get(target.GetGame());
    if IsDefined(core) {
      let certain = Equals(hitEvent.attackData.GetAttackType(), gamedataAttackType.ForceKill);
      core.NoteHitByV(target.GetEntityID(), RNHitCause(hitEvent), certain);
      let npc = target as ScriptedPuppet;
      // Phase 4: a vendor V hurts remembers it.
      if IsDefined(npc) && TDBID.IsValid(RNTalk.VendorOf(npc)) {
        let st = RNStreetSystem.Get(target.GetGame());
        if IsDefined(st) {
          st.OnVendorHurt(RNTalk.VendorOf(npc), npc.GetRecordID(), npc.GetDisplayName());
        }
      }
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
