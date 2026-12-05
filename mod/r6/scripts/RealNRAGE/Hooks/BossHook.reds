// A faction head is a boss while he hunts V: the game's boss rules apply to him (boss health bar, no takedowns
// or finisher grace, boss threat handling), whatever rarity his character record has. Nemesis/Director.reds tags
// him RealNRAGE.Boss when he spawns. One hook per file: if the signature breaks in a game update, delete this
// file alone (heads then fight as plain elites with extra health).
@wrapMethod(ScriptedPuppet)
public final const func IsBoss() -> Bool {
  if wrappedMethod() {
    return true;
  }
  return GameInstance.GetDynamicEntitySystem().IsTagged(this.GetEntityID(), n"RealNRAGE.Boss");
}
