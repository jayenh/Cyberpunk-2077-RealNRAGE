module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// Street life (Phase 5, data layer step 4). Script and data together:
//   data   - realnrage\street\anchor.ent (tools/assets/anchor.py): a bare entity of ours carrying the game's own idle
//            and pose workspots as components named rn_<activity>__<rig>__<n>, each checked against the bodies its
//            animations are made for. Nothing visible; it only gives the workspot a place to play.
//   script - this file: one anchor per member at the spot they already stand on, then
//            WorkspotGameSystem.PlayInDeviceSimple(anchor, npc, false, component) (spike D2). Out again with
//            SendSlowExitSignal when V comes up to them (they turn to watch V as before) and SendFastExitSignal on
//            hostility. A body with no component for the activity just keeps standing, as before this step.
// Script picks who does what and when they stop; data says which workspot suits which body. Anchors are spawned
// with persistSpawn off and tagged RealNRAGE: nothing here is saved, a load simply leaves everyone standing.
// Settings > Living City > Street life switches all of it off.

public abstract class RNStreetLifeRules {
  // Chance (percent) a street group member takes up an idle rather than just standing and talking.
  public static func IdlePercent() -> Int32 { return RNData.Int("StreetLife.IdlePercent", 70); }
  // Chance (percent) a ganger who loses their nerve (Street Cred presence) gives up on the spot instead of running.
  public static func SurrenderPercent() -> Int32 { return RNData.Int("StreetLife.SurrenderPercent", 50); }
  // V this close to a hostage frees them: they get up.
  public static func FreeDistance() -> Float { return 2.5; }
  // Seconds after spawning before the first try (the entities stream in), and how many tries.
  public static func FirstTry() -> Float { return 2.5; }
  public static func Tries() -> Int32 { return 4; }
  public static func Variants() -> Int32 { return 3; }

  // The rig an NPC record is built on, from its name (RNLooks.Body) or failing that its sex.
  public static func Rig(recordName: String) -> String {
    switch RNLooks.Body(recordName) {
      case "ma": return "man_base";
      case "wa": return "woman_base";
      case "mb": return "man_big";
      case "mba": return "man_big";
      case "wba": return "woman_big";
      case "mm": return "man_massive";
    }
    return RNRules.IsFemaleRecordName(recordName) ? "woman_base" : "man_base";
  }

  // An idle for roll 0..99: standing about and smoking most, a knife or a bat now and then.
  public static func Idle(roll: Int32) -> String {
    if roll < 25 { return "stand"; }
    if roll < 50 { return "smoke"; }
    if roll < 65 { return "drink"; }
    if roll < 80 { return "phone"; }
    if roll < 88 { return "squat"; }
    if roll < 94 { return "knife"; }
    return "bat";
  }

  // Giving up for roll 0..99: hands up mostly, else down on the ground.
  public static func Surrender(roll: Int32) -> String {
    if roll < 50 { return "handsup"; }
    if roll < 80 { return "kneel"; }
    return "cower";
  }

  // What to try when a body has no workspot for the first choice.
  public static func Fallback(activity: String) -> String {
    switch activity {
      case "kneel": return "handsup";
      case "cower": return "kneel";
      case "handsup": return "cower";
    }
    return Equals(activity, "stand") ? "" : "stand";
  }

  public static func Component(activity: String, rig: String, n: Int32) -> CName {
    return StringToName("rn_" + activity + "__" + rig + "__" + ToString(n));
  }

  public static func SelfTest() -> Void {
    let failed = 0;
    failed += RNRules.Expect("life: tyger man", Equals(RNStreetLifeRules.Rig("Character.tyger_claws_gangster1_ma"), "man_base") ? 1 : 0, 1);
    failed += RNRules.Expect("life: animal big", Equals(RNStreetLifeRules.Rig("Character.animals_bouncer1_melee1_mb"), "man_big") ? 1 : 0, 1);
    failed += RNRules.Expect("life: by sex", Equals(RNStreetLifeRules.Rig("Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"), "woman_base") ? 1 : 0, 1);
    failed += RNRules.Expect("life: component", Equals(NameToString(RNStreetLifeRules.Component("smoke", "man_base", 2)), "rn_smoke__man_base__2") ? 1 : 0, 1);
    failed += RNRules.Expect("life: idle ends", Equals(RNStreetLifeRules.Idle(0), "stand") && Equals(RNStreetLifeRules.Idle(99), "bat") ? 1 : 0, 1);
    failed += RNRules.Expect("life: fallback stops", Equals(RNStreetLifeRules.Fallback("stand"), "") ? 1 : 0, 1);
    if failed == 0 {
      RNLog("street life self-test passed");
    }
  }
}

