import RealNRAGE.Spikes.*
import RealNRAGE.Nemesis.*

// An NPC was defeated (knocked out or downed, not dead). One hook per file: if the signature breaks in a game
// update, delete this file alone.
@wrapMethod(ScriptedPuppet)
protected cb func OnDefeated(evt: ref<DefeatedEvent>) -> Bool {
  DownedSpike.Report(this, "defeated");
  let director = NemesisDirector.Get(this.GetGame());
  if IsDefined(director) {
    director.OnNpcDown(this, false);
  }
  return wrappedMethod(evt);
}
