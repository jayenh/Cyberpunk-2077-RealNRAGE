module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// Ways to get intel out of a ganger (James, 12:23).
public abstract class RNIntelMode {
  // Grabbed and held a few seconds (Hooks/GrabHook.reds).
  public static func Grab() -> Int32 { return 0; }
  // Down but alive, and V asks: dazed and defiant, a little less likely to talk than when grabbed.
  public static func Question() -> Int32 { return 1; }
  // V plugs into them and takes it: always works, but their synapses may burn out.
  public static func JackIn() -> Int32 { return 2; }

  public static func TalkPercent(mode: Int32, rank: Int32, standingFear: Int32) -> Int32 {
    let p = RNStreetRules.TalkPercent(rank, standingFear);
    return mode == RNIntelMode.Question() ? Max(5, p - 10) : p;
  }

  // Chance a forced jack-in kills them: tougher ICE the higher they stand.
  public static func BurnoutPercent(rank: Int32) -> Int32 {
    return RNRules.Clamp(25 + 5 * rank, 25, 50);
  }

  // Chance a jack-in that does not burn them out still yields intel: the higher they stand, the less (James 16:41).
  public static func JackInIntelPercent(rank: Int32) -> Int32 {
    return RNRules.Clamp(55 - 8 * rank, 15, 55);
  }

  // Holding the key at least this long (seconds) jacks in; a tap questions.
  public static func HoldSeconds() -> Float { return 0.8; }
  // V must be this close to the body (metres).
  public static func Reach() -> Float { return 2.5; }
  public static func HubId() -> Int32 { return 770011; }

}

// The prompts shown when V looks at a ganger who is down but alive: [F] Interrogate, [Hold F] Jack in, in the
// game's own control hints on the right (James 12:59; a first try in the choice widget on R fought the game's
// [R] Pick Up Body prompt and flickered). Checked four times a second; out of combat, on foot, no menu open.
public class RNDownedPrompt extends IScriptable {
  private let m_director: wref<NemesisDirector>;
  private let m_game: GameInstance;
  private let m_target: wref<ScriptedPuppet>;
  private let m_showing: Bool;
  private let m_listening: Bool;
  private let m_pressedAt: Float;
  private let m_pressed: Bool;
  private let m_running: Bool;
  // Whether [F] Interrogate is offered: not after a refusal, when only [Hold F] Jack in is left (James 14:36).
  private let m_canAsk: Bool;
  // Whether [1] Recruit is offered (James 20:19): one offer per ganger, crew not full.
  private let m_canRecruit: Bool;
  // The fear panel (James 14:01, 15:43): fear of the ganger V is looking at, the word for how likely they are to talk,
  // and what scares them (aiming at them, chrome out, a hit). The game's own hints are the fallback if the panel
  // can't be drawn.
  private let m_state: ref<RNFearState>;
  private let m_info: ref<RNFearInfo>;
  private let m_book: ref<RNFearBook>;
  private let m_lastTickAt: Float;
  private let m_panelOn: Bool;
  private let m_hintsOn: Bool;
  // Shots V fires while looking at them (the player's weapon state goes to Shoot): a shot beside someone scares them.
  private let m_shots: Int32;
  private let m_shotListening: Bool;

  public func Start(director: ref<NemesisDirector>, game: GameInstance) -> Void {
    if this.m_running {
      return;
    }
    this.m_director = director;
    this.m_game = game;
    this.m_running = true;
    this.Schedule();
  }

  private func Schedule() -> Void {
    let cb = new RNDownedPoll();
    cb.prompt = this;
    GameInstance.GetDelaySystem(this.m_game).DelayCallback(cb, 0.25, false);
  }

  private func Now() -> Float {
    return EngineTime.ToFloat(GameInstance.GetEngineTime(this.m_game));
  }

  // The right-hand weapon's state: 8 is shooting. Counted whenever it happens; spent on whoever V is looking at.
  protected cb func OnShotState(value: Int32) -> Bool {
    if value == EnumInt(gamePSMRangedWeaponStates.Shoot) {
      this.m_shots += 1;
    }
    return false;
  }