// One NPC in (or waiting for) a workspot on one anchor of ours.
public class RNLifeSlot {
  public let npc: EntityID;
  public let anchor: EntityID;
  public let activity: String;
  public let rig: String;
  // 0 a street group idle, 1 a hostage pose, 2 a surrender.
  public let kind: Int32;
  // 0 waiting to go in, 1 in, 2 out for now (V is near; back in when V goes), 3 finished.
  public let state: Int32;
  public let tries: Int32;
  public let doneAt: Float;
  public let health: Float;
}

public class RNStreetLife extends IScriptable {
  private let m_game: GameInstance;
  private let m_slots: array<ref<RNLifeSlot>>;
  private let m_ticking: Bool;
  private let m_noticed: Bool;

  public static func Make(game: GameInstance) -> ref<RNStreetLife> {
    let l = new RNStreetLife();
    l.m_game = game;
    return l;
  }

  public func On() -> Bool {
    let lc = RNLivingCity.Get(this.m_game);
    return IsDefined(lc) && lc.On(RNLC.StreetLife());
  }

  // A street group member at their spot, facing the way they already face: maybe an idle.
  public func Street(npc: EntityID, record: TweakDBID, at: Vector4, facing: Quaternion) -> Void {
    if !this.On() || RandRange(0, 100) >= RNStreetLifeRules.IdlePercent() {
      return;
    }
    this.Add(npc, record, at, facing, RNStreetLifeRules.Idle(RandRange(0, 100)), 0);
  }

  // A tracked lead's camp at their hideout (kind 3): an idle, ended like a street group's by a fight or a hurt.
  public func Camp(npc: EntityID, record: TweakDBID, at: Vector4, facing: Quaternion) -> Void {
    if !this.On() || RandRange(0, 100) >= RNStreetLifeRules.IdlePercent() {
      return;
    }
    this.Add(npc, record, at, facing, RNStreetLifeRules.Idle(RandRange(0, 100)), 3);
  }

  // A crew member held hostage kneels until V reaches them.
  public func Hostage(npc: EntityID, record: TweakDBID, at: Vector4, facing: Quaternion) -> Void {
    if this.On() {
      this.Add(npc, record, at, facing, "kneel", 1);
    }
  }

  // A ganger who lost their nerve: true when they give up here (hands up, kneeling or cowering) instead of running.
  public func Surrender(npc: ref<ScriptedPuppet>, opt force: Bool, opt pose: String) -> Bool {
    if !this.On() || !IsDefined(npc) || !force && RandRange(0, 100) >= RNStreetLifeRules.SurrenderPercent() {
      return false;
    }
    let player = GetPlayer(this.m_game);
    if !IsDefined(player) {
      return false;
    }
    // They stop fighting V; hurting them again makes them hostile and ends it (Watch).
    npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
    let away = Vector4.Normalize(npc.GetWorldPosition() - player.GetWorldPosition());
    let facing = Quaternion.BuildFromDirectionVector(new Vector4(-away.X, -away.Y, 0.0, 0.0), new Vector4(0.0, 0.0, 1.0, 0.0));
    let slot = this.Add(npc.GetEntityID(), npc.GetRecordID(), npc.GetWorldPosition(), facing, NotEquals(pose, "") ? pose : RNStreetLifeRules.Surrender(RandRange(0, 100)), 2);
    slot.health = this.Health(npc);
    return true;
  }

