import RealNRAGE.Core.*

// Our notices stay on screen for their full time (owner 2026-12-10, 2026-12-15). The game's message widget plays its
// subtitle animation, which fades it out a few seconds in whatever SimpleScreenMessage.duration says. For our notices
// that animation is stopped as it starts, and while one has time left RealNRAGESystem.KeepTick calls RNHold every
// 0.25 s to keep the text, every widget above it and the animation's widgets fully shown; RNNoticeFade fades the
// whole widget out when the time is up. Messages that are not ours run exactly as before. If this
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
  // The widget's own timeout animation (SetTimeout) is dropped too: RNHold stops every animation in the widget, and a
  // stopped timeout called OnTimeout, which ran UpdateWidgets again and restarted the subtitle animation every frame
  // (runner 2026-12-15: about 50 times a second). RNNoticeFade ends our notice instead.
  if IsDefined(this.m_animProxyTimeout) {
    this.m_animProxyTimeout.UnregisterFromAllCallbacks(inkanimEventType.OnFinish);
    this.m_animProxyTimeout.Stop(true);
    this.m_animProxyTimeout = null;
  }
  // A fresh show: its animation plays its fade-in until the first hold tick (RNHold stops it there, once its widgets
  // are known: the game only resolves them after the first frame).
  if IsDefined(this.m_animProxyShow) {
    return;
  }
  this.RNHold(held);
}

// The widgets the game's show animation moved for our notice (see UpdateWidgets): held fully shown with the text.
@addField(OnscreenMessageGameController)
public let rn_showTargets: array<wref<inkWidget>>;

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
  // The show animation (the game's subtitle animation from the widget library) is what fades the message out a few
  // seconds in, on widgets that need not sit above the text (owner 2026-12-15: notices still vanished quickly). Its
  // widgets are noted, then it is stopped, so nothing of it runs on our notice.
  if IsDefined(this.m_animProxyShow) {
    this.rn_showTargets = this.m_animProxyShow.GetTargets();
    this.m_animProxyShow.UnregisterFromAllCallbacks(inkanimEventType.OnFinish);
    this.m_animProxyShow.Stop(true);
    this.m_animProxyShow = null;
    RNLog("notice hold: show animation stopped, " + ToString(ArraySize(this.rn_showTargets)) + " widgets held");
  }
  // Anything still animating anywhere in the message widget is stopped (a library animation can be restarted by the
  // game on any part of it), then the text, every widget above it and the show animation's widgets are fully shown.
  this.RNStopAll(this.m_root, 0);
  for target in this.rn_showTargets {
    if IsDefined(target) {
      target.SetVisible(true);
      target.SetOpacity(1.0);
    }
  }
  let w: wref<inkWidget> = t;
  let n = 0;
  while IsDefined(w) && n < 12 {
    w.SetVisible(true);
    w.SetOpacity(1.0);
    if w == this.m_root {
      return;
    }
    w = w.GetParentWidget();
    n += 1;
  }
}

@addMethod(OnscreenMessageGameController)
private func RNStopAll(w: wref<inkWidget>, depth: Int32) -> Void {
  if !IsDefined(w) || depth > 8 {
    return;
  }
  w.StopAllAnimations();
  let c = w as inkCompoundWidget;
  if !IsDefined(c) {
    return;
  }
  let i = 0;
  let n = c.GetNumChildren();
  while i < n {
    this.RNStopAll(c.GetWidgetByIndex(i), depth + 1);
    i += 1;
  }
}

// Our notice's time is up: the whole message widget fades out (0.6 s), then the message is marked done so the widget
// hides itself as usual. Leaves another mod's or the game's message alone.
@addMethod(OnscreenMessageGameController)
public func RNFadeOut(text: String) -> Void {
  let t = inkTextRef.Get(this.m_mainTextWidget);
  if !IsDefined(t) || !Equals((t as inkText).GetText(), text) {
    // Not on the widget any more but still the current message (its timeout was dropped): end it now.
    if this.m_screenMessage.isShown && Equals(this.m_screenMessage.message, text) {
      this.rn_fading = text;
      this.RNOnFadedOut(null);
    }
    return;
  }
  ArrayClear(this.rn_showTargets);
  this.rn_fading = text;
  this.m_root.StopAllAnimations();
  let anim = new inkAnimDef();
  let fade = new inkAnimTransparency();
  fade.SetStartTransparency(this.m_root.GetOpacity());
  fade.SetEndTransparency(0.0);
  fade.SetDuration(0.6);
  anim.AddInterpolator(fade);
  let proxy = this.m_root.PlayAnimation(anim);
  proxy.RegisterToCallback(inkanimEventType.OnFinish, this, n"RNOnFadedOut");
}

@addField(OnscreenMessageGameController)
public let rn_fading: String;

@addMethod(OnscreenMessageGameController)
protected cb func RNOnFadedOut(anim: ref<inkAnimProxy>) -> Bool {
  let text = this.rn_fading;
  this.rn_fading = "";
  // A newer notice of ours (or the game's own message) took over while this one faded: leave it be.
  let core = RealNRAGESystem.Get(GetGameInstance());
  if StrLen(text) == 0 || (IsDefined(core) && StrLen(core.HeldNotice()) > 0) {
    return true;
  }
  if this.m_screenMessage.isShown && Equals(this.m_screenMessage.message, text) {
    let m: SimpleScreenMessage;
    m.isShown = false;
    GameInstance.GetBlackboardSystem(GetGameInstance())
      .Get(GetAllBlackboardDefs().UI_Notifications)
      .SetVariant(GetAllBlackboardDefs().UI_Notifications.OnscreenMessage, ToVariant(m), true);
  }
  return true;
}
