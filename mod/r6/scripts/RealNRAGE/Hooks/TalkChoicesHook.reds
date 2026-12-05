import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// The game fills a character's direct choices for a layer (talk, takedown, loot...): on a vendor's talk layer, ours
// join theirs, so News and Information sit in the vendor's own list, picked with F (Nemesis/Talk.reds, James 12:47).
// One hook per file: if the signature breaks in a game update, delete this file alone (the [R] prompt still works).
@wrapMethod(ScriptedPuppetPS)
private final func PushChoicesToInteractionComponent(interactionComponent: ref<InteractionComponent>, const context: script_ref<GetActionsContext>, choices: script_ref<array<InteractionChoice>>) -> Void {
  let npc = this.GetOwnerEntity();
  let tag = Deref(context).interactionLayerTag;
  // A ganger down but alive: Question and Jack in join the body's own choices (James 12:57: our own R prompt fought
  // the game's Pick Up Body prompt and flickered).
  if IsDefined(npc) && !npc.IsDead() && ScriptedPuppet.IsDefeated(npc) {
    let director = NemesisDirector.Get(npc.GetGame());
    RNLog("intel: downed layer " + NameToString(tag) + " with " + ToString(ArraySize(Deref(choices))) + " choices");
    if RNIntelMode.IsBodyLayer(tag) && IsDefined(director) && director.CanQuestion(npc) && !GetPlayer(npc.GetGame()).IsInCombat() {
      for c in RNIntelMode.Choices() {
        ArrayPush(Deref(choices), c);
      }
    }
  }
  if IsDefined(npc) && TDBID.IsValid(RNTalk.VendorOf(npc)) {
    RNLog("talk: vendor layer " + NameToString(tag) + " with " + ToString(ArraySize(Deref(choices))) + " choices");
    if RNTalkRules.IsTalkLayer(tag) && RNTalk.CanTalk(npc.GetGame(), npc) {
      for c in RNTalk.Choices(npc.GetGame(), RNTalk.VendorOf(npc)) {
        ArrayPush(Deref(choices), c);
      }
      let talkDirector = NemesisDirector.Get(npc.GetGame());
      if IsDefined(talkDirector) && IsDefined(talkDirector.TalkPrompt()) {
        talkDirector.TalkPrompt().NoteNative(npc, true);
      }
    }
  }
  wrappedMethod(interactionComponent, context, choices);
}
