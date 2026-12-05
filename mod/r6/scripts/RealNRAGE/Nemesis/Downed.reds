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

  // In the body's own choice list (Hooks/TalkChoicesHook.reds), on the layers the game fills from script for a
  // defeated NPC.
  public static func IsBodyLayer(tag: CName) -> Bool {
    return Equals(tag, n"Loot") || Equals(tag, n"GenericTalk") || Equals(tag, n"ReturnTalk");
  }
  public static func QuestionChoice() -> String { return "RNIntelQuestion"; }
  public static func JackInChoice() -> String { return "RNIntelJackIn"; }

  public static func Choices() -> array<InteractionChoice> {
    let out: array<InteractionChoice>;
    let ask: InteractionChoice;
    ask.caption = "Question";
    ask.choiceMetaData.tweakDBName = RNIntelMode.QuestionChoice();
    ArrayPush(out, ask);
    let jack: InteractionChoice;
    jack.caption = "Jack in";
    jack.choiceMetaData.tweakDBName = RNIntelMode.JackInChoice();
    ArrayPush(out, jack);
    return out;
  }
}

// The choices shown when V looks at a ganger who is down but alive: [R] Question, [Hold R] Jack in. They use the
// game's own dialogue-choice widget (the UIInteractions blackboard), and R (Choice2) because F would also pick the
// body up. Checked four times a second; shown only out of combat, on foot, with no menu open.
public class RNDownedPrompt extends IScriptable {
  private let m_director: wref<NemesisDirector>;
  private let m_game: GameInstance;
  private let m_target: wref<ScriptedPuppet>;
  private let m_showing: Bool;
  private let m_listening: Bool;
  private let m_pressedAt: Float;
  private let m_pressed: Bool;
  private let m_running: Bool;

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
      if this.m_pressed && this.Now() - this.m_pressedAt >= RNIntelMode.HoldSeconds() {
        this.m_pressed = false;
        this.Act(RNIntelMode.JackIn());
      }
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
    if this.m_showing && this.m_target == npc && RNChoiceHubs.Has(this.m_game, RNIntelMode.HubId()) {
      return;
    }
    this.m_target = npc;
    let core = RealNRAGESystem.Get(this.m_game);
    let rec = core.RecordForEntity(npc.GetEntityID());
    let gang = IsDefined(rec) ? rec.gang : TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    let hub: ListChoiceHubData;
    hub.id = RNIntelMode.HubId();
    hub.activityState = EVisualizerActivityState.Active;
    hub.title = IsDefined(rec) ? rec.Name() : RNRules.FactionName(gang);
    let ask: ListChoiceData;
    ask.localizedName = "Question";
    ask.inputActionName = n"Choice2";
    ArrayPush(hub.choices, ask);
    let jack: ListChoiceData;
    jack.localizedName = "[Hold] Jack in";
    jack.inputActionName = n"Choice2";
    ArrayPush(hub.choices, jack);
    RNChoiceHubs.Put(this.m_game, hub);
    this.m_showing = true;
    if !this.m_listening {
      GetPlayer(this.m_game).RegisterInputListener(this, n"Choice2");
      this.m_listening = true;
    }
  }

  private func Hide() -> Void {
    this.m_target = null;
    this.m_pressed = false;
    if this.m_listening {
      let player = GetPlayer(this.m_game);
      if IsDefined(player) {
        player.UnregisterInputListener(this, n"Choice2");
      }
      this.m_listening = false;
    }
    if !this.m_showing {
      return;
    }
    this.m_showing = false;
    // Only our choices go: anything the game put there stays.
    RNChoiceHubs.Remove(this.m_game, RNIntelMode.HubId());
  }

  protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    if !this.m_showing || NotEquals(ListenerAction.GetName(action), n"Choice2") {
      return false;
    }
    let kind = ListenerAction.GetType(action);
    if Equals(kind, gameinputActionType.BUTTON_PRESSED) {
      this.m_pressed = true;
      this.m_pressedAt = this.Now();
    } else if Equals(kind, gameinputActionType.BUTTON_RELEASED) && this.m_pressed {
      this.m_pressed = false;
      this.Act(this.Now() - this.m_pressedAt >= RNIntelMode.HoldSeconds() ? RNIntelMode.JackIn() : RNIntelMode.Question());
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
