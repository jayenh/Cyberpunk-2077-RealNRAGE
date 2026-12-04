module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// Phase 1 nemesis loop for the Tyger Claws:
//   V puts a Claw down without killing him  -> he becomes a named nemesis and swears revenge;
//   V kills a Claw                            -> small chance he lived anyway and becomes a nemesis;
//   after some game hours                     -> he comes hunting V, with backup, stronger each time;
//   V beats him again                         -> promoted, hates V more, comes back sooner;
//   V kills him                               -> he may cheat death again (less likely each time), else he's gone.
public class NemesisDirector extends ScriptableSystem {
  // The hunt in progress (not saved: spawns never survive a reload, see RealNRAGESystem.OnRestored).
  private let m_huntRecId: Int32;
  private let m_huntNemesisId: EntityID;
  private let m_huntIds: array<EntityID>;
  // Where the last hunt ended, so its leftovers are cleaned up once V has moved on.
  private let m_leftoverAt: Vector4;
  private let m_hasLeftovers: Bool;

  private let m_tickRunning: Bool;
  // Hunt entities already set up (buffs, hostility).
  private let m_setUp: array<EntityID>;

  private func FirstAttach(id: EntityID) -> Bool {
    for done in this.m_setUp {
      if Equals(done, id) {
        return false;
      }
    }
    ArrayPush(this.m_setUp, id);
    if ArraySize(this.m_setUp) > 64 {
      ArrayErase(this.m_setUp, 0);
    }
    return true;
  }

