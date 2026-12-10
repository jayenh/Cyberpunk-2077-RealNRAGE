import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// A downed nemesis-faction ganger shows no loot prompt until V is done with the fear interaction (talked, jacked in or
// refused), so F belongs to the interrogation first (owner 16:24). Their body stays lootable afterwards.
// Off by default since questioning is on C (owner 21:02); rules.yaml Talk.HoldLoot 1 turns it back on.
// One hook per file: if the signature breaks in a game update, delete this file alone (F then competes with loot again).
@wrapMethod(ScriptedPuppetPS)
private final func PushChoicesToInteractionComponent(interactionComponent: ref<InteractionComponent>, const context: script_ref<GetActionsContext>, choices: script_ref<array<InteractionChoice>>) -> Void {
  let npc = this.GetOwnerEntity() as ScriptedPuppet;
  if IsDefined(npc) && RNLootHold.IsLootLayer(Deref(context).interactionLayerTag) {
    let director = NemesisDirector.Get(npc.GetGame());
    if IsDefined(director) && director.WithholdLoot(npc) {
      RNLog("loot: withheld on a downed ganger until the fear interaction is done");
      ArrayClear(Deref(choices));
    }
  }
  wrappedMethod(interactionComponent, context, choices);
}

// Bodies carry their loot prompt on "Loot" or on a quality layer named after the best item ("QualityRange_Max",
// "QualityRange_Medium": seen in the play-test log 16:36).
public abstract class RNLootHold {
  public static func IsLootLayer(tag: CName) -> Bool {
    return Equals(tag, n"Loot") || StrBeginsWith(NameToString(tag), "QualityRange");
  }
}