  private func ListenForShots() -> Void {
    if this.m_shotListening {
      return;
    }
    let player = GetPlayer(this.m_game);
    if !IsDefined(player) {
      return;
    }
    let bb = GameInstance.GetBlackboardSystem(this.m_game).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    if IsDefined(bb) {
      bb.RegisterListenerInt(GetAllBlackboardDefs().PlayerStateMachine.RightWeapon, this, n"OnShotState");
      this.m_shotListening = true;
    }
  }

  public func Poll() -> Void {
    this.ListenForShots();
    let target = this.FindTarget();
    if IsDefined(target) {
      this.Show(target);
      this.TickFear(target);
    } else {
      this.m_shots = 0;
      this.Hide();
    }
    this.Schedule();
  }

  // Fear of this ganger now, from what V is doing: standing over them with a weapon aimed, chrome out, a hit.
  private func TickFear(npc: ref<ScriptedPuppet>) -> Void {
    let now = this.Now();
    let dt = this.m_lastTickAt > 0.0 ? MinF(now - this.m_lastTickAt, 1.0) : 0.25;
    this.m_lastTickAt = now;
    let player = GetPlayer(this.m_game);
    if !IsDefined(player) || !IsDefined(this.m_info) {
      return;
    }
    // What V does adds a random amount, scaled by how this person takes it, until that kind of threat has done all it
    // can to them (James 16:04). Fear otherwise cools back toward where it started.
    let st = this.m_state;
    let p = this.m_info.profile;
    let f = st.fear - RNFearRules.DecayPerSecond() * dt;
    if this.PlayerAiming(player) {
      let g = MinF(RNFearRules.AimPerSecond() * dt * p.aimK * RandRangeF(0.3, 1.7), p.capAim - st.aimGained);
      if g > 0.0 {
        st.aimGained += g;
        f += g;
      }
    }
    if this.ChromeOut(player) {
      let g = MinF(RNFearRules.ChromePerSecond() * dt * p.chromeK * RandRangeF(0.3, 1.7), p.capChrome - st.chromeGained);
      if g > 0.0 {
        st.chromeGained += g;
        f += g;
      }
    }
    let hits = this.m_director.TakeHurt(EntityID.GetHash(npc.GetEntityID())) + this.m_shots;
    this.m_shots = 0;
    while hits > 0 {
      let g = MinF(RandRangeF(RNFearRules.HitMin(), RNFearRules.HitMax()) * p.hitK, p.capHit - st.hitGained);
      if g > 0.0 {
        st.hitGained += g;
        f += g;
      }
      hits -= 1;
    }
    st.fear = MaxF(RNFearRules.Start(this.m_info.factionFear, this.m_info.beaten), ClampF(f, 0.0, 100.0));
    this.ShowPanel(npc);
  }

