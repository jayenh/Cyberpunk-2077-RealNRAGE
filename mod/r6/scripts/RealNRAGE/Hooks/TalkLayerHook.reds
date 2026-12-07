import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// A vendor's interaction layer came up or went away. Logged, so a play test shows which layers vendors use; when
// their talk layer goes, the [R] prompt may show for them again. One hook per file: delete alone if it breaks.
@wrapMethod(ScriptedPuppet)
protected cb func OnInteractionActivated(evt: ref<InteractionActivationEvent>) -> Bool {
  let r = wrappedMethod(evt);
  if IsDefined(evt.activator as PlayerPuppet) && ScriptedPuppet.IsDefeated(this) && !this.IsDead() {
    RNLog("intel: downed layer " + NameToString(evt.layerData.tag) + (Equals(evt.eventType, gameinteractionsEInteractionEventType.EIET_activate) ? " on" : " off"));
  }
  if IsDefined(evt.activator as PlayerPuppet) && TDBID.IsValid(RNTalk.VendorOf(this)) {
    let on = Equals(evt.eventType, gameinteractionsEInteractionEventType.EIET_activate);
    RNLog("talk: vendor " + RNTalk.VendorName(RNTalk.VendorOf(this)) + " layer " + NameToString(evt.layerData.tag) + (on ? " on" : " off"));
    if on && RNTalkRules.IsTalkLayer(evt.layerData.tag) {
      let dir = NemesisDirector.Get(this.GetGame());
      if IsDefined(dir) && IsDefined(dir.TalkPrompt()) {
        dir.TalkPrompt().Greet(this);
      }
    }
    if !on && RNTalkRules.IsTalkLayer(evt.layerData.tag) {
      let director = NemesisDirector.Get(this.GetGame());
      if IsDefined(director) && IsDefined(director.TalkPrompt()) {
        director.TalkPrompt().NoteNative(this, false);
      }
    }
  }
  return r;
}
