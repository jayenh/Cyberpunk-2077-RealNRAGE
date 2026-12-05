import RealNRAGE.Core.*

// The boss health bar shows the head's own title and name, not the name of the boss whose body he borrowed.
// One hook per file: if the signature breaks in a game update, delete this file alone.
@wrapMethod(BossHealthBarGameController)
private final func RegisterToNewBoss(boss: ref<NPCPuppet>, useSilentUpdate: Bool) -> Void {
  wrappedMethod(boss, useSilentUpdate);
  if !IsDefined(boss) {
    return;
  }
  let core = RealNRAGESystem.Get(boss.GetGame());
  if !IsDefined(core) {
    return;
  }
  let rec = core.RecordForEntity(boss.GetEntityID());
  if IsDefined(rec) && !rec.IsSpike() {
    inkTextRef.SetText(this.m_bossName, RNRules.Title(rec.gang, rec.rank) + " " + rec.Name());
  }
}