  private func PlayerAiming(player: ref<PlayerPuppet>) -> Bool {
    let bb = GameInstance.GetBlackboardSystem(this.m_game).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    return IsDefined(bb) && bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.UpperBody) == EnumInt(gamePSMUpperBodyStates.Aim);
  }

  // A cyberarm (Mantis Blades, Gorilla Arms, Nanowires, Projectile Launcher) in V's hand.
  private func ChromeOut(player: ref<PlayerPuppet>) -> Bool {
    let item = GameInstance.GetTransactionSystem(this.m_game).GetItemInSlot(player, t"AttachmentSlots.WeaponRight");
    if !IsDefined(item) {
      return false;
    }
    let data = item.GetItemData();
    if !IsDefined(data) {
      return false;
    }
    let kind = data.GetItemType();
    return Equals(kind, gamedataItemType.Cyb_MantisBlades) || Equals(kind, gamedataItemType.Cyb_StrongArms)
      || Equals(kind, gamedataItemType.Cyb_NanoWires) || Equals(kind, gamedataItemType.Cyb_Launcher);
  }

  private func Chance() -> Int32 {
    // One of the few who never talk: no fear is enough.
    if this.m_info.profile.iron {
      return 0;
    }
    return RNFearRules.Chance(this.m_state.fear, RNFearRules.Resistance(this.m_info.rank, this.m_info.hate, this.m_info.spared, this.m_info.profile.loyalty));
  }

  private func ShowPanel(npc: ref<ScriptedPuppet>) -> Void {
    let wontTalk = this.m_info.profile.iron && this.m_state.refusals >= 1;
    this.m_canAsk = this.m_director.CanAsk(npc, this.m_state.fear) && !wontTalk;
    this.m_canRecruit = this.m_director.CanRecruit(npc);
    this.m_director.NoteAsk(npc, this.m_canAsk);
    let panel = RNFearPanel.Find(true);
    if !IsDefined(panel) {
      if !this.m_hintsOn {
        this.m_hintsOn = true;
        this.Hint(true);
      }
      return;
    }
    panel.Update(this.m_info.name, this.m_state.fear, wontTalk ? 3 : RNFearRules.Band(this.Chance()), this.m_canAsk, !this.m_canAsk);
    this.m_panelOn = true;
  }

  private func HidePanel() -> Void {
    if this.m_panelOn {
      this.m_panelOn = false;
      let panel = RNFearPanel.Find(false);
      if IsDefined(panel) {
        panel.Hide();
      }
    }
  }


  private func FindTarget() -> ref<ScriptedPuppet> {
    let player = GetPlayer(this.m_game);
    if !IsDefined(player) || !IsDefined(this.m_director) || RNInMenu(this.m_game) || player.IsInCombat()
      || VehicleComponent.IsMountedToVehicle(this.m_game, player) {
      return null;
    }
    let obj = GameInstance.GetTargetingSystem(this.m_game).GetLookAtObject(player, false, false);
    let npc = obj as ScriptedPuppet;
    if !IsDefined(npc) || npc.IsDead() || !ScriptedPuppet.IsDefeated(npc) {
      return null;
    }
    if Vector4.Distance(player.GetWorldPosition(), npc.GetWorldPosition()) > RNIntelMode.Reach() {
      return null;
    }
    if !this.m_director.CanQuestion(npc) {
      return null;
    }
    // F is the game's own loot key too: Hooks/LootHoldHook.reds withholds the loot prompt until this is done with.
    return npc;
  }

  private func Show(npc: ref<ScriptedPuppet>) -> Void {
    if this.m_showing && this.m_target == npc {
      return;
    }
    this.m_target = npc;
    this.m_info = this.m_director.FearInfo(npc);
    if !IsDefined(this.m_book) {
      this.m_book = new RNFearBook();
    }
    this.m_state = this.m_book.Get(EntityID.GetHash(npc.GetEntityID()), this.Now(),
      RNFearRules.Start(this.m_info.factionFear, this.m_info.beaten));
    this.m_lastTickAt = 0.0;
    this.m_canAsk = this.m_director.CanAsk(npc, this.m_state.fear);
    this.m_canRecruit = this.m_director.CanRecruit(npc);
    this.m_director.SetCaptive(EntityID.GetHash(npc.GetEntityID()));
    // F asks, holding F jacks in (James 12:59): the fear panel says so, or the game's own hints if it can't be drawn.
    this.m_showing = true;
    if !this.m_listening {
      this.m_pressed = false;
      GetPlayer(this.m_game).RegisterInputListener(this, n"Choice1");
      GetPlayer(this.m_game).RegisterInputListener(this, n"Choice1_Hold");
      GetPlayer(this.m_game).RegisterInputListener(this, n"Choice3");
      this.m_listening = true;
    }
  }

  private func Hint(show: Bool) -> Void {
    let ask: InputHintData;
    ask.action = n"Choice1";
    ask.source = n"RealNRAGEIntel";
    ask.localizedLabel = "Interrogate";
    ask.sortingPriority = -10;
    ask.holdIndicationType = inkInputHintHoldIndicationType.Press;
    SendInputHintData(this.m_game, show && this.m_canAsk, ask);
    let jack: InputHintData;
    jack.action = n"Choice1_Hold";
    jack.source = n"RealNRAGEIntel";
    jack.localizedLabel = "Jack in";
    jack.sortingPriority = -9;
    jack.holdIndicationType = inkInputHintHoldIndicationType.Hold;
    SendInputHintData(this.m_game, show, jack);
    let rec: InputHintData;
    rec.action = n"Choice3";
    rec.source = n"RealNRAGEIntel";
    rec.localizedLabel = "Recruit";
    rec.sortingPriority = -8;
    rec.holdIndicationType = inkInputHintHoldIndicationType.Press;
    SendInputHintData(this.m_game, show && this.m_canRecruit, rec);
  }

  private func Hide() -> Void {
    this.m_director.SetCaptive(0u);
    this.HidePanel();
    this.m_target = null;
    if this.m_listening {
      let player = GetPlayer(this.m_game);
      if IsDefined(player) {
        player.UnregisterInputListener(this, n"Choice1");
        player.UnregisterInputListener(this, n"Choice1_Hold");
        player.UnregisterInputListener(this, n"Choice3");
      }
      this.m_listening = false;
    }
    if !this.m_showing {
      return;
    }
    this.m_showing = false;
    this.m_hintsOn = false;
    this.Hint(false);
  }

  // The game sends Choice1 only on release and Choice1_Hold only when the hold completes (r6\config\inputContexts.xml,
  // acceptedEvents): there is no press event, so timing the press ourselves never fired (James 13:12).
  protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    if !this.m_showing {
      return false;
    }
    let name = ListenerAction.GetName(action);
    let kind = ListenerAction.GetType(action);
    if Equals(name, n"Choice1_Hold") && Equals(kind, gameinputActionType.BUTTON_HOLD_COMPLETE) {
      this.Act(RNIntelMode.JackIn());
      // The release that ends this hold is not a tap (set after Act, whose Hide clears it).
      this.m_pressed = true;
    } else if Equals(name, n"Choice1") && Equals(kind, gameinputActionType.BUTTON_RELEASED) {
      if this.m_pressed {
        this.m_pressed = false;
      } else if this.m_canAsk {
        this.Act(RNIntelMode.Question());
      }
    }
    if Equals(name, n"Choice3") && Equals(kind, gameinputActionType.BUTTON_RELEASED) && this.m_canRecruit {
      this.ActRecruit();
    }
    return false;
  }

  // Offer the ganger a place in V's crew: a low, fear-based chance; a refusal costs them some of their fear.
  private func ActRecruit() -> Void {
    let npc = this.m_target;
    let st = this.m_state;
    let fear = IsDefined(st) ? st.fear : 0.0;
    this.Hide();
    if IsDefined(npc) && IsDefined(this.m_director) {
      let lost = this.m_director.TryRecruit(npc, fear);
      if lost > 0.0 && IsDefined(st) {
        st.fear = MaxF(0.0, fear - lost);
      }
    }
  }

  private func Act(mode: Int32) -> Void {
    let npc = this.m_target;
    let st = this.m_state;
    let fear = IsDefined(st) ? st.fear : 0.0;
    let chance = mode == RNIntelMode.Question() && IsDefined(this.m_info) && IsDefined(st) ? this.Chance() : -1;
    this.Hide();
    if IsDefined(npc) && IsDefined(this.m_director) {
      let lost = this.m_director.GetIntel(npc, mode, chance, fear);
      // A refusal costs the captive some of their fear: V has to scare them again before asking twice.
      if lost > 0.0 && IsDefined(st) {
        st.fear = MaxF(0.0, fear - lost);
        st.refusals += 1;
      }
    }
  }
}

public class RNDownedPoll extends DelayCallback {
  public let prompt: wref<RNDownedPrompt>;

  public func Call() -> Void {
    if IsDefined(this.prompt) {
      this.prompt.Poll();
    }
  }
}
