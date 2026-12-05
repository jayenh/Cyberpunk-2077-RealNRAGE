import RealNRAGE.Spikes.*
import RealNRAGE.Nemesis.*

// An NPC died. One hook per file: if the signature breaks in a game update, delete this file alone.
@wrapMethod(ScriptedPuppet)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
  DownedSpike.Report(this, "death");
  let director = NemesisDirector.Get(this.GetGame());
  if IsDefined(director) {
    director.OnNpcDown(this, true);
    director.OnWitnessedDeath(this, evt.instigator);
  }
  return wrappedMethod(evt);
}
