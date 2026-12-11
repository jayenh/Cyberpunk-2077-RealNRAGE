import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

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
    let base = RNRules.Title(rec.gang, rec.rank) + " " + rec.Name();
    inkTextRef.SetText(this.m_bossName, base);
    // In a boss fight the bar also shows the phase and the signature move in use (Nemesis/Director.reds).
    let director = NemesisDirector.Get(boss.GetGame());
    if IsDefined(director) {
      director.NoteBossBar(this, base);
    }
  }
}

@addMethod(BossHealthBarGameController)
public func RNSetBossName(text: String) -> Void {
  inkTextRef.SetText(this.m_bossName, text);
}
