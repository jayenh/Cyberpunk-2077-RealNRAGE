import RealNRAGE.Nemesis.*

// V grabbed an NPC (the game puts him in the Grappled state here). Held for a few seconds, a ganger talks
// (NemesisDirector.Interrogate). One hook per file: if the signature breaks in a game update, delete this file alone.
@wrapMethod(NPCPuppet)
public final func MountingStartDisableComponents() -> Void {
  wrappedMethod();
  let director = NemesisDirector.Get(this.GetGame());
  if IsDefined(director) {
    director.OnGrabbed(this);
  }
}
