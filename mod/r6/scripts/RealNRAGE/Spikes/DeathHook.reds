import RealNRAGE.Spikes.*

// Spike C: an NPC died. If this file fails to compile, delete it and note the error in docs/spikes/PHASE0.md.
@wrapMethod(ScriptedPuppet)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
  DownedSpike.Report(this, "death");
  return wrappedMethod(evt);
}