  private func Add(npc: EntityID, record: TweakDBID, at: Vector4, facing: Quaternion, activity: String, kind: Int32) -> ref<RNLifeSlot> {
    let spec = new DynamicEntitySpec();
    spec.templatePath = r"realnrage\\street\\anchor.ent";
    spec.position = at;
    spec.orientation = facing;
    spec.persistState = false;
    spec.persistSpawn = false;
    spec.tags = [n"RealNRAGE", n"RealNRAGE.Street", n"RealNRAGE.Anchor"];
    let s = new RNLifeSlot();
    s.npc = npc;
    s.anchor = GameInstance.GetDynamicEntitySystem().CreateEntity(spec);
    s.activity = activity;
    s.rig = RNStreetLifeRules.Rig(TDBID.ToStringDEBUG(record));
    s.kind = kind;
    ArrayPush(this.m_slots, s);
    this.Tick(RNStreetLifeRules.FirstTry());
    return s;
  }

  // The street group noticed V (they come out of their idles to watch V) or forgot V (they go back to them).
  public func Noticed(on: Bool) -> Void {
    if Equals(this.m_noticed, on) {
      return;
    }
    this.m_noticed = on;
    let ws = GameInstance.GetWorkspotSystem(this.m_game);
    for s in this.m_slots {
      if s.kind == 0 && on && s.state == 1 {
        let npc = GameInstance.FindEntityByID(this.m_game, s.npc) as GameObject;
        if IsDefined(npc) && ws.IsActorInWorkspot(npc) {
          ws.SendSlowExitSignal(npc);
        }
        s.state = 2;
      } else if s.kind == 0 && !on && s.state == 2 {
        s.state = 0;
        s.tries = 0;
      }
    }
    if !on {
      this.Tick(1.0);
    }
  }

  // Everyone of a kind out of their workspot at once and the anchors gone (the street group left, the hunt ended).
  public func End(kind: Int32) -> Void {
    let keep: array<ref<RNLifeSlot>>;
    for s in this.m_slots {
      if s.kind == kind {
        this.Finish(s, true);
        GameInstance.GetDynamicEntitySystem().DeleteEntity(s.anchor);
      } else {
        ArrayPush(keep, s);
      }
    }
    this.m_slots = keep;
    if kind == 0 {
      this.m_noticed = false;
    }
  }

  private func Finish(s: ref<RNLifeSlot>, fast: Bool) -> Void {
    if s.state == 3 {
      return;
    }
    let npc = GameInstance.FindEntityByID(this.m_game, s.npc) as GameObject;
    let ws = GameInstance.GetWorkspotSystem(this.m_game);
    if IsDefined(npc) && ws.IsActorInWorkspot(npc) {
      if fast {
        ws.SendFastExitSignal(npc);
      } else {
        ws.SendSlowExitSignal(npc);
      }
    }
    s.state = 3;
    s.doneAt = this.Now();
  }

  private func Now() -> Float {
    return EngineTime.ToFloat(GameInstance.GetEngineTime(this.m_game));
  }

