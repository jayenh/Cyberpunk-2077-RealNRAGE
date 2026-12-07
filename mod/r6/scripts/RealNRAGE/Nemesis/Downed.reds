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

  // LC3d (Q13): V's own skill moves the jack-in odds. Intelligence above 3 and a better cyberdeck help.
  public static func BurnoutPercentFor(rank: Int32, intelligence: Int32, deck: Int32) -> Int32 {
    return RNRules.Clamp(30 + 5 * rank - 2 * Max(0, intelligence - 3) - deck, 5, 60);
  }

  public static func JackInIntelPercentFor(rank: Int32, intelligence: Int32, deck: Int32, breach: Bool) -> Int32 {
    return RNRules.Clamp(55 - 8 * rank + 2 * Max(0, intelligence - 3) + deck + (breach ? 5 : 0), 15, 90);
  }

  public static func SelfTest() -> Void {
    // Base V (Int 3, no deck) at rank 2; Int 9 with an epic deck.
    if RNIntelMode.BurnoutPercentFor(2, 3, 0) != 40 || RNIntelMode.JackInIntelPercentFor(2, 3, 0, false) != 39
      || RNIntelMode.BurnoutPercentFor(2, 9, 6) != 22 || RNIntelMode.JackInIntelPercentFor(4, 20, 8, true) != 70 {
      RNLog("SELF-TEST FAILED: RNIntelMode jack-in odds");
    }
  }

  // V must be this close to the body (metres).
  public static func Reach() -> Float { return 2.5; }
}

// The prompts shown when V looks at a ganger who is down but alive: [C] Interrogate, [Hold C] Jack in, [1] Recruit, in
// the game's own control hints on the right (James 12:59; a first try in the choice widget on R fought the game's
// [R] Pick Up Body prompt and flickered). Checked four times a second; out of combat, on foot, no menu open.
// The key is the game's crouch toggle (ToggleCrouch, C by default; James 21:00): F is loot, T the phone, Q melee and
// E cyberware. V crouches too, which the player sees and undoes with C. Listened to only while these prompts are up,
// so crouching anywhere else is untouched.
public class RNDownedPrompt extends IScriptable {
  private let m_director: wref<NemesisDirector>;
  private let m_game: GameInstance;
  private let m_target: wref<ScriptedPuppet>;
  private let m_showing: Bool;
  private let m_listening: Bool;
  private let m_pressed: Bool;
  // The crouch key press being timed (tap: Interrogate on release; held RNDownedKeys.HoldSeconds: Jack in).
  private let m_pressId: Int32;
  private let m_held: Bool;
  private let m_running: Bool;
  // Whether [C] Interrogate is offered: not after a refusal, when only [Hold C] Jack in is left (James 14:36).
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

  public func Start(director: ref<NemesisDirector>, game: GameInstance) -> Void {
    if this.m_running {
      return;
    }
    this.m_director = director;
    this.m_game = game;
    this.m_running = true;
  }

  private func Now() -> Float {
    return EngineTime.ToFloat(GameInstance.GetEngineTime(this.m_game));
  }

