import RealNRAGE.Core.*

// Our notices stay on screen for their full time (James 2026-12-10). The game's message widget fades its title
// canvases out on its own timer a few seconds in and ignores SimpleScreenMessage.duration. While one of our notices
// has time left, RealNRAGESystem.KeepTick calls RNHold every 0.25 s to keep the text and every widget above it fully
// shown; RNNoticeFade fades it out when the time is up. Messages that are not ours run exactly as before. If this
// breaks in a game update, delete this file and the RNHold calls (notices then fade on the game's own timer again).
@wrapMethod(OnscreenMessageGameController)
protected cb func OnInitialize() -> Bool {
  let r = wrappedMethod();
  let core = RealNRAGESystem.Get(GetGameInstance());
  if IsDefined(core) {
    core.SetNoticeController(this);
  }
  return r;
}

@wrapMethod(OnscreenMessageGameController)
protected func UpdateWidgets() -> Void {
  wrappedMethod();
  let core = RealNRAGESystem.Get(GetGameInstance());
  if !IsDefined(core) {
    return;
  }
  core.SetNoticeController(this);
  let held = core.HeldNotice();
  if StrLen(held) == 0 {
    return;
  }
  // A message that is not ours replaces ours: let it show the game's way.
  if this.m_screenMessage.isShown && StrLen(this.m_screenMessage.message) > 0 && !Equals(this.m_screenMessage.message, held) {
    return;
  }
  this.RNHold(held);
}

// Shows `text` fully: stops the widget's own animations from the text up to the controller's root.
@addMethod(OnscreenMessageGameController)
public func RNHold(text: String) -> Void {
  let t = inkTextRef.Get(this.m_mainTextWidget) as inkText;
  if !IsDefined(t) {
    return;
  }
  if !Equals(t.GetText(), text) {
    // Only ever restore our own text over an empty or hidden message.
    if this.m_screenMessage.isShown && StrLen(this.m_screenMessage.message) > 0 && !Equals(this.m_screenMessage.message, text) {
      return;
    }
    t.SetText(text);
  }
  let w: wref<inkWidget> = t;
  let n = 0;
  while IsDefined(w) && n < 6 {
    w.StopAllAnimations();
    w.SetVisible(true);
    w.SetOpacity(1.0);
    if w == this.m_root {
      return;
    }
    w = w.GetParentWidget();
    n += 1;
  }
}

// Our notice's time is up: fade the text's panel out the way the game does, then mark the message done so the
// widget hides itself as usual. Leaves another mod's or the game's message alone.
@addMethod(OnscreenMessageGameController)
public func RNFadeOut(text: String) -> Void {
  let t = inkTextRef.Get(this.m_mainTextWidget);
  if !IsDefined(t) || !Equals((t as inkText).GetText(), text) {
    return;
  }
  let panel = t.GetParentWidget();
  if IsDefined(panel) {
    RNNoticeFade.FadeOut(panel);
  }
  if this.m_screenMessage.isShown && Equals(this.m_screenMessage.message, text) {
    let m: SimpleScreenMessage;
    m.isShown = false;
    GameInstance.GetBlackboardSystem(GetGameInstance())
      .Get(GetAllBlackboardDefs().UI_Notifications)
      .SetVariant(GetAllBlackboardDefs().UI_Notifications.OnscreenMessage, ToVariant(m), true);
  }
}
