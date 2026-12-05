import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// V picked one of our choices from a vendor's own list (Hooks/TalkChoicesHook.reds), or a vendor's layer came and
// went (logged, so a play test shows which layers vendors use). One hook per file: delete this file alone if the
// signature breaks.
@wrapMethod(ScriptedPuppet)
protected cb func OnInteraction(choiceEvent: ref<InteractionChoiceEvent>) -> Bool {
  let name = choiceEvent.choice.choiceMetaData.tweakDBName;
  if Equals(name, RNTalkRules.NewsChoice()) || Equals(name, RNTalkRules.InfoChoice()) {
    let director = NemesisDirector.Get(this.GetGame());
    if IsDefined(director) && IsDefined(director.TalkPrompt()) {
      director.TalkPrompt().Choose(this, name, choiceEvent.layerData.tag);
    }
    return true;
  }
  if Equals(name, RNIntelMode.QuestionChoice()) || Equals(name, RNIntelMode.JackInChoice()) {
    let d = NemesisDirector.Get(this.GetGame());
    if IsDefined(d) {
      d.GetIntel(this, Equals(name, RNIntelMode.JackInChoice()) ? RNIntelMode.JackIn() : RNIntelMode.Question());
    }
    // Asked once: refill the layer so ours go (the game keeps a Loot layer's choices up after a pick).
    this.RNRefreshTalkChoices(choiceEvent.layerData.tag);
    return true;
  }
  return wrappedMethod(choiceEvent);
}

// After a talk the game has cleared this vendor's choices: fill the layer again the game's own way (our hook adds
// ours back), so V can keep talking without walking off and back.
@addMethod(ScriptedPuppet)
public func RNRefreshTalkChoices(tag: CName) -> Void {
  let player = GetPlayer(this.GetGame());
  if !IsDefined(player) || !IsDefined(this.m_interactionComponent) {
    return;
  }
  let context: GetActionsContext;
  context.requestType = gamedeviceRequestType.Direct;
  context.processInitiatorObject = player;
  context.interactionLayerTag = tag;
  this.GetPS().DetermineInteractionState(this.m_interactionComponent, context, this.m_objectActionsCallbackCtrl);
}