  public static func Get(game: GameInstance) -> ref<NemesisDirector> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Nemesis.NemesisDirector") as NemesisDirector;
  }

  public static func Gang() -> CName { return n"TygerClaws"; }
  public static func TickSeconds() -> Float { return 10.0; }

  public func OnAttach() -> Void {
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnHuntAttached")
      .AddTarget(DynamicEntityTarget.Tag(n"RealNRAGE.Hunt"));
  }

  // Called from the death/defeat hooks and from the first tick; safe to call more than once.
  public func EnsureTicking() -> Void {
    if this.m_tickRunning {
      return;
    }
    this.m_tickRunning = true;
    this.ScheduleTick();
  }

  private func ScheduleTick() -> Void {
    let cb = new NemesisTick();
    cb.director = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, NemesisDirector.TickSeconds(), false);
  }

  // ---- game events (from Hooks/) ----

  public func OnNpcDown(npc: ref<ScriptedPuppet>, killed: Bool) -> Void {
    if !IsDefined(npc) || npc.IsPlayer() {
      return;
    }
    this.EnsureTicking();
    let core = RealNRAGESystem.Get(npc.GetGame());
    if !IsDefined(core) {
      return;
    }
    let byV = core.WasHitByV(npc.GetEntityID());
    let rec = core.RecordForEntity(npc.GetEntityID());

    if IsDefined(rec) && !rec.IsSpike() {
      this.OnNemesisDown(core, npc, rec, killed, byV);
      return;
    }
    if IsDefined(rec) {
      return; // Phase 0 spike records are handled by Spikes/DownedSpike.reds.
    }
    if !byV {
      return;
    }
    let gang = TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    if NotEquals(gang, NemesisDirector.Gang()) {
      return;
    }
    if core.LivingNemeses() >= RNRules.MaxLivingNemeses() {
      return;
    }
    if killed {
      let roll = RandRange(0, 100);
      let need = RNRules.CheatDeathPercent(0, 0);
      RNLog("claw killed by V: cheat-death roll " + ToString(roll) + " < " + ToString(need) + "?");
      if roll >= need {
        return;
      }
    }
    if killed {
      this.Promote(core, npc, true);
      return;
    }
    // "Defeated" also fires as a ganger goes down on his way to dying. Wait a moment: if he's still alive then,
    // he was knocked out; if he died, his death event has already been handled as a kill.
    let check = new NemesisKnockoutCheck();
    check.director = this;
    check.npc = npc;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(check, 3.0, false);
  }

  public func ConfirmKnockout(npc: ref<ScriptedPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      RNLog("knockout not confirmed: he died");
      return;
    }
    let core = RealNRAGESystem.Get(npc.GetGame());
    if IsDefined(core.RecordForEntity(npc.GetEntityID())) || core.LivingNemeses() >= RNRules.MaxLivingNemeses() {
      return;
    }
    this.Promote(core, npc, false);
  }

  // A plain Claw becomes a nemesis.
  private func Promote(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, cheatedDeath: Bool) -> Void {
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(npc.GetRecordID()));
    let rec = core.NewNemesis(NemesisDirector.Gang(), npc.GetRecordID(), npc.GetCurrentAppearanceName(), female);
    if cheatedDeath {
      rec.scars = 1;
      rec.hate = RNRules.HateAfterCheatDeath(0);
    } else {
      rec.timesBeatenByV = 1;
      rec.hate = RNRules.HateAfterDefeat(0);
    }
    rec.returnAt = core.Now() + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
    core.LinkEntity(npc.GetEntityID(), rec.id);
    RNLog("new nemesis " + rec.Describe());
    if !cheatedDeath {
      // If V killed him, V shouldn't know yet: the surprise is when he turns up.
      RNNotify(npc.GetGame(), "Tyger Claws: " + rec.Nick() + " will remember you.");
    }
  }

  private func OnNemesisDown(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>, killed: Bool, byV: Bool) -> Void {
    if !rec.alive {
      return;
    }
    let wasHunting = rec.id == this.m_huntRecId;
    let now = core.Now();
    if !killed {
      if !byV {
        return; // knocked down by someone else: he'll get up
      }
      rec.timesBeatenByV += 1;
      rec.hate = RNRules.HateAfterDefeat(rec.hate);
      let oldRank = rec.rank;
      rec.rank = RNRules.RankAfterSurviving(rec.rank);
      rec.state = RNState.Waiting();
      rec.returnAt = now + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
      let chromed = rec.rank > oldRank && this.Rechrome(rec);
      RNLog("nemesis beaten " + rec.Describe());
      RNNotify(npc.GetGame(), rec.Nick() + " is down, not out. Now " + RNRules.Title(rec.rank)
        + (chromed ? ", and getting new chrome." : "."));
    } else {
      let roll = RandRange(0, 100);
      let need = byV ? RNRules.CheatDeathPercent(rec.rank, rec.scars) : 0;
      RNLog("nemesis killed (byV=" + ToString(byV) + "): cheat-death roll " + ToString(roll) + " < " + ToString(need) + "?");
      if roll < need {
        rec.scars += 1;
        rec.hate = RNRules.HateAfterCheatDeath(rec.hate);
        let oldRank = rec.rank;
        rec.rank = RNRules.RankAfterSurviving(rec.rank);
        rec.state = RNState.Waiting();
        rec.returnAt = now + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
        if rec.rank > oldRank {
          this.Rechrome(rec);
        }
        RNLog("nemesis cheated death " + rec.Describe());
      } else {
        rec.alive = false;
        rec.state = RNState.Dead();
        RNLog("nemesis dead " + rec.Describe());
        RNNotify(npc.GetGame(), rec.Name() + " is dead.");
      }
    }
    if killed {
      core.UnlinkEntity(npc.GetEntityID());
    }
    // A beaten nemesis stays linked while he lies there, so finishing him off counts as killing him.
    if wasHunting {
      this.EndHunt(false);
    }
  }

  // Promotion: swap him to a tougher Claws record for his new rank, same body type. His name stays; his look
  // changes (the old appearance belongs to the old record), and the new look is kept from his next spawn on.
  private func Rechrome(rec: ref<NemesisRecord>) -> Bool {
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(rec.recordID));
    let options = RNRules.ChromeForRank(rec.rank, female);
    let valid: array<TweakDBID>;
    for id in options {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(valid, id);
      } else {
        RNLog("chrome: record missing in this game version: " + TDBID.ToStringDEBUG(id));
      }
    }
    if ArraySize(valid) == 0 {
      return false;
    }
    let pick = valid[RandRange(0, ArraySize(valid))];
    RNLog("chrome: " + rec.Name() + " " + TDBID.ToStringDEBUG(rec.recordID) + " -> " + TDBID.ToStringDEBUG(pick));
    rec.recordID = pick;
    rec.appearance = n"";
    return true;
  }

  // ---- the hunt ----

  public func Tick() -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    let core = RealNRAGESystem.Get(game);
    if IsDefined(player) && IsDefined(core) {
      this.TickHunt(core, player);
    }
    this.ScheduleTick();
  }

  private func TickHunt(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>) -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    let vPos = player.GetWorldPosition();

    if this.m_huntRecId != 0 {
      let rec = core.FindRecord(this.m_huntRecId);
      let gone = !des.IsSpawned(this.m_huntNemesisId) && !des.IsSpawning(this.m_huntNemesisId);
      let far = false;
      let him = des.GetEntity(this.m_huntNemesisId) as GameObject;
      if IsDefined(him) {
        far = Vector4.Distance(vPos, him.GetWorldPosition()) > 250.0;
      }
      if !IsDefined(rec) || gone || far {
        if IsDefined(rec) && rec.alive {
          rec.state = RNState.Waiting();
          rec.returnAt = core.Now() + 2.0 * RNRules.Hour();
          RNLog("hunt lost V: " + rec.Describe());
        }
        this.EndHunt(true);
      }
      return;
    }

    if this.m_hasLeftovers && Vector4.Distance(vPos, this.m_leftoverAt) > 120.0 {
      des.DeleteTagged(n"RealNRAGE.Hunt");
      this.m_hasLeftovers = false;
      RNLog("cleaned up hunt leftovers");
    }

    if player.IsInCombat() || VehicleComponent.IsMountedToVehicle(this.GetGameInstance(), player) {
      return;
    }
    let due = this.NextDue(core);
    if IsDefined(due) {
      this.StartHunt(core, player, due);
    }
  }

  // The waiting nemesis whose time has come and who hates V most.
  private func NextDue(core: ref<RealNRAGESystem>) -> ref<NemesisRecord> {
    let now = core.Now();
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.state == RNState.Waiting() && rec.returnAt <= now {
        if !IsDefined(best) || rec.hate > best.hate {
          best = rec;
        }
      }
    }
    return best;
  }

  // Dev key: bring the next nemesis now, whatever the clock says.
  public func HuntNow() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.state == RNState.Waiting() {
        if !IsDefined(best) || rec.hate > best.hate {
          best = rec;
        }
      }
    }
    if !IsDefined(best) {
      RNLog("hunt now: no waiting nemesis");
      RNNotify(this.GetGameInstance(), "RealNRAGE: no nemesis is waiting");
      return;
    }
    best.returnAt = 0.0;
    this.EnsureTicking();
    if this.m_huntRecId != 0 {
      RNNotify(this.GetGameInstance(), best.Nick() + " is next, once the current hunt is over.");
    }
    RNLog("hunt now: " + best.Describe() + " is due (hunts start out of combat and on foot)");
  }

  // Dev key: promote the angriest waiting nemesis one rank (with new chrome), to test ranks without five fights.
  public func PromoteNext() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.state == RNState.Waiting() {
        if !IsDefined(best) || rec.hate > best.hate {
          best = rec;
        }
      }
    }
    if !IsDefined(best) {
      RNNotify(this.GetGameInstance(), "RealNRAGE: no nemesis is waiting");
      return;
    }
    let oldRank = best.rank;
    best.rank = RNRules.RankAfterSurviving(best.rank);
    if best.rank > oldRank {
      this.Rechrome(best);
    }
    RNLog("promote (dev): " + best.Describe());
    RNNotify(this.GetGameInstance(), best.Nick() + " is now " + RNRules.Title(best.rank) + ".");
  }

  private func StartHunt(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, rec: ref<NemesisRecord>) -> Void {
    let spot: Vector4;
    if !this.FindSpot(player, spot) {
      RNLog("hunt: no spot on the navmesh behind V, will try again");
      return;
    }
    // Nemeses promoted before chrome existed (or whose record vanished) catch up here.
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(rec.recordID));
    let tier = RNRules.ChromeForRank(rec.rank, female);
    if rec.rank >= 2 && !ArrayContains(tier, rec.recordID) {
      this.Rechrome(rec);
    }
    let des = GameInstance.GetDynamicEntitySystem();
    let spec = new DynamicEntitySpec();
    spec.recordID = rec.recordID;
    if NotEquals(rec.appearance, n"") {
      spec.appearanceName = rec.appearance;
    }
    spec.position = spot;
    spec.orientation = player.GetWorldOrientation();
    spec.persistState = false;
    spec.persistSpawn = false;
    spec.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Nemesis"];
    this.m_huntNemesisId = des.CreateEntity(spec);
    ArrayClear(this.m_huntIds);
    ArrayPush(this.m_huntIds, this.m_huntNemesisId);
    core.LinkEntity(this.m_huntNemesisId, rec.id);

    let backup = RNRules.BackupCount(rec.rank);
    let i = 0;
    while i < backup {
      let b = new DynamicEntitySpec();
      b.recordID = i % 2 == 0 ? t"Character.lch_tyger_claws_biker1_melee1_baseball_ma" : t"Character.lch_tyger_claws_biker1_melee1_tireiron_ma";
      b.position = spot;
      b.position.X += RandRangeF(-3.0, 3.0);
      b.position.Y += RandRangeF(-3.0, 3.0);
      b.orientation = spec.orientation;
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup"];
      ArrayPush(this.m_huntIds, des.CreateEntity(b));
      i += 1;
    }

    this.m_huntRecId = rec.id;
    rec.state = RNState.Hunting();
    RNLog("hunt started: " + rec.Describe() + " with " + ToString(backup) + " backup");
    let line = rec.scars > 0 && rec.timesBeatenByV == 0
      ? rec.Nick() + " survived. And the Tyger Claws want you dead."
      : RNRules.Title(rec.rank) + " " + rec.Name() + " is hunting you.";
    RNNotify(this.GetGameInstance(), line);
  }

  // About 30 m behind V, on the human navmesh, so nobody spawns inside a wall.
  private func FindSpot(player: ref<PlayerPuppet>, out spot: Vector4) -> Bool {
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let pos = player.GetWorldPosition();
    let fwd = player.GetWorldForward();
    let tries: array<Float> = [30.0, 22.0, 15.0];
    for d in tries {
      let c = pos;
      c.X -= fwd.X * d;
      c.Y -= fwd.Y * d;
      let r = nav.FindPointInSphereOnlyHumanNavmesh(c, 6.0, NavGenAgentSize.Human, false);
      if Equals(r.status, worldNavigationRequestStatus.OK) {
        spot = r.point;
        return true;
      }
    }
    return false;
  }

  private func EndHunt(despawnNow: Bool) -> Void {
    if despawnNow {
      GameInstance.GetDynamicEntitySystem().DeleteTagged(n"RealNRAGE.Hunt");
      this.m_hasLeftovers = false;
    } else {
      // Leave the bodies where they fell; clean up once V walks away.
      let player = GetPlayer(this.GetGameInstance());
      if IsDefined(player) {
        this.m_leftoverAt = player.GetWorldPosition();
        this.m_hasLeftovers = true;
      }
    }
    this.m_huntRecId = 0;
    ArrayClear(this.m_huntIds);
  }

  private cb func OnHuntAttached(event: ref<EntityLifecycleEvent>) {
    let npc = event.GetEntity() as ScriptedPuppet;
    if !IsDefined(npc) {
      return;
    }
    let game = npc.GetGame();
    let player = GetPlayer(game);
    let core = RealNRAGESystem.Get(game);
    // Entity/Attached fires again whenever he streams back in (seen 27 times in one hunt): set him up once only,
    // or the stat modifiers stack.
    if !this.FirstAttach(npc.GetEntityID()) {
      return;
    }
    let rec = core.RecordForEntity(npc.GetEntityID());
    if IsDefined(rec) {
      if Equals(rec.appearance, n"") {
        rec.appearance = npc.GetCurrentAppearanceName();
      }
      let stats = GameInstance.GetStatsSystem(game);
      let id = Cast<StatsObjectID>(npc.GetEntityID());
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, RNRules.HealthMultiplier(rec.rank)));
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.PowerLevel, gameStatModifierType.Additive, RNRules.LevelBonus(rec.rank)));
      RNLog("hunter attached: " + rec.Describe());
    }
    if IsDefined(player) {
      npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
      TargetTrackingExtension.InjectThreat(npc, player);
    }
  }
}

public class NemesisTick extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.Tick();
    }
  }
}

public class NemesisKnockoutCheck extends DelayCallback {
  public let director: wref<NemesisDirector>;
  public let npc: wref<ScriptedPuppet>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.ConfirmKnockout(this.npc);
    }
  }
}