  private func Health(npc: ref<ScriptedPuppet>) -> Float {
    return GameInstance.GetStatPoolsSystem(this.m_game).GetStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, true);
  }

  private func Tick(delay: Float) -> Void {
    if this.m_ticking {
      return;
    }
    this.m_ticking = true;
    let cb = new RNStreetLifeTick();
    cb.life = this;
    GameInstance.GetDelaySystem(this.m_game).DelayCallback(cb, delay, false);
  }

  // Twice a second while anyone has a slot: put the waiting ones in, take out anyone who turned hostile, free a
  // hostage V reached, and let go of finished anchors a few seconds after their exit.
  public func Update() -> Void {
    this.m_ticking = false;
    let player = GetPlayer(this.m_game);
    let des = GameInstance.GetDynamicEntitySystem();
    let ws = GameInstance.GetWorkspotSystem(this.m_game);
    let keep: array<ref<RNLifeSlot>>;
    for s in this.m_slots {
      let npc = GameInstance.FindEntityByID(this.m_game, s.npc) as ScriptedPuppet;
      if s.state != 3 && (!IsDefined(npc) && s.state != 0 || IsDefined(npc) && (npc.IsDead() || ScriptedPuppet.IsDefeated(npc))) {
        this.Finish(s, true);
      }
      let why = s.state != 3 && IsDefined(npc) && IsDefined(player) ? this.Hostile(s, npc, player) : "";
      if NotEquals(why, "") {
        this.Finish(s, true);
        RNLog("street life: " + s.activity + " ended (" + why + ")");
      }
      if s.state == 1 && s.kind == 1 && IsDefined(player) && IsDefined(npc)
        && Vector4.Distance(player.GetWorldPosition(), npc.GetWorldPosition()) < RNStreetLifeRules.FreeDistance() {
        this.Finish(s, false);
        RNLog("street life: hostage freed, V reached them");
      }
      if s.state == 0 && !(s.kind == 0 && this.m_noticed) {
        this.Enter(s, npc);
      } else if s.state == 1 && s.tries == 1 && IsDefined(npc) && !ws.IsActorInWorkspot(npc) {
        // The quick call did not take: the full one once, sliding them onto the anchor.
        let anchor = GameInstance.FindEntityByID(this.m_game, s.anchor) as GameObject;
        if IsDefined(anchor) {
          ws.PlayInDevice(anchor, npc, n"", this.Picked(anchor, s), n"", n"", 1.0, WorkspotSlidingBehaviour.PlayAtResourcePosition);
        }
        s.tries = 2;
      }
      if s.state == 3 && this.Now() - s.doneAt > 4.0 {
        des.DeleteEntity(s.anchor);
      } else {
        ArrayPush(keep, s);
      }
    }
    this.m_slots = keep;
    if ArraySize(this.m_slots) > 0 {
      this.Tick(0.5);
    }
  }

  // Why this slot's pose should end now ("" if it stays). Street people are hostile to V in the game's own sense from
  // the moment they spawn (Director.OnHuntAttached: the game's detection decides when they notice V), so their
  // attitude says nothing; a fight does. Someone who gave up stays down until they are hurt again.
  private func Hostile(s: ref<RNLifeSlot>, npc: ref<ScriptedPuppet>, player: ref<PlayerPuppet>) -> String {
    if s.kind == 1 {
      return "";
    }
    if s.kind == 2 {
      return this.Health(npc) < s.health - 1.0 ? "hurt again" : "";
    }
    if Equals(npc.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat) {
      return "combat";
    }
    if this.Health(npc) < 99.0 {
      return "hurt";
    }
    return "";
  }

  // The component for this slot's activity and body on the anchor, falling back to a related activity; n"" if
  // this body has none of them.
  private func Picked(anchor: ref<GameObject>, s: ref<RNLifeSlot>) -> CName {
    let activity = s.activity;
    while NotEquals(activity, "") {
      let found: array<CName>;
      let n = 1;
      while n <= RNStreetLifeRules.Variants() {
        let c = RNStreetLifeRules.Component(activity, s.rig, n);
        if IsDefined(anchor.FindComponentByName(c)) {
          ArrayPush(found, c);
        }
        n += 1;
      }
      if ArraySize(found) > 0 {
        s.activity = activity;
        return found[RandRange(0, ArraySize(found))];
      }
      activity = RNStreetLifeRules.Fallback(activity);
      if Equals(activity, s.activity) {
        activity = "";
      }
    }
    return n"";
  }

  private func Enter(s: ref<RNLifeSlot>, npc: ref<ScriptedPuppet>) -> Void {
    let anchor = GameInstance.FindEntityByID(this.m_game, s.anchor) as GameObject;
    if !IsDefined(anchor) || !IsDefined(npc) {
      s.tries += 1;
      if s.tries >= RNStreetLifeRules.Tries() {
        s.state = 3;
        s.doneAt = this.Now();
        RNLog("street life: gave up on " + s.activity + (IsDefined(anchor) ? "" : " (anchor not loaded: is RealNRAGE.archive installed with ArchiveXL?)"));
      }
      return;
    }
    let comp = this.Picked(anchor, s);
    if Equals(comp, n"") {
      s.state = 3;
      s.doneAt = this.Now();
      RNLog("street life: no " + s.activity + " for a " + s.rig + " body, standing");
      return;
    }
    GameInstance.GetWorkspotSystem(this.m_game).PlayInDeviceSimple(anchor, npc, false, comp);
    s.state = 1;
    s.tries = 1;
    RNLog("street life: " + NameToString(comp));
  }
}

public class RNStreetLifeTick extends DelayCallback {
  public let life: wref<RNStreetLife>;

  public func Call() -> Void {
    if IsDefined(this.life) {
      this.life.Update();
    }
  }
}
