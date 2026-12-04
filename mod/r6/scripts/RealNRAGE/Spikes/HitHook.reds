import RealNRAGE.Core.*

// Spike C: notes every NPC that V damages, so a later death or defeat can be put down to V.
// Hook: DamageSystem.ProcessPipeline(hitEvent, cache), which every hit goes through.
@wrapMethod(DamageSystem)
private final func ProcessPipeline(hitEvent: ref<gameHitEvent>, cache: ref<CacheData>) -> Void {
  wrappedMethod(hitEvent, cache);

  let instigator = hitEvent.attackData.GetInstigator();
  let target = hitEvent.target;
  if IsDefined(instigator) && IsDefined(target) && instigator.IsPlayer() && !target.IsPlayer() {
    let core = RealNRAGESystem.Get(target.GetGame());
    if IsDefined(core) {
      core.NoteHitByV(target.GetEntityID());
    }
  }
}
