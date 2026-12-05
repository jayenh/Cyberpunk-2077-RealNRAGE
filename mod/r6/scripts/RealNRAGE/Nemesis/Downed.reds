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

  public func Poll() -> Void {
    let target = this.FindTarget();
    if IsDefined(target) {
      this.Show(target);
    } else {
      this.Hide();
    }
    this.Schedule();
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
    return npc;
  }

  private func Show(npc: ref<ScriptedPuppet>) -> Void {
    let canAsk = this.m_director.CanAsk(npc);
    if this.m_showing && this.m_target == npc && Equals(this.m_canAsk, canAsk) {
      return;
    }
    if this.m_showing {
      this.Hint(false);
    }
    this.m_target = npc;
    this.m_canAsk = canAsk;
    // Two prompts in the game's own control hints on the right (James 12:59): F interrogates, holding F jacks in.
    // F does nothing else on a body (R picks it up), and it is the grab key elsewhere.
    this.Hint(true);
    this.m_showing = true;
    if !this.m_listening {
      this.m_pressed = false;
      GetPlayer(this.m_game).RegisterInputListener(this, n"Choice1");
      GetPlayer(this.m_game).RegisterInputListener(this, n"Choice1_Hold");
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
  }

  private func Hide() -> Void {
    this.m_target = null;
    if this.m_listening {
      let player = GetPlayer(this.m_game);
      if IsDefined(player) {
        player.UnregisterInputListener(this, n"Choice1");
        player.UnregisterInputListener(this, n"Choice1_Hold");
      }
      this.m_listening = false;
    }
    if !this.m_showing {
      return;
    }
    this.m_showing = false;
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
    return false;
  }

  private func Act(mode: Int32) -> Void {
    let npc = this.m_target;
    this.Hide();
    if IsDefined(npc) && IsDefined(this.m_director) {
      this.m_director.GetIntel(npc, mode);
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
