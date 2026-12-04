import RealNRAGE.Spikes.*

// Spike C: an NPC was defeated (downed or knocked out, not dead). If this file fails to compile, delete it and
// note the error in docs/spikes/PHASE0.md.
@wrapMethod(ScriptedPuppet)
protected cb func OnDefeated(evt: ref<DefeatedEvent>) -> Bool {
  DownedSpike.Report(this, "defeated");
  return wrappedMethod(evt);
}