  // Four times a second, from NemesisDirector.PollPrompts (one look-at query shared with the vendor talk prompt).
  public func Poll(look: ref<GameObject>) -> Void {
    let target = this.FindTarget(look);
    if IsDefined(target) {
      this.Show(target);
      this.TickFear(target);
    } else {
      this.Hide();
    }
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
    // Hits no longer scare them (James 20:33: a downed ganger has next to no health, so a fist, a bat or one bullet
    // ended the talk): the count is cleared and nothing is added. Aiming and chrome do the scaring.
    this.m_director.TakeHurt(EntityID.GetHash(npc.GetEntityID()));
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
    panel.Update(this.m_info.name, this.m_state.fear, wontTalk ? 3 : RNFearRules.Band(this.Chance()), this.m_canAsk, !this.m_canAsk, RNDownedKeys.CrouchKey(this.m_game));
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


  private func FindTarget(look: ref<GameObject>) -> ref<ScriptedPuppet> {
    let player = GetPlayer(this.m_game);
    if !IsDefined(player) || !IsDefined(this.m_director) || RNInMenu(this.m_game) || player.IsInCombat() || player.IsReplacer()
      || VehicleComponent.IsMountedToVehicle(this.m_game, player) {
      return null;
    }
    let npc = look as ScriptedPuppet;
    if !IsDefined(npc) || npc.IsDead() || !ScriptedPuppet.IsDefeated(npc) {
      return null;
    }
    if Vector4.Distance(player.GetWorldPosition(), npc.GetWorldPosition()) > RNIntelMode.Reach() {
      return null;
    }
    if !this.m_director.CanQuestion(npc) {
      return null;
    }
    // Hooks/LootHoldHook.reds withholds the loot prompt until this is done with (from when this was on F, the loot key).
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
    // C asks, holding C jacks in (James 21:00): the fear panel says so, or the game's own hints if it can't be drawn.
    this.m_showing = true;
    if !this.m_listening {
      this.m_pressed = false;
      this.m_held = false;
      GetPlayer(this.m_game).RegisterInputListener(this, n"ToggleCrouch");
      GetPlayer(this.m_game).RegisterInputListener(this, n"Choice3");
      this.m_listening = true;
    }
  }

  private func Hint(show: Bool) -> Void {
    let ask: InputHintData;
    ask.action = n"ToggleCrouch";
    ask.source = n"RealNRAGEIntel";
    ask.localizedLabel = "Interrogate";
    ask.sortingPriority = -10;
    ask.holdIndicationType = inkInputHintHoldIndicationType.Press;
    SendInputHintData(this.m_game, show && this.m_canAsk, ask);
    let jack: InputHintData;
    jack.action = n"ToggleCrouch";
    jack.source = n"RealNRAGEIntelHold";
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
        player.UnregisterInputListener(this, n"ToggleCrouch");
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

  // ToggleCrouch sends press and release (r6\config\inputContexts.xml acceptedEvents) but has no hold of its own, so
  // the hold is timed here: still down after RNDownedKeys.HoldSeconds is Jack in, an earlier release is Interrogate.
  protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    if !this.m_showing {
      return false;
    }
    let name = ListenerAction.GetName(action);
    let kind = ListenerAction.GetType(action);
    if Equals(name, n"ToggleCrouch") {
      if Equals(kind, gameinputActionType.BUTTON_PRESSED) {
        this.m_pressId += 1;
        this.m_pressed = true;
        this.m_held = false;
        let cb = new RNDownedHoldCheck();
        cb.prompt = this;
        cb.pressId = this.m_pressId;
        GameInstance.GetDelaySystem(this.m_game).DelayCallback(cb, RNDownedKeys.HoldSeconds(), false);
      } else if Equals(kind, gameinputActionType.BUTTON_RELEASED) {
        let tap = this.m_pressed && !this.m_held;
        this.m_pressed = false;
        this.m_held = false;
        if tap && this.m_canAsk {
          this.Act(RNIntelMode.Question());
        }
      }
    }
    if Equals(name, n"Choice3") && Equals(kind, gameinputActionType.BUTTON_RELEASED) && this.m_canRecruit {
      this.ActRecruit();
    }
    return false;
  }

  // From RNDownedHoldCheck: the crouch key went down HoldSeconds ago; still down and the same press is Jack in.
  public func HoldCheck(pressId: Int32) -> Void {
    if this.m_showing && this.m_pressed && !this.m_held && pressId == this.m_pressId {
      this.m_held = true;
      this.Act(RNIntelMode.JackIn());
    }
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


// What V brings to a jack-in: Intelligence, the cyberdeck's quality (0 none/common, up to 8 legendary) and a breach perk.
public abstract class RNJackSkill {
  public static func Intelligence(game: GameInstance) -> Int32 {
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return 3;
    }
    return Cast<Int32>(GameInstance.GetStatsSystem(game).GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.Intelligence));
  }

  public static func Deck(game: GameInstance) -> Int32 {
    let player = GetPlayer(game);
    if !IsDefined(player) || !EquipmentSystem.IsCyberdeckEquipped(player) {
      return 0;
    }
    let id = EquipmentSystem.GetData(player).GetActiveItem(gamedataEquipmentArea.SystemReplacementCW);
    let rec = RPGManager.GetItemRecord(id);
    if !IsDefined(rec) {
      return 0;
    }
    let q = rec.Quality().Value();
    switch q {
      case gamedataQuality.Uncommon: return 2;
      case gamedataQuality.Rare: return 4;
      case gamedataQuality.Epic: return 6;
      case gamedataQuality.Legendary: return 8;
      case gamedataQuality.Iconic: return 8;
    }
    return 0;
  }

  public static func Burnout(game: GameInstance, rank: Int32) -> Int32 {
    return RNIntelMode.BurnoutPercentFor(rank, RNJackSkill.Intelligence(game), RNJackSkill.Deck(game));
  }

  public static func Intel(game: GameInstance, rank: Int32) -> Int32 {
    return RNIntelMode.JackInIntelPercentFor(rank, RNJackSkill.Intelligence(game), RNJackSkill.Deck(game), false);
  }
}

public class RNDownedHoldCheck extends DelayCallback {
  public let prompt: wref<RNDownedPrompt>;
  public let pressId: Int32;

  public func Call() -> Void {
    if IsDefined(this.prompt) {
      this.prompt.HoldCheck(this.pressId);
    }
  }
}

// The questioning keys: the game's crouch toggle, held this long for Jack in (the game's own holds are 0.3 s).
public abstract class RNDownedKeys {
  public static func HoldSeconds() -> Float { return 0.4; }

  // The key the player has crouch toggle on, for the fear panel ("C" by default); the game's hints show their own.
  public static func CrouchKey(game: GameInstance) -> String {
    let v = GameInstance.GetSettingsSystem(game).GetVar(n"/key_bindings/SettingsLocomotion", n"crouchToggle") as ConfigVarListName;
    if IsDefined(v) {
      let key = NameToString(v.GetValue());
      if StrBeginsWith(key, "IK_") && StrLen(key) > 3 {
        return StrMid(key, 3);
      }
    }
    return "C";
  }
}
