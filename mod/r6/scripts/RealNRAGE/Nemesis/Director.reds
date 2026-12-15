module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// The nemesis loop, for every gang in RNRules.NemesisFactions():
//   V puts a ganger down without killing him  -> he becomes a named nemesis and swears revenge;
//   V kills a ganger                          -> small chance he lived anyway and becomes a nemesis;
//   after some game hours                     -> he comes hunting V, with backup, stronger each time;
//   V beats him again                         -> promoted, hates V more, comes back sooner;
//   V kills him                               -> he may cheat death again (less likely each time), else he's gone.
// Every gang has a full hierarchy from the start (a pyramid, RNRules.Seats). Surviving V earns a step up only if a
// seat above is empty; when a member dies, the best of the rank below takes his seat, and so on down the ladder.
public class NemesisDirector extends ScriptableSystem {
  // The hunt in progress (not saved: spawns never survive a reload, see RealNRAGESystem.OnRestored).
  private let m_huntRecId: Int32;
  private let m_huntNemesisId: EntityID;
  private let m_huntIds: array<EntityID>;
  // Where each member of the hunt being spawned was put (LogHuntSpawn), beside m_huntIds while SpawnHunt runs.
  private let m_huntSpawnAt: array<Vector4>;
  // The hunt in the world now is one V went to (a tracked lead's camp, a hostage rescue), not one the gang sent.
  private let m_huntVChose: Bool;
  // Bodies left from hunts the gang sent, until they are cleaned up (harm to them keeps the lay-low wait).
  private let m_gangMoveIds: array<EntityID>;
  // Where the last hunt ended, so its leftovers are cleaned up once V has moved on.
  private let m_leftoverAt: Vector4;
  private let m_hasLeftovers: Bool;
  // The entities left lying there (deleted one by one, so a newer hunt's entities are never caught up in it).
  private let m_leftoverIds: array<EntityID>;
  // Crew members out in the world now (record id and entity), so one is never spawned twice (play test 23:47: a crew
  // member still standing from one hunt was spawned again for the next).
  private let m_crewRecIds: array<Int32>;
  private let m_crewEntIds: array<EntityID>;

  private let m_tickRunning: Bool;
  // Hunt entities already set up (buffs, hostility).
  private let m_setUp: array<EntityID>;
  // Dev key: the next hunter fights as a boss whatever his rank (not saved).
  private let m_bossTest: Bool;
  private let m_bossTestIdx: Int32;
  // Dev key: 0 the head's own sex, 1 male, 2 female (the boss record of that sex is used for the test).
  private let m_bossTestSex: Int32;
  // Dev key choice for the cycling boss test (same values), kept between presses.
  private let m_bossTestPick: Int32;
  // Dev key: which two signature moves the next boss fights use (index into RNSignature dev pairs; 0 = his own roll).
  private let m_bossTestMoves: Int32;
  // The boss fight in progress (Nemesis/BossFight.reds), and whether its tick is scheduled.
  private let m_bossFight: ref<RNBossFight>;
  // The boss health bar on screen and its title-and-name text, so a phase can add its move (Hooks/BossBarNameHook.reds).
  private let m_bossBar: wref<BossHealthBarGameController>;
  private let m_bossBarBase: String;
  // The shard on a dead boss's body (Core/BossRewards.reds), until V takes it or it is too late. Not saved.
  private let m_shardRec: Int32;
  private let m_shardGang: CName;
  private let m_shardAt: Vector4;
  private let m_shardUntil: Float;
  private let m_bossTick: Bool;
  // Phase 2. The hunt in progress is a tracked lead (V hunts him): no hostility until V starts it, a map pin.
  private let m_huntIsTarget: Bool;
  private let m_pin: NewMappinID;
  private let m_pinTarget: Bool;
  // Game-spawned gangers already toughened for their faction's heat stage (entity hashes).
  private let m_toughened: array<Uint32>;
  // The nemesis an informant already warned V about (he comes next tick after that).
  private let m_warnedRecId: Int32;
  // Gangers already questioned (entity hashes), so each talks once.
  private let m_talked: array<Uint32>;
  // Gangers who refused to talk (entity hashes): they won't be asked again, but V can still jack in (owner 14:36).
  private let m_refused: array<Uint32>;
  private let m_refusedFear: array<Float>;
  // Downed gangers V has already asked to join (one offer each, the owner 20:19).
  private let m_recruitTried: array<Uint32>;
  // Phase 3 hideouts. Gangers whose spot was already looked at (entity hashes).
  private let m_learned: array<Uint32>;
  // The map pin on the tracked lead's hideout, and whose it is (not saved: made again after a load).
  private let m_leadPin: NewMappinID;
  private let m_leadPinRec: Int32;
  private let m_leadPinHideout: Int32;
  // Arrival at a tracked lead's hideout (CampPoll, once a real second): since when V has been in range with the spot
  // in view, and the last reason logged for waiting.
  private let m_campWaitSince: Float;
  private let m_campPollAt: Float;
  private let m_campLogAt: Float;
  private let m_campWhy: String;
  // A hostage rescue V is near but that cannot be placed yet: since when, and the last reason logged.
  private let m_rescueWaitSince: Float;
  private let m_rescueLogAt: Float;
  private let m_rescueWhy: String;
  // The hideout the hostage pin points at, so the pin follows if the captor moves.
  private let m_rescuePinHideout: Int32;
  // The hideout pin now sits on the lead in their camp (moved, not replaced, so V's GPS tracking carries over).
  private let m_leadPinMoved: Bool;
  // Heat from ordinary kills, per gang, capped per real minute (not saved).
  private let m_okGang: array<CName>;
  private let m_okAt: array<Float>;
  private let m_okPts: array<Int32>;
  // Enemy cooling this real minute, per gang that cooled (RNHeatRules.EnemyCoolCap).
  private let m_ecGang: array<CName>;
  private let m_ecAt: array<Float>;
  private let m_ecPts: array<Int32>;
  // The last hunt gate logged, so each reason is one line, not one per tick.
  private let m_huntWhy: String;
  // Real time the hunt-now key was pressed, until a hunt starts: the tick's quiet holds are then logged (test row 47).
  private let m_streetHoldLogged: Bool;
  // Boss hunts (CallBosses): next check (real time), and the last logged answer per gang.
  private let m_bossCheckAt: Float;
  private let m_bossGangs: array<CName>;
  private let m_bossWhy: array<String>;
  private let m_huntNowAt: Float;
  private let m_huntNowSkip: String;
  // The member the hunt-now key chose: the tick sends him, not the next in line (test run 00:52).
  private let m_huntNowRecId: Int32;
  // Gangs V has left alone for the lay-low wait, as last logged (not saved).
  private let m_quietGangs: array<CName>;
  // Records V has hit this session while they were revealed (heat for the first hit only).
  private let m_hurtRevealed: array<Int32>;
  // A street group out now (owner, 13:59): ordinary gangers hanging out with named members up to the heat colour.
  private let m_hasStreet: Bool;
  private let m_streetIds: array<EntityID>;
  // Rivals who turned up to fight the street group (owner 17:08): plain gangers, cleaned up with the group.
  private let m_clashIds: array<EntityID>;
  // Phase 5: the street group's faction and its clash foe; when both go to war bands (data: relations.yaml) the game's own AI fights.
  private let m_streetFaction: CName;
  private let m_clashFoe: CName;
  private let m_clashWar: Bool;
  private let m_warDone: array<EntityID>;
  // Phase 5 driving test (dev key): one vehicle, its gangers, and the step it is on. Not saved.
  private let m_heldLogAt: Float;
  private let m_lastPlace: String;
  private let m_driveCar: EntityID;
  private let m_driveMen: array<EntityID>;
  private let m_driveStage: Int32;
  private let m_driveAt: Float;
  private let m_driveDest: Vector4;
  private let m_streetRecIds: array<Int32>;
  private let m_streetAt: Vector4;
  private let m_nextStreetAt: Float;
  // Vehicles that bring people (Nemesis/Arrive.reds).
  private let m_arrivals: array<ref<RNArrival>>;
  private let m_arrTick: Bool;
  private let m_cullIds: array<EntityID>;
  private let m_cullAt: Float;
  private let m_nextTrafficAt: Float;
  private let m_seenVehicles: array<TweakDBID>;
  // Controlled events (owner 20:15): after V leaves a safe place nothing starts for a short random while, and once any
  // event has started the next one waits a few minutes, so waiting events never all fire together.
  private let m_streetSince: Float;
  // Hunts: after one starts, a cooldown in game time, then a random moment within a real-time window (owner 17:06).
  private let m_huntCooldownUntil: Float;
  private let m_huntFireAt: Float;
  // Real time before which nothing is sent after V: V was in a dialogue, scene or shop until 30 s earlier (owner 20:33).
  private let m_calmAt: Float;
  private let m_loadWaited: Bool;
  private let m_safeSince: Float;
  private let m_loadAt: Float;
  private let m_wasSafe: Bool;
  private let m_calmUntil: Float;
  private let m_nextEventAt: Float;
  // The street group watching V (owner 15:14): turned toward V, how long V has crowded them, gone hostile.
  private let m_streetNoticed: Bool;
  private let m_streetHostile: Bool;
  private let m_streetWatching: Bool;
  private let m_streetTurnAt: Float;
  // Where each street entity stands (same order as m_streetIds), to turn back to the group when V leaves.
  private let m_streetSpots: array<Vector4>;
  private let m_looks: ref<RNLooks>;
  // Street life (Nemesis/StreetLife.reds): idles, a hostage's pose, giving up. Not saved.
  private let m_life: ref<RNStreetLife>;
  // The hideout the tracked lead in the world now was placed at (0 if none).
  private let m_campHideout: Int32;
  // Full heat: other ranked members out with the current hunt (a contract hit squad, a hostage's guards).
  private let m_squadRecIds: array<Int32>;
  // A crew member held hostage: the pin on where they are held, and the rescue under way (crew record id).
  private let m_rescuePin: NewMappinID;
  private let m_rescuePinRec: Int32;
  // Bodies V left without making sure (record ids) whose check is running now; a save/load drops them and the
  // roll is made on the next tick instead (NemesisRecord.Pending).
  private let m_checking: array<Int32>;
  // Named nemeses who already tried to run in this fight (record ids; cleared when the hunt ends).
  private let m_escapeTried: array<Int32>;
  // Dev key: the next survival roll and the next escape roll succeed (not saved).
  private let m_devLucky: Bool;
  private let m_devRun: Bool;
  // The Question / Jack in choices over a downed ganger (Nemesis/Downed.reds).
  private let m_downed: ref<RNDownedPrompt>;
  private let m_talkPrompt: ref<RNTalkPrompt>;
  private let m_promptPolling: Bool;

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

  public static func TickSeconds() -> Float { return 10.0; }

  // Our pins on a tracked lead (the hideout pin, or the pin on them once they are there): drawn cyan, like the lead
  // on CONTACTS (Hooks/LeadPinColorHook.reds).
  // Play test log: which of the game's mappin widgets draw the lead pin (map, minimap, world), once each per pin.
  private let m_pinDrawnLogged: array<CName>;

  // The map's own widget for the lead pin while the map is open, and whether this pin has been tracked for GPS yet
  // (Hooks/LeadPinTrackHook.reds): tracking needs the map's controller, so it happens when the map opens.
  private let m_pinCtrl: wref<BaseWorldMapMappinController>;
  private let m_pinTracked: Bool;
  public func NotePinCtrl(c: wref<BaseWorldMapMappinController>) -> Void { this.m_pinCtrl = c; }
  public func PinCtrl() -> wref<BaseWorldMapMappinController> { return this.m_pinCtrl; }
  public func PinTracked() -> Bool { return this.m_pinTracked; }
  public func NotePinTracked(done: Bool) -> Void { this.m_pinTracked = done; }

  public func NotePinDrawn(where: CName) -> Void {
    if !ArrayContains(this.m_pinDrawnLogged, where) {
      ArrayPush(this.m_pinDrawnLogged, where);
      RNLog("lead pin drawn by " + NameToString(where));
    }
  }

  // The lead pin's map tooltip text (owner 16:42): "LEAD", then who it is for.
  public func LeadPinTitle() -> String {
    let rec = RealNRAGESystem.Get(this.GetGameInstance()).FindRecord(this.m_leadPinRec);
    return IsDefined(rec) ? "Lead: " + rec.Name() : "Lead";
  }
  public func LeadPinDetail() -> String {
    let rec = RealNRAGESystem.Get(this.GetGameInstance()).FindRecord(this.m_leadPinRec);
    return IsDefined(rec) ? RNRules.Title(rec.gang, rec.rank) + RNRules.FactionOf(rec.gang) + ". Hideout." : "";
  }

  public func IsLeadPin(id: NewMappinID) -> Bool {
    if id.value == 0ul {
      return false;
    }
    return id.value == this.m_leadPin.value || (this.m_pinTarget && id.value == this.m_pin.value);
  }

  // Vendor talk (Nemesis/Talk.reds), for the hooks that put it in a vendor's own choices.
  public func TalkPrompt() -> ref<RNTalkPrompt> {
    return this.m_talkPrompt;
  }

  public func OnAttach() -> Void {
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnHuntAttached")
      .AddTarget(DynamicEntityTarget.Tag(n"RealNRAGE.Hunt"));
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnHuntAttached")
      .AddTarget(DynamicEntityTarget.Tag(n"RealNRAGE.Street"));
    // Which vehicles the game puts in civilian traffic (logged once per record: the census for keeping gang-specific
    // vehicles away from civilians, the owner 14:46).
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnVehicleAttached")
      .AddTarget(EntityTarget.Type(n"vehicleCarBaseObject"));
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnVehicleAttached")
      .AddTarget(EntityTarget.Type(n"vehicleBikeBaseObject"));
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnNpcAttached")
      .AddTarget(EntityTarget.Type(n"NPCPuppet"));
  }

  private cb func OnVehicleAttached(event: ref<EntityLifecycleEvent>) {
    let v = event.GetEntity() as VehicleObject;
    if !IsDefined(v) || GameInstance.GetDynamicEntitySystem().IsManaged(v.GetEntityID()) {
      return;
    }
    let id = v.GetRecordID();
    if ArraySize(this.m_seenVehicles) < 120 && !ArrayContains(this.m_seenVehicles, id) {
      ArrayPush(this.m_seenVehicles, id);
      // The vehicle record's own affiliation says who it is liveried for (gang cars in civilian traffic, the owner 14:46).
      let vrec = TweakDBInterface.GetVehicleRecord(id);
      let affil = IsDefined(vrec) && IsDefined(vrec.Affiliation()) ? NameToString(vrec.Affiliation().EnumName()) : "?";
      RNLog("traffic census: " + TDBID.ToStringDEBUG(id) + " affiliation " + affil + (v.IsPlayerVehicle() ? " (V's)" : ""));
    }
    this.CleanLivery(v, id);
  }

  // Catch-all for liveried cars the record tweak missed (owner 13:52: a red Mizutani Shion with the Tyger tiger on the
  // door, driven by a civilian). The game's vehicle records carry no appearance of their own (the flat reads "None"):
  // the car picks one at random from its model's list, gang liveries included, so changing the record changes nothing.
  // So: every plain-looking appearance the game spawns is remembered by model ("mizutani_shion__" from
  // "mizutani_shion__basic_suburban_07"), and a car that comes with a gang appearance for the same model is switched to
  // one of them. A model with no plain one seen yet is left (and logged). Never switched to an empty appearance
  // (the first version did that and made bikes disappear under their riders, 15:00 play test).
  private let m_livCheck: array<String>;
  private let m_plainKeys: array<String>;
  private let m_plainApps: array<CName>;

  private func AppearanceIsGang(app: String) -> Bool {
    let l = StrLower(app);
    return StrContains(l, "tyger") || StrContains(l, "maelstrom") || StrContains(l, "6th") || StrContains(l, "sixth") || StrContains(l, "valentino")
      || StrContains(l, "arasaka") || StrContains(l, "militech") || StrContains(l, "voodoo") || StrContains(l, "animals") || StrContains(l, "wraith")
      || StrContains(l, "scavenger") || StrContains(l, "barghest") || StrContains(l, "_mox") || StrContains(l, "nomad_");
  }

  private func CleanLivery(v: ref<VehicleObject>, id: TweakDBID) -> Void {
    if v.IsPlayerVehicle() || TweakDBInterface.GetInt(t"RealNRAGE.Traffic.CleanGangLivery", 1) == 0 {
      return;
    }
    let name = TDBID.ToStringDEBUG(id);
    if StrBeginsWith(name, "RealNRAGE.") {
      return;
    }
    let appearance = NameToString(v.GetCurrentAppearanceName());
    if Equals(appearance, "") || Equals(appearance, "None") || !StrContains(appearance, "basic") {
      return;
    }
    let key = StrBeforeFirst(appearance, "basic");
    let at: Int32;
    let nameGang = NotEquals(RNTrafficRules.GangToken(name, at), "");
    if !this.AppearanceIsGang(appearance) {
      // A plain look: remember it for its model (and for no record-name gang word, so a "_mox" record's plain look counts too).
      if !ArrayContains(this.m_plainApps, v.GetCurrentAppearanceName()) && ArraySize(this.m_plainApps) < 300 {
        ArrayPush(this.m_plainKeys, key);
        ArrayPush(this.m_plainApps, v.GetCurrentAppearanceName());
      }
      return;
    }
    let pool: array<CName>;
    let i = 0;
    while i < ArraySize(this.m_plainApps) {
      if Equals(this.m_plainKeys[i], key) {
        ArrayPush(pool, this.m_plainApps[i]);
      }
      i += 1;
    }
    let tag = name + "|" + appearance;
    if !ArrayContains(this.m_livCheck, tag) && ArraySize(this.m_livCheck) < 120 {
      ArrayPush(this.m_livCheck, tag);
      RNLog("livery check: " + name + " appearance " + appearance + "; plain looks known for " + key + ": " + ToString(ArraySize(pool))
        + (ArraySize(pool) == 0 ? " (left as it is)" : " (switching)") + (nameGang ? "" : " [record name has no gang word]"));
    }
    if ArraySize(pool) > 0 {
      v.ScheduleAppearanceChange(pool[RandRange(0, ArraySize(pool))]);
    }
  }

  // Every NPC the game spawns: a ganger of a faction gets tougher with its heat stage (RNStreetRules), once.
  private cb func OnNpcAttached(event: ref<EntityLifecycleEvent>) {
    let npc = event.GetEntity() as NPCPuppet;
    if !IsDefined(npc) || GameInstance.GetDynamicEntitySystem().IsManaged(npc.GetEntityID()) {
      return;
    }
    let rec = TweakDBInterface.GetCharacterRecord(npc.GetRecordID());
    if !IsDefined(rec) || !IsDefined(rec.Affiliation()) {
      return;
    }
    let gang = rec.Affiliation().EnumName();
    if !RNRules.IsNemesisFaction(gang) {
      return;
    }
    let street = RNStreetSystem.Get(npc.GetGame());
    let hash = EntityID.GetHash(npc.GetEntityID());
    // Where the game puts a faction's people is its turf: remember the spot as one of its hideouts.
    if !ArrayContains(this.m_learned, hash) {
      ArrayPush(this.m_learned, hash);
      if ArraySize(this.m_learned) > 200 {
        ArrayErase(this.m_learned, 0);
      }
      let turf = RNTurfSystem.Get(npc.GetGame());
      let core = RealNRAGESystem.Get(npc.GetGame());
      // Not while a save is still loading: the district isn't known yet and the gangers around V's load spot would
      // all become "hideouts in Night City" right where V stands (play test 14:38).
      if IsDefined(turf) && IsDefined(street) && IsDefined(core) && TDBID.IsValid(street.CurrentDistrict()) && !this.HideoutInTower(npc.GetWorldPosition()) {
        turf.Learn(gang, npc.GetWorldPosition(), street.CurrentDistrict(), core.Now());
      }
    }
    // A contract on V: on their own turf their people attack on sight (never quest characters).
    if IsDefined(street) && street.HasContract(gang) && !npc.IsQuest() && Equals(street.ContractTurfHere(), gang) {
      let player = GetPlayer(npc.GetGame());
      if IsDefined(player) {
        npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
      }
    }
    let stage = IsDefined(street) ? street.FactionStage(gang) : 1;
    if stage <= 1 {
      return;
    }
    if ArrayContains(this.m_toughened, hash) {
      return;
    }
    ArrayPush(this.m_toughened, hash);
    if ArraySize(this.m_toughened) > 400 {
      ArrayErase(this.m_toughened, 0);
    }
    let stats = GameInstance.GetStatsSystem(npc.GetGame());
    let id = Cast<StatsObjectID>(npc.GetEntityID());
    stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, RNStreetRules.GangerHealthMultiplier(stage)));
    stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.PowerLevel, gameStatModifierType.Additive, RNStreetRules.GangerLevelBonus(stage)));
  }

  // Called from the death/defeat hooks and from the first tick; safe to call more than once.
  public func EnsureTicking() -> Void {
    if this.m_tickRunning {
      return;
    }
    this.m_tickRunning = true;
    this.ScheduleTick();
  }

  // The downed-ganger and vendor talk prompts share one 4 Hz poll and one look-at query (they each ran their own).
  private func StartPromptPoll() -> Void {
    if this.m_promptPolling {
      return;
    }
    this.m_promptPolling = true;
    let cb = new RNPromptPoll();
    cb.director = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, 0.25, false);
  }

  public func PollPrompts() -> Void {
    this.m_promptPolling = false;
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    let look: ref<GameObject>;
    if IsDefined(player) {
      look = GameInstance.GetTargetingSystem(game).GetLookAtObject(player, false, false);
    }
    if IsDefined(this.m_downed) {
      this.m_downed.Poll(look);
    }
    if IsDefined(this.m_talkPrompt) {
      this.m_talkPrompt.Poll(look);
    }
    this.CampPoll();
    this.StartPromptPoll();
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
    if byV && killed && (!IsDefined(rec) || (!rec.crew && !rec.IsSpike())) {
      // Living City (LC1b): the district notices what V does there.
      let lcRep = RNLivingCity.Get(npc.GetGame());
      let victimGang = IsDefined(rec) ? rec.gang : TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
      if IsDefined(lcRep) && (RNRules.IsNemesisFaction(victimGang) || npc.IsCharacterCivilian()) {
        lcRep.NoteDowned(IsDefined(rec), !RNRules.IsNemesisFaction(victimGang));
      }
    }
    if byV && (!IsDefined(rec) || (!rec.crew && !rec.IsSpike())) {
      let downed = IsDefined(rec) ? rec.gang : TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
      if RNRules.IsNemesisFaction(downed) {
        this.WorkedFor(core, downed, killed, IsDefined(rec) ? rec.id : 0);
      }
    }

    if IsDefined(rec) && !rec.IsSpike() {
      this.OnNemesisDown(core, npc, rec, killed, byV);
      return;
    }
    if IsDefined(rec) {
      return; // Developer-spawned test records are not part of the game.
    }
    if !byV {
      return;
    }
    let gang = TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    if !RNRules.IsNemesisFaction(gang) {
      return;
    }
    if killed {
      this.OrdinaryKillHeat(npc, gang);
    }
    if core.LivingNemeses() >= RNRules.MaxLivingNemeses() {
      return;
    }
    if killed {
      let roll = RandRange(0, 100);
      let need = RNRules.CheatDeathPercent(0, 0);
      RNLog(NameToString(gang) + " ganger killed by V: cheat-death roll " + ToString(roll) + " < " + ToString(need) + "?");
      if roll >= need {
        return;
      }
    }
    if killed {
      this.Promote(core, npc, gang, true);
      return;
    }
    // "Defeated" also fires as a ganger goes down on his way to dying. Wait a moment: if he's still alive then,
    // he was knocked out; if he died, his death event has already been handled as a kill.
    let check = new NemesisKnockoutCheck();
    check.director = this;
    check.npc = npc;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(check, 3.0, false);
  }

  // A gang member dies at the hands of another gang's member where V can see (owner 17:08): the two factions sour,
  // it goes into the WORLD feed, and a member of the winning side may become a lead.
  private let m_brawlHourAt: Float;
  private let m_brawlCount: Int32;

  private func GangOfNpc(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>) -> CName {
    let rec = core.RecordForEntity(npc.GetEntityID());
    if IsDefined(rec) {
      return rec.gang;
    }
    return TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
  }

  public func OnWitnessedDeath(npc: ref<ScriptedPuppet>, by: wref<GameObject>) -> Void {
    let killer = by as ScriptedPuppet;
    if !IsDefined(npc) || !IsDefined(killer) || killer.IsPlayer() || npc.IsPlayer() {
      return;
    }
    let player = GetPlayer(npc.GetGame());
    if !IsDefined(player) || Vector4.Distance(player.GetWorldPosition(), npc.GetWorldPosition()) > RNStreetRules.BrawlSeenDistance() {
      return;
    }
    let core = RealNRAGESystem.Get(npc.GetGame());
    if !IsDefined(core) || core.WasHitByV(npc.GetEntityID()) {
      return;
    }
    let loser = this.GangOfNpc(core, npc);
    let winner = this.GangOfNpc(core, killer);
    if Equals(loser, winner) || !RNRules.IsNemesisFaction(loser) || !RNRules.IsNemesisFaction(winner) {
      return;
    }
    let now = core.Now();
    if now - this.m_brawlHourAt >= RNRules.Hour() {
      this.m_brawlHourAt = now;
      this.m_brawlCount = 0;
    }
    if this.m_brawlCount >= RNStreetRules.BrawlsPerHour() * RNLivingCity.Get(npc.GetGame()).NightPercent() / 100 {
      return;
    }
    this.m_brawlCount += 1;
    RNWorldSim.OnFeud(RNTurfSystem.Get(npc.GetGame()), winner, loser, true);
    let street = RNStreetSystem.Get(npc.GetGame());
    // A member of the winning side who may be named as a lead: within what the heat lets out, not already known.
    let lead: ref<NemesisRecord>;
    if RandRange(0, 100) < RNStreetRules.BrawlLeadPercent() {
      let cap = RNStreetRules.LeadRankCap(street.FactionStage(winner));
      let pool: array<ref<NemesisRecord>>;
      for r in core.Records() {
        if r.ServesIn(winner) && r.rank >= 1 && r.rank <= cap && !r.exposed && r.state != RNState.Hunting() {
          ArrayPush(pool, r);
        }
      }
      if ArraySize(pool) > 0 {
        lead = pool[RandRange(0, ArraySize(pool))];
      }
    }
    if IsDefined(lead) {
      lead.exposed = true;
      RNSignature.LearnFromLead(lead);
      if !TDBID.IsValid(lead.district) {
        lead.district = street.CurrentDistrict();
      }
      this.HideoutNear(core, lead, player.GetWorldPosition());
    }
    core.AddEvent(RNEventKind.Brawl(), winner, loser, IsDefined(lead) ? lead.id : 0, 0, 0, IsDefined(lead) ? 1 : 0);
    RNLog("brawl seen: " + NameToString(winner) + " beat " + NameToString(loser) + (IsDefined(lead) ? ", lead " + lead.Name() : ""));
    if IsDefined(lead) {
      let where = this.HideoutText(lead);
      RNNotifyGang(npc.GetGame(), winner, "V saw the " + RNRules.FactionName(winner) + " beat the " + RNRules.FactionName(loser) + ". "
        + RNRules.Title(winner, lead.rank) + " " + lead.Name() + " runs that crew" + (NotEquals(where, "") ? " and holes up at " + where : "")
        + ". Track them from CONTACTS.");
    } else if this.m_brawlCount == 1 {
      RNNotify(npc.GetGame(), RNRules.FactionName(winner) + " and " + RNRules.FactionName(loser) + ":\nAt each other's throats.");
    }
    this.NcpdBrawl(core, npc, killer, winner, loser);
  }

  // ---- NCPD at a street brawl (owner 13:07, 2026-12-08) ----
  // After a brawl V sees, where neither gang pays NCPD and the district is not one they ignore, a patrol car is
  // sent from out of sight after a short delay (a few percent of brawls, with a cooldown). Script: the spawn,
  // the drive and the clean-up use the arrival machinery gang cars use (mode 4). Data: relations.yaml's RN_Cops band
  // is hostile to the war bands, so the officers and the brawlers' survivors fight; V is not part of it.
  private let m_copAt: Float;
  private let m_copNextAt: Float;
  private let m_copGangW: CName;
  private let m_copGangL: CName;
  private let m_copPos: Vector4;
  private let m_copTarget: EntityID;
  private let m_copRiders: array<EntityID>;
  private let m_copCar: EntityID;
  private let m_copSentAt: Float;
  private let m_copLeaving: Bool;
  private let m_copDriven: Bool;
  private let m_copArrest: Bool;
  private let m_copArrestAt: Float;
  private let m_copArr: ref<RNArrival>;

  private func NcpdBrawl(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, killer: ref<ScriptedPuppet>, winner: CName, loser: CName) -> Void {
    let game = npc.GetGame();
    if !core.VehiclesOn() || this.m_copAt > 0.0 || ArraySize(this.m_copRiders) > 0 || core.Now() < this.m_copNextAt {
      return;
    }
    if RNSpawnSpot.SafeHere(game, GetPlayer(game)) {
      return;
    }
    let street = RNStreetSystem.Get(game);
    let stayWhy = RNLivingCity.Get(game).CopsStayWhy(winner, loser, street.CurrentDistrict());
    if NotEquals(stayWhy, "") {
      RNLog("ncpd brawl: the cops stay away: " + stayWhy);
      return;
    }
    if RandRange(0, 100) >= RNNcpd.CopBrawlPercent() {
      return;
    }
    this.m_copAt = this.RealNow() + RNNcpd.CopBrawlDelay();
    this.m_copPos = npc.GetWorldPosition();
    this.m_copGangW = winner;
    this.m_copGangL = loser;
    this.m_copTarget = killer.GetEntityID();
    this.m_copNextAt = core.Now() + RNNcpd.CopBrawlCooldownHours() * RNRules.Hour();
    RNLog("ncpd brawl: a patrol is coming for the " + NameToString(winner) + " and " + NameToString(loser) + " brawl");
  }

  // Every tick: send the patrol when its delay is up, put the officers and the surviving killer in their bands,
  // and take the officers away once the scene is over and V cannot see them.
  private func TickCops() -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return;
    }
    if this.m_copAt > 0.0 && this.RealNow() >= this.m_copAt {
      this.m_copAt = 0.0;
      this.SendPatrol(player);
    }
    if ArraySize(this.m_copRiders) == 0 {
      return;
    }
    let band = RNData.CopBand();
    let alive = 0;
    for id in this.m_copRiders {
      let e = GameInstance.FindEntityByID(game, id) as ScriptedPuppet;
      if IsDefined(e) {
        alive += 1;
        if NotEquals(band, n"") {
          this.JoinBand(id, band);
        }
      }
    }
    let killerP = GameInstance.FindEntityByID(game, this.m_copTarget) as ScriptedPuppet;
    let foe = RNData.WarBand(this.m_copGangW);
    if this.m_copArrest {
      // An arrest: once the officers are out of the car the killer kneels, hands up, and nobody fights him.
      if this.m_copArrestAt == 0.0 && IsDefined(this.m_copArr) && this.m_copArr.stage >= 3 && IsDefined(killerP) && !killerP.IsDead() {
        this.m_copArrestAt = this.RealNow();
        let neutral = EAIAttitude.AIA_Neutral;
        for id2 in this.m_copRiders {
          let cop = GameInstance.FindEntityByID(game, id2) as ScriptedPuppet;
          if IsDefined(cop) {
            killerP.GetAttitudeAgent().SetAttitudeTowards(cop.GetAttitudeAgent(), neutral);
            cop.GetAttitudeAgent().SetAttitudeTowards(killerP.GetAttitudeAgent(), neutral);
          }
        }
        let posed = this.Life().Surrender(killerP, true, "kneel");
        RNLog("ncpd brawl: arrest, the killer " + (posed ? "kneels" : "has no pose (stands)"));
      }
    } else if IsDefined(killerP) && NotEquals(foe, n"") && NotEquals(band, n"") {
      // A shootout: the killer is in his gang's war band, which the officers' band is hostile to.
      this.JoinBand(this.m_copTarget, foe);
    }
    let t = this.RealNow() - this.m_copSentAt;
    // Officers created a moment ago may not have streamed in yet: "nobody alive" only counts after a grace period
    // (the patrol "left" in the second it was sent, with the car still driving up).
    // Officers sitting in a moving car may not be found by the entity lookup either: while the patrol car still drives
    // up (arrival not yet at the unmount stage) nobody counts as gone.
    let carDriving = IsDefined(this.m_copArr) && this.m_copArr.stage < 2 && IsDefined(GameInstance.FindEntityByID(game, this.m_copArr.car) as VehicleObject);
    let done = (alive == 0 && t > 30.0 && !carDriving) || t > 600.0 || (t > 240.0 && (!IsDefined(killerP) || killerP.IsDead())) || (this.m_copArrestAt > 0.0 && this.RealNow() - this.m_copArrestAt > 40.0);
    if !done {
      return;
    }
    // The officers get back in their car and drive off in traffic (as gang riders do after a fight).
    let car = GameInstance.FindEntityByID(game, this.m_copCar) as VehicleObject;
    if IsDefined(car) && !car.IsDestroyed() {
      let out = 0;
      let n = 0;
      while n < ArraySize(this.m_copRiders) {
        let o = GameInstance.FindEntityByID(game, this.m_copRiders[n]) as ScriptedPuppet;
        if IsDefined(o) && !o.IsDead() && !VehicleComponent.IsMountedToVehicle(game, o) {
          out += 1;
          if !this.m_copLeaving {
            this.RegroupMount(o, car, this.VehicleSlot(n, false));
          }
        }
        n += 1;
      }
      if !this.m_copLeaving {
        this.m_copLeaving = true;
        RNLog("ncpd brawl: officers told to get back in the car");
      } else if out == 0 && !this.m_copDriven {
        this.m_copDriven = true;
        this.RejoinTraffic(car);
        RNLog("ncpd brawl: patrol rejoining traffic");
      }
    }
    // Leave only out of V's sight (or far away): no officer vanishes in view.
    let anyShown = false;
    let des = GameInstance.GetDynamicEntitySystem();
    for id in this.m_copRiders {
      let e2 = GameInstance.FindEntityByID(game, id) as ScriptedPuppet;
      if IsDefined(e2) {
        let at = e2.GetWorldPosition();
        if RNSpawnSpot.OutOfSight(game, player, at) || Vector4.Distance(at, player.GetWorldPosition()) > 220.0 {
          des.DeleteEntity(id);
        } else {
          anyShown = true;
        }
      }
    }
    // The arrested man goes with them, under the same rule.
    if this.m_copArrestAt > 0.0 && IsDefined(killerP) {
      let kp = killerP.GetWorldPosition();
      if RNSpawnSpot.OutOfSight(game, player, kp) || Vector4.Distance(kp, player.GetWorldPosition()) > 220.0 {
        des.DeleteEntity(this.m_copTarget);
      } else {
        anyShown = true;
      }
    }
    if !anyShown {
      ArrayClear(this.m_copRiders);
      RNLog("ncpd brawl: the patrol has left");
    }
  }

  private func SendPatrol(player: ref<PlayerPuppet>) -> Void {
    if RNSpawnSpot.SafeHere(this.GetGameInstance(), player) {
      RNLog("ncpd brawl: V is somewhere safe or up a tower, no patrol");
      return;
    }
    let lane: Vector4;
    if !this.RoadNear(this.m_copPos, 60.0, true, lane) {
      RNLog("ncpd brawl: no road out of sight for the patrol");
      return;
    }
    let none: array<ref<NemesisRecord>>;
    let records = this.StreetGangerRecords(n"NCPD", none, 2);
    let toScene = Vector4.Normalize(this.m_copPos - lane);
    let ids: array<EntityID>;
    let k = 0;
    while k < ArraySize(records) {
      let m = new DynamicEntitySpec();
      m.recordID = records[k];
      m.position = new Vector4(lane.X + toScene.X * (5.0 + Cast<Float>(k) * 1.5), lane.Y + toScene.Y * (5.0 + Cast<Float>(k) * 1.5), lane.Z + 0.3, 1.0);
      m.orientation = Quaternion.BuildFromDirectionVector(toScene, new Vector4(0.0, 0.0, 1.0, 0.0));
      m.persistState = false;
      m.persistSpawn = false;
      m.tags = [n"RealNRAGE", n"RealNRAGE.Cops"];
      ArrayPush(ids, GameInstance.GetDynamicEntitySystem().CreateEntity(m));
      k += 1;
    }
    let a = this.BeginArrival(ids, lane, this.m_copPos, n"NCPD", n"RealNRAGE.Cops", 4);
    if !IsDefined(a) {
      return;
    }
    this.m_copRiders = a.riders;
    this.m_copCar = a.car;
    this.m_copArr = a;
    this.m_copSentAt = this.RealNow();
    this.m_copArrestAt = 0.0;
    this.m_copLeaving = false;
    this.m_copDriven = false;
    // Mostly a shootout; now and then an arrest (the killer kneels, hands up). A dev patrol has no killer.
    this.m_copArrest = EntityID.IsDefined(this.m_copTarget) && RandRange(0, 100) < RNNcpd.CopArrestPercent();
    RealNRAGESystem.Get(this.GetGameInstance()).AddEvent(RNEventKind.CopsBreakUp(), this.m_copGangW, this.m_copGangL, 0, 0, 0, this.m_copArrest ? 2 : 1);
    RNLog("ncpd brawl: patrol sent (" + (this.m_copArrest ? "arrest" : "shootout") + "), " + FloatToStringPrec(Vector4.Distance(lane, this.m_copPos), 0) + " m out");
  }

  // Dev key: stage a brawl's patrol at V's feet-ish (ignores the paid/cooldown rules): the patrol comes for the
  // nearest living gang member (or just to V's spot).
  public func DevCops() -> Void {
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) {
      return;
    }
    this.m_copPos = player.GetWorldPosition();
    this.m_copGangW = n"Maelstrom";
    this.m_copGangL = n"TygerClaws";
    this.m_copTarget = new EntityID();
    this.SendPatrol(player);
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: an NCPD patrol is on its way. Read the log.");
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
    let gang = TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    this.Promote(core, npc, gang, false);
  }

  // A plain ganger becomes a nemesis.
  private func Promote(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, gang: CName, cheatedDeath: Bool) -> Void {
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(npc.GetRecordID()));
    // A man the game dresses as Mox never gets a place in their hierarchy (the Mox are women only).
    if !RNRules.MayJoin(gang, female) {
      RNLog("no promotion: " + NameToString(gang) + " is women only");
      return;
    }
    let rec = core.NewNemesis(gang, npc.GetRecordID(), npc.GetCurrentAppearanceName(), female);
    let street = RNStreetSystem.Get(npc.GetGame());
    rec.district = street.CurrentDistrict();
    if cheatedDeath {
      street.Shift(gang, RNStreetRules.FearForKilling(), RNStreetRules.RespectForKilling(), this.GangsMove(npc));
    } else {
      street.Shift(gang, RNStreetRules.FearForBeating(), RNStreetRules.RespectForBeating(), this.GangsMove(npc));
      rec.fear = RNStreetRules.FearFromBeating();
    }
    let burn = this.TakeBurn(npc.GetEntityID());
    let cause = burn >= 0 ? RNCause.Burnout() : core.HitCause(npc.GetEntityID());
    rec.origin = RNOrigin.Fought();
    if cheatedDeath {
      rec.scars = 1;
      rec.hate = RNRules.HateAfterCheatDeath(0);
      // V thinks he's dead: off the GANGS screen until he turns up (owner, 05:01: no spoilers).
      rec.presumedDead = true;
      this.SurvivalAftermath(core, rec, cause, rec.district, burn);
    } else {
      rec.timesBeatenByV = 1;
      rec.hate = RNRules.HateAfterDefeat(0);
      rec.AddStory(RNStoryKind.Swore(), cause, rec.district, core.Now(), true, 0);
    }
    rec.returnAt = core.Now() + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
    core.LinkEntity(npc.GetEntityID(), rec.id);
    RNLog("new nemesis " + rec.Describe());
    if !cheatedDeath {
      // If V killed him, V shouldn't know yet: the surprise is when he turns up.
      core.AddEvent(RNEventKind.Swore(), rec.gang, n"", rec.id, 0, rec.rank);
      // Rank 2 and up only (owner 22:44, 2026-12-06): lowest ranks are too many to be worth a notice.
      if rec.rank >= 2 {
        RNNotifyGang(npc.GetGame(), rec.gang, rec.Nick() + " will remember you.");
      }
    }
  }

  private func OnNemesisDown(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>, killed: Bool, byV: Bool) -> Void {
    if !rec.alive {
      return;
    }
    if rec.crew {
      this.OnCrewDown(core, npc, rec, killed);
      return;
    }
    let wasHunting = rec.id == this.m_huntRecId;
    let now = core.Now();
    let street = RNStreetSystem.Get(npc.GetGame());
    // LC3c: a contract kill nobody saw stirs nothing; harming a debtor voids the debt.
    let cleanKill = false;
    if byV {
      RNJobs.Get(npc.GetGame()).Close(rec.id, true);
      let lcCon = RNLivingCity.Get(npc.GetGame());
      lcCon.DebtVoid(rec.id);
      cleanKill = lcCon.ContractResolve(core, rec, killed, this);
    }
    // Someone V had a lead on: beating or killing them stirs the whole faction (owner, 13:59).
    if byV && rec.exposed && !cleanKill {
      let more = killed ? RNStreetRules.FearForKillingRevealed(rec.rank) : RNStreetRules.FearForBeatingRevealed(rec.rank);
      street.Shift(rec.gang, more, 0, this.GangsMove(npc));
      RNLog("revealed " + rec.Name() + (killed ? " killed" : " beaten") + ": " + RNRules.FactionName(rec.gang) + " heat +" + ToString(more)
        + " (now " + ToString(street.Heat(rec.gang)) + ")");
    }
    this.ForgetStreetMember(rec.id);
    if byV {
      // The lead is used up once V has caught him; if V caught him at his hideout, V has cleared it.
      if this.m_huntIsTarget && wasHunting && rec.hideout != 0 {
        this.ClearHideout(core, rec);
      }
      rec.exposed = false;
      rec.tracked = false;
      rec.hideout = 0;
      rec.district = street.CurrentDistrict();
      if !killed {
        // Beaten by V: humbled, and angrier for it (owner 19:37).
        rec.Nudge(3, 0, -4);
      }
    }
    if !killed {
      if !byV {
        return; // knocked down by someone else: he'll get up
      }
      street.Shift(rec.gang, RNStreetRules.FearForBeating(), RNStreetRules.RespectForBeating(), this.GangsMove(npc));
      this.PayBounty(rec);
      rec.fear = RNRules.Clamp(rec.fear + RNStreetRules.FearFromBeating(), 0, 100);
      this.WatchForMercy(npc, rec);
      rec.timesBeatenByV += 1;
      rec.hate = RNRules.HateAfterDefeat(rec.hate);
      rec.origin = RNOrigin.Fought();
      rec.AddStory(RNStoryKind.Beaten(), core.HitCause(npc.GetEntityID()), rec.district, now, true, 0);
      rec.state = RNState.Waiting();
      rec.returnAt = now + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
      let climbed = this.ClimbIfSeat(core, rec);
      RNLog("nemesis beaten " + rec.Describe());
      core.AddEvent(RNEventKind.BeatenByV(), rec.gang, n"", rec.id, 0, rec.rank, climbed ? 1 : 0);
      // No on-screen message about it (owner 17:39: it spoils the surprise); the WORLD feed has the BeatenByV entry.
      if climbed && RandRange(0, 100) < 40 {
        street.Send(RNTextKind.Taunt(), rec.id, 0, rec.gang);
      }
    } else if byV {
      street.Shift(rec.gang, RNStreetRules.FearForKilling(), RNStreetRules.RespectForKilling(), this.GangsMove(npc));
      this.KilledByV(core, npc, rec);
    } else {
      // Killed by someone else: only a head gets a survival roll (he'd have a ripperdoc on call).
      let roll = RandRange(0, 100);
      let need = RNRules.IsBossRank(rec.rank) ? RNRules.CheatDeathPercent(rec.rank, rec.scars) : 0;
      RNLog("nemesis killed (not by V): survival roll " + ToString(roll) + " < " + ToString(need) + "?");
      if roll < need {
        rec.scars += 1;
        rec.state = RNState.Waiting();
        rec.returnAt = now + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
        core.AddEvent(RNEventKind.CheatedDeath(), rec.gang, n"", rec.id, 0, rec.rank);
      } else {
        rec.alive = false;
        rec.state = RNState.Dead();
        rec.fate = RNFate.DiedOffscreen();
        core.AddEvent(RNEventKind.Died(), rec.gang, n"", rec.id, 0, rec.rank);
        RNLog("nemesis dead (not by V) " + rec.Describe());
        // Not V's doing: nobody swears revenge on V for it (own gang as the killer is a no-op for ties).
        RNWorldSim.OnDeath(core, rec, rec.gang, npc.GetGame());
        if rec.hate > 0 {
          RNNotify(npc.GetGame(), rec.Name() + " is dead. Not by your hand.");
        }
        rec.seatHeldUntil = now + RNStoryRules.VacancyHours() * RNRules.Hour();
      }
    }
    if killed {
      core.UnlinkEntity(npc.GetEntityID());
    }
    // A beaten nemesis stays linked while he lies there, so finishing him off counts as killing him.
    if wasHunting {
      this.FreeHostagesOf(core, rec, 1);
      this.EndHunt(false);
    }
  }

  // ---- stories: unconfirmed kills, survivals, comebacks, escapes and heirs (owner, 05:01) ----

  // V killed a named nemesis. A kill that leaves no doubt (an explosion, a headshot, a lethal takedown) is final,
  // except for a head. Otherwise V only sees him drop: he is presumed dead, his seat fills, and V has a short while
  // to walk up to the body and make sure. If V doesn't, he may have lived, and V finds out when he comes back.
  private func KilledByV(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>) -> Void {
    let game = npc.GetGame();
    let id = npc.GetEntityID();
    let helpStreet = RNStreetSystem.Get(game);
    if IsDefined(helpStreet) {
      helpStreet.OnHelped(rec.gang);
    }
    this.PayBounty(rec);
    // A burned-out jack-in is never a sure kill (owner 16:10): it takes the survival roll straight away, since V
    // is standing right there, and a survivor comes back adapted to how they were down AND to the burnout.
    let burn = this.TakeBurn(id);
    let cause = burn >= 0 ? RNCause.Burnout() : core.HitCause(id);
    rec.state = RNState.Waiting();
    rec.origin = RNOrigin.Fought();
    // He went down a moment ago ("defeated" comes just before death): that was this, not a beating he walked from.
    let n = ArraySize(rec.story);
    if n > 0 && rec.story[n - 1].kind == RNStoryKind.Beaten() && core.Now() - rec.story[n - 1].time < 120.0 {
      ArrayErase(rec.story, n - 1);
    }
    // The owner 17:12: nobody is ever sure to be dead. A kill with no doubt about it (an explosion, a headshot) used to be
    // final with an "is dead" message; now it gets the survival roll straight away, with nothing shown, like a burnout.
    let certain = burn < 0 && core.HitCertain(id);
    rec.presumedDead = true;
    rec.returnAt = -1.0;
    rec.AddStory(RNStoryKind.Unconfirmed(), cause, rec.district, core.Now(), true, 0);
    core.AddEvent(RNEventKind.LeftForDead(), rec.gang, n"", rec.id, 0, rec.rank, cause);
    RNLog("nemesis down, unconfirmed (" + RNCause.Verb(cause) + "): " + rec.Describe());
    // His seat waits for him: nobody steps up, no heir, no revenge until it's settled (owner, 05:39).
    rec.seatHeldUntil = core.Now() + RNStoryRules.PresumedHoldHours() * RNRules.Hour();
    if burn >= 0 || certain {
      this.RollSurvival(core, rec, cause, burn >= 0 ? burn : 0);
      return;
    }
    // No message (owner, 12:17: don't guide the player). V only sees them drop.
    ArrayPush(this.m_checking, rec.id);
    let c = new NemesisBodyCheck();
    c.director = this;
    c.recId = rec.id;
    c.cause = cause;
    c.body = id;
    c.at = npc.GetWorldPosition();
    c.left = RNStoryRules.CheckSeconds();
    c.cap = RNStoryRules.CheckCapSeconds();
    GameInstance.GetDelaySystem(game).DelayCallback(c, 1.0, false);
  }

  // Once a second: V walking up to the body (or looting it) makes sure; leaving or waiting too long rolls the dice.
  public func CheckBody(c: ref<NemesisBodyCheck>) -> Void {
    let game = this.GetGameInstance();
    let core = RealNRAGESystem.Get(game);
    let rec = core.FindRecord(c.recId);
    if !IsDefined(rec) || !rec.Pending() {
      ArrayRemove(this.m_checking, c.recId);
      return;
    }
    let at = c.at;
    let body = GameInstance.FindEntityByID(game, c.body) as GameObject;
    if IsDefined(body) {
      at = body.GetWorldPosition();
    }
    let player = GetPlayer(game);
    let d = IsDefined(player) ? Vector4.Distance(player.GetWorldPosition(), at) : 9999.0;
    let fighting = IsDefined(player) && player.IsInCombat();
    // Making sure means standing over the body once the fight is over (play test 12:14: a kill at close range
    // counted at once). Two checks in a row out of combat within reach.
    if d <= RNStoryRules.CheckDistance() && !fighting {
      c.near += 1;
      if c.near >= 2 {
        ArrayRemove(this.m_checking, c.recId);
        // The owner 19:04: even with V standing over the body there is a chance they live, and V is told nothing.
        this.RollSurvival(core, rec, c.cause);
        return;
      }
    } else {
      c.near = 0;
    }
    // The clock only runs once the fight is over, up to a hard cap.
    if !fighting {
      c.left -= 1.0;
    }
    c.cap -= 1.0;
    if c.left <= 0.0 || c.cap <= 0.0 || d > RNStoryRules.LeaveDistance() {
      ArrayRemove(this.m_checking, c.recId);
      this.RollSurvival(core, rec, c.cause);
      return;
    }
    GameInstance.GetDelaySystem(game).DelayCallback(c, 1.0, false);
  }

  // A body check cut short by a save and load: V never made sure, so the dice decide.
  private func SettlePending(core: ref<RealNRAGESystem>) -> Void {
    for r in core.Records() {
      if r.Pending() && !ArrayContains(this.m_checking, r.id) {
        let cause = 0;
        let n = ArraySize(r.story);
        if n > 0 {
          cause = r.story[n - 1].cause;
        }
        this.RollSurvival(core, r, cause);
      }
    }
  }

  // A survivor who chooses their seat over revenge (by their own temper and loyalty, RNMind.ReturnsHunting), or who can't
  // come hunting (a head: only as a boss hunt, Core/BossHunt.reds; V's lead died with the "kill")
  // would stay presumed dead for ever. Once their return time is up they turn up alive off-screen and take their seat
  // back (owner, 05:33); whoever holds it moves down a rank. From then on the usual rules for them apply.
  // Whether a survivor whose return time is up comes for V at once: their own choice (temper and loyalty), never a
  // head outside a boss hunt, and never twice running (owner 2026-12-09: no die, come back hunting, die loop).
  public func ReturnHunts(r: ref<NemesisRecord>) -> Bool {
    return this.MayHunt(r) && !r.returnHunted && RNMind.ReturnsHunting(r.id, r.Survivals(), r.Temper(), r.Loyalty());
  }

  private func ResurfaceOffscreen(core: ref<RealNRAGESystem>) -> Void {
    let now = core.Now();
    for r in core.Records() {
      if r.alive && r.presumedDead && !r.Pending() && r.returnAt <= now
        && (!this.ReturnHunts(r) || now > r.returnAt + RNStoryRules.LateHours() * RNRules.Hour()) {
        r.presumedDead = false;
        // A quiet return: the next comeback may be a hunt again.
        r.returnHunted = false;
        r.seatHeldUntil = 0.0;
        r.RevealStory();
        r.AddStory(RNStoryKind.Returned(), r.LastSurvivedCause(), r.district, now, true, 1);
        let bumped = this.TakeSeatBack(core, r);
        // The ambitious come back wanting more than they had (owner 19:34): one rank up, the holder moves down.
        if r.Ambition() >= 70 && r.rank >= 1 && r.rank < RNRules.MaxRank() - 1 {
          r.rank += 1;
          this.Rechrome(r);
          let pushed = this.TakeSeatBack(core, r);
          if !IsDefined(bumped) {
            bumped = pushed;
          }
          core.AddEvent(RNEventKind.StepUp(), r.gang, n"", r.id, 0, r.rank);
          RNLog("ambitious return: " + r.Name() + " comes back as " + RNRules.Title(r.gang, r.rank));
        }
        this.EnsureRoster(core);
        core.AddEvent(RNEventKind.Resurfaced(), r.gang, n"", r.id, IsDefined(bumped) ? bumped.id : 0, r.rank);
        RNLog("resurfaced off-screen: " + r.Describe() + (IsDefined(bumped) ? ", " + bumped.Name() + " moved down" : ""));
        // "I'm back" (owner 2026-12-09): the survivor tells V themselves, in their gang's voice and their own
        // personality, instead of the old generic notice.
        RNStreetSystem.Get(this.GetGameInstance()).SendPersonal(RNTextKind.ImBack(), r);
      }
    }
  }

  // A survivor back on the ladder: if their rank is full, whoever there has the least quarrel with V (never the
  // survivor) moves down one; EnsureRoster then sorts out the ranks below.
  private func TakeSeatBack(core: ref<RealNRAGESystem>, back: ref<NemesisRecord>) -> ref<NemesisRecord> {
    if back.rank < 2 || core.CountAt(back.gang, back.rank) <= RNRules.Seats(back.rank) {
      return null;
    }
    let low: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && r.id != back.id && Equals(r.gang, back.gang) && r.rank == back.rank
        && r.state != RNState.Hunting() && (!IsDefined(low) || r.hate < low.hate) {
        low = r;
      }
    }
    if IsDefined(low) {
      low.rank -= 1;
      this.Rechrome(low);
    }
    return low;
  }

  // Seats held for the dead (and the presumed dead who really died) open once their time is up: the ladder moves up
  // and, for someone V killed, an heir is named. A presumed-dead survivor's seat never opens: it waits for them.
  private func ExpireSeats(core: ref<RealNRAGESystem>) -> Void {
    let now = core.Now();
    for r in core.Records() {
      if !r.alive && r.seatHeldUntil > 0.0 && r.seatHeldUntil <= now {
        this.ExpireSeat(core, r);
      }
    }
  }

  private func ExpireSeat(core: ref<RealNRAGESystem>, r: ref<NemesisRecord>) -> Void {
    r.seatHeldUntil = 0.0;
    if r.presumedDead {
      // Never came back: the gang buries them. V still never made sure (the card keeps saying so).
      core.AddEvent(RNEventKind.Buried(), r.gang, n"", r.id, 0, r.rank);
      RNWorldSim.OnDeath(core, r, n"", this.GetGameInstance());
      RNLog("buried (never came back): " + r.Describe());
    }
    this.FillSeat(core, r.gang, r.rank);
    if r.fate == RNFate.KilledByV() {
      this.Legacy(core, r);
    }
  }

  // V didn't make sure. Whatever the dice say, V sees nothing now.
  private func RollSurvival(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, cause: Int32, opt prev: Int32) -> Void {
    let roll = RandRange(0, 100);
    let need = this.m_devLucky ? 100 : RNRules.CheatDeathPercent(rec.rank, rec.scars);
    RNLog("unconfirmed kill: survival roll " + ToString(roll) + " < " + ToString(need) + "? " + rec.Describe());
    if roll < need {
      this.m_devLucky = false;
      rec.scars += 1;
      // Cheating death cools the temper and sharpens the hunger.
      rec.Nudge(-6, 0, 4);
      rec.hate = RNRules.HateAfterCheatDeath(rec.hate);
      rec.state = RNState.Waiting();
      rec.returnAt = core.Now() + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
      core.AddEvent(RNEventKind.CheatedDeath(), rec.gang, n"", rec.id, 0, rec.rank);
      this.SurvivalAftermath(core, rec, cause, rec.district, prev);
      RNLog("nemesis lived (hidden): " + rec.Describe() + (rec.epithet > 0 ? ", now " + RNEpithets.Text(rec.epithet) : ""));
    } else {
      // To V he was dead already: nothing to show. He stays "presumed dead" in his story for good.
      rec.alive = false;
      rec.state = RNState.Dead();
      rec.fate = RNFate.KilledByV();
      rec.returnAt = 0.0;
      RNLog("nemesis really dead (unconfirmed): " + rec.Describe());
    }
  }

  // He lived through it: the story (hidden until he turns up), chrome against what nearly killed him, maybe a title.
  // prev: for a burned-out jack-in, how they were down before it (an RNCause); they come back adapted to both
  // (owner 16:10: two modifiers instead of one, the price of choosing to jack in).
  private func SurvivalAftermath(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, cause: Int32, district: TweakDBID, opt prev: Int32) -> Void {
    rec.AddStory(RNStoryKind.Survived(), cause, district, core.Now(), false, cause == RNCause.Burnout() ? prev : 0);
    rec.Adapt(cause);
    if cause == RNCause.Burnout() && prev > 0 {
      rec.Adapt(prev);
    }
    if rec.epithet == 0 && RandRange(0, 100) < RNStoryRules.TitlePercent(rec.Survivals()) {
      rec.epithet = core.PickEpithet(rec, RNCause.TitleCause(cause));
      if rec.epithet > 0 {
        rec.AddStory(RNStoryKind.Titled(), cause, district, core.Now(), false, rec.epithet);
      }
    }
  }

  // A nemesis V killed leaves an heir (owner, 05:41): kin who joins the gang at the bottom, after the ladder has moved
  // up, with chrome against what killed them from the start, and the grudge.
  private func Legacy(core: ref<RealNRAGESystem>, dead: ref<NemesisRecord>) -> Void {
    if dead.hate <= 0 {
      return;
    }
    let heir = core.NewMember(dead.gang, 1);
    if !IsDefined(heir) {
      return;
    }
    let cause = 0;
    let i = ArraySize(dead.story) - 1;
    while i >= 0 && cause == 0 {
      let k = dead.story[i].kind;
      if k == RNStoryKind.Killed() || k == RNStoryKind.Unconfirmed() {
        cause = dead.story[i].cause;
      }
      i -= 1;
    }
    heir.heirOf = dead.id;
    heir.tieKind = RNTie.Kin();
    heir.tieId = dead.id;
    heir.district = dead.district;
    heir.Adapt(cause);
    heir.hate = 20 + dead.hate / 4;
    heir.origin = RNOrigin.Revenge();
    heir.state = RNState.Waiting();
    heir.returnAt = core.Now() + 12.0 * RNRules.Hour();
    heir.AddStory(RNStoryKind.Inherited(), cause, dead.district, core.Now(), true, dead.id);
    core.AddEvent(RNEventKind.Inherited(), heir.gang, n"", heir.id, dead.id, heir.rank, cause);
    RNLog("legacy: " + heir.Name() + " joins as heir to " + dead.Name() + (cause > 0 ? ", with " + RNCause.Adaptation(cause) : ""));
    RNNotifyGang(this.GetGameInstance(), heir.gang, heir.Name() + ", " + dead.Nick() + "'s kin, joined the " + RNRules.FactionName(heir.gang)
      + " to finish what they started" + (cause > 0 ? ", with " + RNCause.Adaptation(cause) + "." : "."));
  }

  // ---- escapes ----

  // Every hit V lands: a named nemesis below a quarter health may try to run, once a fight. Cold, calculating ones
  // run more often; hot-heads fight to the end.
  public func OnHurtByV(npc: ref<ScriptedPuppet>) -> Void {
    let lcW = RNLivingCity.Get(npc.GetGame());
    if IsDefined(lcW) && lcW.IsWakeMember(npc.GetEntityID()) {
      lcW.OnMournerHurt(npc.GetEntityID());
    }
    this.StreetCredFlee(npc);
    this.BackupOnFight(npc);
    ArrayPush(this.m_hurtHashes, EntityID.GetHash(npc.GetEntityID()));
    if ArraySize(this.m_hurtHashes) > 32 {
      ArrayErase(this.m_hurtHashes, 0);
    }
    let core = RealNRAGESystem.Get(npc.GetGame());
    let rec = core.RecordForEntity(npc.GetEntityID());
    // The first hit on someone V has a lead on (once per meeting): their faction hears about it.
    if IsDefined(rec) && rec.Active() && rec.exposed && !rec.crew && !ArrayContains(this.m_hurtRevealed, rec.id) {
      ArrayPush(this.m_hurtRevealed, rec.id);
      let street = RNStreetSystem.Get(npc.GetGame());
      street.Shift(rec.gang, RNStreetRules.FearForHurtingRevealed(rec.rank), 0, this.GangsMove(npc));
      RNLog("revealed " + rec.Name() + " attacked: " + RNRules.FactionName(rec.gang) + " heat now " + ToString(street.Heat(rec.gang)));
    }
    if !IsDefined(rec) || !rec.Active() || rec.crew || rec.IsSpike() || rec.state != RNState.Hunting() {
      return;
    }
    if ArrayContains(this.m_escapeTried, rec.id) {
      return;
    }
    let pct = GameInstance.GetStatPoolsSystem(npc.GetGame()).GetStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, true);
    if pct <= 0.0 || pct > RNStoryRules.EscapeHealth() {
      return;
    }
    ArrayPush(this.m_escapeTried, rec.id);
    let roll = RandRange(0, 100);
    let need = this.m_devRun ? 100 : RNStoryRules.EscapePercent(rec.Temper(), rec.rank);
    this.m_devRun = false;
    RNLog("escape roll " + ToString(roll) + " < " + ToString(need) + "? " + rec.Describe());
    if roll >= need {
      return;
    }
    // Smoke and optics: he cloaks and runs, and is gone a few seconds later unless V finishes him first.
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.Cloaked");
    NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Fear);
    RNNotify(npc.GetGame(), rec.Nick() + " is running!");
    let e = new NemesisEscape();
    e.director = this;
    e.npc = npc;
    e.recId = rec.id;
    e.cause = core.HitCause(npc.GetEntityID());
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(e, 4.0, false);
  }

  // Living City (LC1b): when V first hurts a member of a street group, the weakest of them may lose their nerve if V is
  // famous enough (Street Cred 35 or more). Heads, hunters and mourners are never in a street group.
  private let m_credDone: Bool;

  private func StreetCredFlee(npc: ref<ScriptedPuppet>) -> Void {
    let game = this.GetGameInstance();
    let lc = RNLivingCity.Get(game);
    if !this.m_hasStreet || this.m_credDone || !IsDefined(lc) || !lc.On(RNLC.CredPresence()) || !ArrayContains(this.m_streetIds, npc.GetEntityID()) {
      return;
    }
    this.m_credDone = true;
    let player = GetPlayer(game);
    let cred = GameInstance.GetStatsSystem(game).GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.StreetCred);
    let core = RealNRAGESystem.Get(game);
    let ran = 0;
    for id in this.m_streetIds {
      let who = GameInstance.FindEntityByID(game, id) as ScriptedPuppet;
      if IsDefined(who) && !who.IsDead() && !ScriptedPuppet.IsDefeated(who) && who != npc {
        let rec = core.RecordForEntity(id);
        let rank = IsDefined(rec) ? rec.rank : 1;
        let free = !IsDefined(rec) || (rec.rank < 3 && !rec.crew);
        if free && RandRange(0, 100) < RNRep.FleePercent(cred, rank) {
          // Street life: some give up where they stand (hands up, kneeling, cowering) instead of running.
          if !this.Life().Surrender(who) {
            NPCPuppet.ChangeHighLevelState(who, gamedataNPCHighLevelState.Fear);
          }
          ran += 1;
        }
      }
    }
    RNLog("street cred " + FloatToStringPrec(cred, 0) + ": " + ToString(ran) + " of the group ran or gave up");
  }

  // ---- Living City LC1c: the backup radio ----
  // When V starts a fight with a street group, its lowest-ranked living member is the caller. If they are still up after
  // 8 seconds, backup is on the way: gangers of the gang arrive 45 to 90 seconds later, out of sight, and go for V.
  // One call per fight, and a gang can call again only after 10 game minutes. Not while a story or side quest is tracked.
  private let m_callDone: Bool;
  // A fair warning that went out and whose hunt has not started yet (one at a time; play log 2026-12-08 20:43: two due
  // hunters took turns overwriting a single slot and texted V every 10 s for 3 minutes). Real time it was sent.
  private let m_fairRecId: Int32;
  private let m_fairAt: Float;
  private let m_callIds: array<EntityID>;
  private let m_callAt: Float;
  private let m_callGang: CName;
  private let m_callCoolGang: array<CName>;
  private let m_callCoolAt: array<Float>;
  private let m_callCaller: EntityID;

  private func BackupOnFight(npc: ref<ScriptedPuppet>) -> Void {
    let game = this.GetGameInstance();
    let lc = RNLivingCity.Get(game);
    if !this.m_hasStreet || this.m_callDone || !IsDefined(lc) || !lc.On(RNLC.Backup()) || !ArrayContains(this.m_streetIds, npc.GetEntityID()) {
      return;
    }
    this.m_callDone = true;
    let core = RealNRAGESystem.Get(game);
    // The caller: the lowest rank among the living (plain gangers count as rank 1), the first found.
    let caller: ref<ScriptedPuppet>;
    let low = 99;
    for id in this.m_streetIds {
      let who = GameInstance.FindEntityByID(game, id) as ScriptedPuppet;
      if IsDefined(who) && !who.IsDead() && !ScriptedPuppet.IsDefeated(who) {
        let rec = core.RecordForEntity(id);
        let rank = IsDefined(rec) ? rec.rank : 1;
        if rank < low {
          low = rank;
          caller = who;
        }
      }
    }
    if !IsDefined(caller) {
      return;
    }
    this.m_callCaller = caller.GetEntityID();
    this.m_callGang = this.m_streetFaction;
    let cb = new RNBackupCheck();
    cb.director = this;
    GameInstance.GetDelaySystem(game).DelayCallback(cb, RNBackupRules.CallerSeconds(), false);
    RNLog("backup: caller picked, rank " + ToString(low));
  }

  public func BackupCheck() -> Void {
    let game = this.GetGameInstance();
    let lc = RNLivingCity.Get(game);
    let who = GameInstance.FindEntityByID(game, this.m_callCaller) as ScriptedPuppet;
    if !IsDefined(who) || who.IsDead() || ScriptedPuppet.IsDefeated(who) {
      RNLog("backup: the caller was downed in time, nobody comes");
      return;
    }
    let core = RealNRAGESystem.Get(game);
    let now = core.Now();
    let i = 0;
    while i < ArraySize(this.m_callCoolGang) {
      if Equals(this.m_callCoolGang[i], this.m_callGang) && now - this.m_callCoolAt[i] < RNBackupRules.CooldownHours() * RNRules.Hour() {
        RNLog("backup: this gang called too recently");
        return;
      }
      i += 1;
    }
    ArrayPush(this.m_callCoolGang, this.m_callGang);
    ArrayPush(this.m_callCoolAt, now);
    core.AddEvent(RNEventKind.BackupCalled(), this.m_callGang, n"", 0, 0, 0);
    if lc.On(RNLC.BackupNotice()) {
      let text = new RNTalkText();
      RNNotifyGangUrgent(game, this.m_callGang, text.Pick(RNLines.BackupCall()));
    }
    let arrive = new RNBackupArrive();
    arrive.director = this;
    GameInstance.GetDelaySystem(game).DelayCallback(arrive, RandRangeF(RNBackupRules.ArriveMin(), RNBackupRules.ArriveMax()), false);
  }

  public func BackupArrive() -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    let lc = RNLivingCity.Get(game);
    if !IsDefined(player) || !IsDefined(lc) || lc.StoryBusy() || RNInMenu(game) {
      RNLog("backup: not now (menu or a story objective is active)");
      return;
    }
    let gang = this.m_callGang;
    let none: array<ref<NemesisRecord>>;
    let count = RandRange(2, 4);
    let records = this.StreetGangerRecords(gang, none, count);
    let vPos = player.GetWorldPosition();
    let des = GameInstance.GetDynamicEntitySystem();
    let lane: Vector4;
    if RealNRAGESystem.Get(game).VehiclesOn() && this.RoadNear(vPos, 150.0, true, lane) {
      let toV = Vector4.Normalize(vPos - lane);
      let ids: array<EntityID>;
      let k = 0;
      while k < count {
        let m = new DynamicEntitySpec();
        m.recordID = records[k];
        m.position = new Vector4(lane.X + toV.X * (5.0 + Cast<Float>(k) * 1.5), lane.Y + toV.Y * (5.0 + Cast<Float>(k) * 1.5), lane.Z + 0.3, 1.0);
        m.orientation = Quaternion.BuildFromDirectionVector(toV, new Vector4(0.0, 0.0, 1.0, 0.0));
        m.persistState = false;
        m.persistSpawn = false;
        m.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup", n"RealNRAGE.Call"];
        let id = des.CreateEntity(m);
        ArrayPush(ids, id);
        ArrayPush(this.m_callIds, id);
        k += 1;
      }
      this.BeginArrival(ids, lane, vPos, gang, n"RealNRAGE.Call", 0);
      this.m_callAt = this.RealNow();
      RNLog("backup: " + ToString(count) + " " + NameToString(gang) + " arrive by vehicle");
      return;
    }
    let spot: Vector4;
    if !RNSpawnSpot.Find(game, player, 70.0, 110.0, spot) {
      RNLog("backup: no hidden spot, nobody comes");
      return;
    }
    let toV2 = Vector4.Normalize(vPos - spot);
    let j = 0;
    while j < count {
      let m2 = new DynamicEntitySpec();
      m2.recordID = records[j];
      m2.position = this.Snap(new Vector4(spot.X + Cast<Float>(j) * 1.3, spot.Y, spot.Z, 1.0), spot);
      m2.orientation = Quaternion.BuildFromDirectionVector(toV2, new Vector4(0.0, 0.0, 1.0, 0.0));
      m2.persistState = false;
      m2.persistSpawn = false;
      m2.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup", n"RealNRAGE.Call"];
      ArrayPush(this.m_callIds, des.CreateEntity(m2));
      j += 1;
    }
    this.m_callAt = this.RealNow();
    RNLog("backup: " + ToString(count) + " " + NameToString(gang) + " arrive on foot, " + FloatToStringPrec(Vector4.Distance(vPos, spot), 0) + " m out");
  }

  // Backup that has done its job (V gone, or ten minutes passed) is removed.
  private func TickCalls(vPos: Vector4) -> Void {
    if ArraySize(this.m_callIds) == 0 {
      return;
    }
    let game = this.GetGameInstance();
    let old = this.RealNow() - this.m_callAt > RNBackupRules.StayMinutes() * 60.0;
    let far = true;
    for id in this.m_callIds {
      let e = GameInstance.FindEntityByID(game, id) as ScriptedPuppet;
      if IsDefined(e) && !e.IsDead() && Vector4.Distance(e.GetWorldPosition(), vPos) < 300.0 {
        far = false;
      }
    }
    if old || far {
      let des = GameInstance.GetDynamicEntitySystem();
      for id in this.m_callIds {
        des.DeleteEntity(id);
      }
      ArrayClear(this.m_callIds);
    }
  }

  // ---- Living City LC2c: aftermath scenes ----

  // Builds a scene at plan.pos (V is within 120 m and cannot see it): NCPD at work, a cruiser at the nearest kerb, the dead.
  // A killing: 2 officers and 1 or 2 bodies of the dead faction (the named dead in their own look). An arrest: 3 officers.
  // A hideout taken: 3 or 4 of the new holder on guard, and for the first 2 hours bodies of the old holder.
  public func BuildScene(plan: ref<RNScenePlan>, now: Float) -> Bool {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    let core = RealNRAGESystem.Get(game);
    if !IsDefined(player) || RNSpawnSpot.SafeHere(game, player) {
      return false;
    }
    let des = GameInstance.GetDynamicEntitySystem();
    let nav = GameInstance.GetNavigationSystem(game);
    let spot = plan.pos;
    let snap = nav.FindPointInSphereOnlyHumanNavmesh(spot, 5.0, NavGenAgentSize.Human, false);
    if Equals(snap.status, worldNavigationRequestStatus.OK) {
      spot = snap.point;
    }
    let cops = this.SceneRecords(plan.kind == 3 ? plan.gang : n"NCPD");
    let tags = [n"RealNRAGE", n"RealNRAGE.Scene"];
    let made = 0;
    let officers = plan.kind == 3 ? 5 : (plan.kind == 1 ? 3 : 2);
    let k = 0;
    while k < officers && ArraySize(cops) > 0 {
      made += this.SceneSpawn(plan, cops[RandRange(0, ArraySize(cops))], n"", spot, k, officers, 4.5, tags);
      k += 1;
    }
    // The cruiser: the nearest road point if it is within 35 m.
    let road: Vector4;
    if plan.kind != 3 && this.RoadNear(spot, 0.0, false, road) && Vector4.Distance(road, spot) < 35.0 {
      let cars = RNData.Cars(n"NCPD");
      let b = new DynamicEntitySpec();
      b.recordID = cars[RandRange(0, ArraySize(cars))];
      b.position = new Vector4(road.X, road.Y, road.Z + 0.5, 1.0);
      b.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(spot - road), new Vector4(0.0, 0.0, 1.0, 0.0));
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = tags;
      ArrayPush(plan.ids, des.CreateEntity(b));
    }
    // The dead, and guards.
    let bodies: array<EntityID>;
    if plan.kind == 0 || plan.kind == 3 {
      let dead = core.FindRecord(plan.deadRec);
      let pool = this.SceneRecords(plan.other);
      let n = RandRange(1, 3);
      let j = 0;
      while j < n {
        let id: TweakDBID;
        let look = n"";
        if j == 0 && IsDefined(dead) && !dead.IsSpike() {
          id = dead.recordID;
          look = dead.appearance;
        } else if ArraySize(pool) > 0 {
          id = pool[RandRange(0, ArraySize(pool))];
        } else {
          id = t"Character.None";
        }
        if TDBID.IsValid(id) && IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
          made += this.SceneSpawnBody(plan, id, look, spot, j, n, 2.0, tags, bodies);
        }
        j += 1;
      }
    } else if plan.kind == 2 {
      let guards = this.SceneRecords(plan.gang);
      let g = RandRange(3, 5);
      let q = 0;
      while q < g && ArraySize(guards) > 0 {
        made += this.SceneSpawn(plan, guards[RandRange(0, ArraySize(guards))], plan.gang, spot, q, g, 6.0, tags);
        q += 1;
      }
      if now - plan.at < RNScene.BodyHours() * RNRules.Hour() {
        let old = this.SceneRecords(plan.other);
        let b2 = 0;
        while b2 < 2 && ArraySize(old) > 0 {
          made += this.SceneSpawnBody(plan, old[RandRange(0, ArraySize(old))], n"", spot, b2, 2, 3.0, tags, bodies);
          b2 += 1;
        }
      }
    }
    // The game's own props for the scene (Nemesis/Props.reds); they go with it.
    RNProps.Scene(game, plan.kind, spot, plan.ids);
    if ArraySize(bodies) > 0 {
      let kill = new RNSceneKill();
      kill.game = game;
      kill.ids = bodies;
      GameInstance.GetDelaySystem(game).DelayCallback(kill, 3.0, false);
    }
    RNLog("scene built: kind " + ToString(plan.kind) + ", " + ToString(ArraySize(plan.ids)) + " things at " + FloatToStringPrec(Vector4.Distance(player.GetWorldPosition(), spot), 0) + " m");
    return ArraySize(plan.ids) > 0;
  }

  private func SceneRecords(gang: CName) -> array<TweakDBID> {
    let out: array<TweakDBID>;
    for id in RNChrome.Backup(gang, false) {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(out, id);
      }
    }
    for id in RNChrome.Backup(gang, true) {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(out, id);
      }
    }
    return out;
  }

  private func SceneSpawn(plan: ref<RNScenePlan>, rec: TweakDBID, gang: CName, centre: Vector4, i: Int32, n: Int32, radius: Float, tags: array<CName>) -> Int32 {
    let a = 6.2831 * Cast<Float>(i) / Cast<Float>(n) + RandRangeF(-0.3, 0.3);
    let c = new Vector4(centre.X + CosF(a) * radius, centre.Y + SinF(a) * radius, centre.Z, 1.0);
    let r = GameInstance.GetNavigationSystem(this.GetGameInstance()).FindPointInSphereOnlyHumanNavmesh(c, 2.0, NavGenAgentSize.Human, false);
    if Equals(r.status, worldNavigationRequestStatus.OK) {
      c = r.point;
    }
    let m = new DynamicEntitySpec();
    m.recordID = rec;
    m.position = c;
    m.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(new Vector4(centre.X - c.X, centre.Y - c.Y, 0.0, 0.0)), new Vector4(0.0, 0.0, 1.0, 0.0));
    m.persistState = false;
    m.persistSpawn = false;
    m.tags = tags;
    ArrayPush(plan.ids, GameInstance.GetDynamicEntitySystem().CreateEntity(m));
    return 1;
  }

  private func SceneSpawnBody(plan: ref<RNScenePlan>, rec: TweakDBID, look: CName, centre: Vector4, i: Int32, n: Int32, radius: Float, tags: array<CName>, out bodies: array<EntityID>) -> Int32 {
    let a = 6.2831 * Cast<Float>(i) / Cast<Float>(n) + 1.0;
    let c = new Vector4(centre.X + CosF(a) * radius, centre.Y + SinF(a) * radius, centre.Z, 1.0);
    let r = GameInstance.GetNavigationSystem(this.GetGameInstance()).FindPointInSphereOnlyHumanNavmesh(c, 2.0, NavGenAgentSize.Human, false);
    if Equals(r.status, worldNavigationRequestStatus.OK) {
      c = r.point;
    }
    let m = new DynamicEntitySpec();
    m.recordID = rec;
    if NotEquals(look, n"") {
      m.appearanceName = look;
    }
    m.position = c;
    m.orientation = Quaternion.BuildFromDirectionVector(new Vector4(CosF(a), SinF(a), 0.0, 0.0), new Vector4(0.0, 0.0, 1.0, 0.0));
    m.persistState = false;
    m.persistSpawn = false;
    m.tags = tags;
    let id = GameInstance.GetDynamicEntitySystem().CreateEntity(m);
    ArrayPush(plan.ids, id);
    ArrayPush(bodies, id);
    return 1;
  }

  // ---- Living City LC3b: adaptive tactics ----
  // A survivor changes how they fight by how V downed them. Spike S7 showed giving an NPC a weapon at run time is
  // unreliable, so the weapon comes from our own record copies (a shotgun to close in, a rifle to keep range; picked
  // in SpawnHunt, Core/OwnRecords.reds) and the rest is stats: closing in = faster and tougher, keeping range = better aim,
  // a hack = a netrunner escort, fire/shock/toxin = an antidote (more resistance), explosion = blast plating.
  private func ApplyTactics(npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>) -> Void {
    let lc = RNLivingCity.Get(npc.GetGame());
    if rec.adapted == 0 || !IsDefined(lc) || !lc.On(RNLC.Adaptive()) {
      return;
    }
    let stats = GameInstance.GetStatsSystem(npc.GetGame());
    let id = Cast<StatsObjectID>(npc.GetEntityID());
    let close = rec.Adapted(RNCause.Gun()) || rec.Adapted(RNCause.Headshot());
    let range = rec.Adapted(RNCause.Blade()) || rec.Adapted(RNCause.Blunt());
    if close {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.MaxSpeed, gameStatModifierType.Multiplier, 1.2));
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Multiplier, 1.15));
    }
    if range {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.Accuracy, gameStatModifierType.Multiplier, 1.2));
    }
    let r = RNStoryRules.AdaptResist();
    if rec.Adapted(RNCause.Fire()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ThermalResistance, gameStatModifierType.Additive, r * 0.5));
    }
    if rec.Adapted(RNCause.Shock()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ElectricResistance, gameStatModifierType.Additive, r * 0.5));
    }
    if rec.Adapted(RNCause.Toxin()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ChemicalResistance, gameStatModifierType.Additive, r * 0.5));
    }
    if rec.Adapted(RNCause.Explosion()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ExplosionResistance, gameStatModifierType.Additive, 0.15));
    }
    RNLog("tactics for " + rec.Name() + ": " + RNTactics.Phrase(rec));
  }

  // A hack or a burnout brings a netrunner along, a little behind the survivor.
  private func SpawnEscort(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, rec: ref<NemesisRecord>, spot: Vector4) -> Void {
    let lc = RNLivingCity.Get(this.GetGameInstance());
    if !IsDefined(lc) || !lc.On(RNLC.Adaptive()) || !(rec.Adapted(RNCause.Hack()) || rec.Adapted(RNCause.Burnout())) {
      return;
    }
    let rid: TweakDBID;
    let have = false;
    for s in RNHeatRules.Specials(rec.gang) {
      if !have && IsDefined(TweakDBInterface.GetCharacterRecord(s)) {
        rid = s;
        have = true;
      }
    }
    if !have {
      return;
    }
    let b = new DynamicEntitySpec();
    b.recordID = rid;
    b.position = this.BackPlace(spot, 8.0, -6.0);
    b.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(player.GetWorldPosition() - spot), new Vector4(0.0, 0.0, 1.0, 0.0));
    b.persistState = false;
    b.persistSpawn = false;
    b.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup"];
    this.NoteSpawn(GameInstance.GetDynamicEntitySystem().CreateEntity(b), b.position);
    RNLog("tactics: " + rec.Name() + " brings a netrunner escort");
  }

  public func FinishEscape(e: ref<NemesisEscape>) -> Void {
    let game = this.GetGameInstance();
    let core = RealNRAGESystem.Get(game);
    let rec = core.FindRecord(e.recId);
    let npc = e.npc;
    if !IsDefined(rec) || !rec.Active() || !IsDefined(npc) || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
      return;
    }
    let id = npc.GetEntityID();
    let wasHunting = rec.id == this.m_huntRecId;
    core.UnlinkEntity(id);
    GameInstance.GetDynamicEntitySystem().DeleteEntity(id);
    let district = RNStreetSystem.Get(game).CurrentDistrict();
    rec.district = district;
    rec.state = RNState.Waiting();
    rec.hate = RNRules.Clamp(rec.hate + 10, 0, 100);
    rec.origin = RNOrigin.Fought();
    rec.returnAt = core.Now() + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
    rec.AddStory(RNStoryKind.Escaped(), e.cause, district, core.Now(), true, 0);
    // Escaping is surviving, no roll (owner 10:10): the same hardening and adaptation as after a survival roll.
    rec.Nudge(-6, 0, 4);
    this.SurvivalAftermath(core, rec, e.cause, district);
    core.AddEvent(RNEventKind.Escaped(), rec.gang, n"", rec.id, 0, rec.rank, e.cause);
    RNLog("escaped: " + rec.Describe());
    RNNotifyGang(game, rec.gang, rec.Known() + " got away.");
    if RandRange(0, 100) < 60 {
      RNStreetSystem.Get(game).Send(RNTextKind.Taunt(), rec.id, 0, rec.gang);
    }
    if wasHunting {
      this.EndHunt(false);
    } else {
      ArrayRemove(this.m_squadRecIds, rec.id);
    }
  }

  // ---- comebacks ----

  // He comes back with chrome against what nearly killed him (one bit per RNCause).
  private func ApplyAdaptations(npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>) -> Void {
    if rec.adapted == 0 {
      return;
    }
    let stats = GameInstance.GetStatsSystem(npc.GetGame());
    let id = Cast<StatsObjectID>(npc.GetEntityID());
    let r = RNStoryRules.AdaptResist();
    let tough = 1.0;
    if rec.Adapted(RNCause.Gun()) {
      tough += 0.15;
    }
    if rec.Adapted(RNCause.Headshot()) {
      tough += 0.15;
    }
    if tough > 1.0 {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, tough));
    }
    if rec.Adapted(RNCause.Blade()) || rec.Adapted(RNCause.Blunt()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.MeleeResistance, gameStatModifierType.Additive, r));
    }
    if rec.Adapted(RNCause.Fire()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ThermalResistance, gameStatModifierType.Additive, r));
    }
    if rec.Adapted(RNCause.Shock()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ElectricResistance, gameStatModifierType.Additive, r));
    }
    if rec.Adapted(RNCause.Toxin()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ChemicalResistance, gameStatModifierType.Additive, r));
    }
    if rec.Adapted(RNCause.Hack()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.QuickhackResistance, gameStatModifierType.Additive, r));
    }
    if rec.Adapted(RNCause.Explosion()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ExplosionResistance, gameStatModifierType.Additive, r));
    }
    // Came back from a burned-out jack-in with the ICE rebuilt around their head: hard to hack and to shock.
    if rec.Adapted(RNCause.Burnout()) {
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.QuickhackResistance, gameStatModifierType.Additive, r));
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.ElectricResistance, gameStatModifierType.Additive, r));
    }
    RNLog("adaptations for " + rec.Name() + ": " + ToString(rec.adapted));
  }

  // ---- the hierarchy (a pyramid: no climbing without an empty seat) ----

  // He survived V: up one rank, with new chrome, if a seat there is empty.
  private func ClimbIfSeat(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>) -> Bool {
    if !RNRules.CanRankUp(rec.rank, core.CountAt(rec.gang, rec.rank + 1)) {
      if rec.rank < RNRules.MaxRank() {
        RNLog("hierarchy: " + rec.Name() + " stays " + RNRules.Title(rec.gang, rec.rank) + ", no seat above");
      }
      return false;
    }
    rec.rank += 1;
    this.Rechrome(rec);
    RNLog("hierarchy: " + rec.Name() + " climbs to " + RNRules.Title(rec.gang, rec.rank));
    return true;
  }

  // Who steps up into an empty seat: the member of the rank below with the most merit (RNRules.Merit: hatred for V
  // and renown from the gang's wars), then the longest-serving.
  private func BestBelow(core: ref<RealNRAGESystem>, gang: CName, rank: Int32, opt skip: Int32) -> ref<NemesisRecord> {
    let best: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank - 1 && r.state != RNState.Hunting() && r.id != skip {
        let m = RNRules.Merit(r.hate, r.renown);
        let bm = IsDefined(best) ? RNRules.Merit(best.hate, best.renown) : -1;
        if !IsDefined(best) || m > bm || (m == bm && r.id < best.id) {
          best = r;
        }
      }
    }
    return best;
  }

  // A seat at this rank is empty: the best of the rank below steps up, which empties his seat, and so on down.
  // Rank 1 is topped up with a new recruit by EnsureRoster.
  // Returns who took the seat at `rank` (null if nobody did).
  public func FillSeat(core: ref<RealNRAGESystem>, gang: CName, rank: Int32, opt skip: Int32) -> ref<NemesisRecord> {
    let first: ref<NemesisRecord>;
    let r = rank;
    while r >= 2 && core.CountAt(gang, r) < RNRules.Seats(r) {
      let up = this.BestBelow(core, gang, r, skip);
      if !IsDefined(up) {
        return first;
      }
      if !IsDefined(first) {
        first = up;
      }
      up.rank = r;
      this.Rechrome(up);
      if r == RNRules.MaxRank() {
        // A new head rolls the two signature moves they keep for life (Core/Signature.reds).
        RNSignature.Ensure(up);
      }
      RNLog("hierarchy: " + up.Name() + " steps up to " + RNRules.Title(gang, r));
      core.AddEvent(RNEventKind.StepUp(), gang, n"", up.id, 0, r);
      if up.hate > 0 {
        RNNotifyGang(this.GetGameInstance(), gang, up.Nick() + " takes the empty seat: now " + RNRules.Title(gang, r) + ".");
      }
      if up.HasHistory() {
        up.AddStory(RNStoryKind.Promoted(), 0, up.district, core.Now(), true, r);
      }
      r -= 1;
    }
    return first;
  }

  // Every gang has a full hierarchy: generated the first time, kept full afterwards. Saves from before the pyramid
  // may have too many at a rank: the ones with the least quarrel with V go down a rank.
  // Public so the gang screen can run it on opening: the hierarchy is always full by the time the player looks.
  public func EnsureRoster(core: ref<RealNRAGESystem>) -> Void {
    for gang in RNRules.NemesisFactions() {
      let made = 0;
      // One pass over the records per gang, kept up to date below (was a full pass per CountAt, ~140 per tick).
      let counts = core.SeatCounts(gang);
      let rank = RNRules.MaxRank();
      while rank >= 2 {
        while counts[rank] > RNRules.Seats(rank) {
          let low: ref<NemesisRecord>;
          for r in core.Records() {
            if r.Active() && !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank && r.state != RNState.Hunting() {
              if !IsDefined(low) || r.hate < low.hate {
                low = r;
              }
            }
          }
          if !IsDefined(low) {
            break;
          }
          low.rank -= 1;
          counts[rank] -= 1;
          counts[rank - 1] += 1;
          RNLog("hierarchy: " + low.Name() + " moved down to " + RNRules.Title(gang, low.rank) + " (too many at rank " + ToString(rank) + ")");
        }
        while counts[rank] < RNRules.Seats(rank) {
          if !IsDefined(core.NewMember(gang, rank)) {
            break;
          }
          counts[rank] += 1;
          made += 1;
        }
        rank -= 1;
      }
      // Never more than BaseRecruits() at the bottom either (owner 2026-12-10: a save had 17 Tyger Claws greys,
      // because every ganger V crossed joined at rank 1 with no limit). The extra ones wait off the ladder.
      if counts[1] > RNRules.BaseRecruits() {
        counts[1] -= this.TrimRecruits(core, gang, counts[1] - RNRules.BaseRecruits());
      }
      if counts[1] < RNRules.BaseRecruits() {
        this.TakeFromQueue(core, gang);
        counts[1] = core.CountAt(gang, 1);
      }
      while counts[1] < RNRules.BaseRecruits() {
        if !IsDefined(core.NewMember(gang, 1)) {
          break;
        }
        counts[1] += 1;
        made += 1;
      }
      if made > 0 {
        RNLog("hierarchy: " + RNRules.FactionName(gang) + " +" + ToString(made) + " members");
      }
    }
  }

  // Takes up to `extra` members off a full bottom rank and puts them on the waiting list (queued, off the ladder: they
  // keep their grudge and may still hunt, and take the next free bottom seat). Kept: whoever has a story with V, is a
  // tracked lead, or has the most merit. Never someone hunting, in the world right now, a hostage or a test record.
  // Returns how many were moved.
  private func TrimRecruits(core: ref<RealNRAGESystem>, gang: CName, extra: Int32) -> Int32 {
    let moved = 0;
    while moved < extra {
      let low: ref<NemesisRecord>;
      let lowScore = 0;
      for r in core.Records() {
        if r.ServesIn(gang) && r.rank == 1 && r.state != RNState.Hunting() && !core.IsLive(r.id) && !r.IsHostage() {
          let score = RNRules.Merit(r.hate, r.renown) + (ArraySize(r.story) > 0 ? 1000 : 0) + (r.exposed ? 500 : 0);
          if !IsDefined(low) || score < lowScore || (score == lowScore && r.id > low.id) {
            low = r;
            lowScore = score;
          }
        }
      }
      if !IsDefined(low) {
        break;
      }
      low.queued = true;
      low.waitlisted = true;
      moved += 1;
      RNLog("hierarchy: " + low.Name() + " waits off the ladder (" + RNRules.FactionName(gang) + " bottom rank full)");
    }
    return moved;
  }

  // Someone V handed over waits in the queue until the bottom rank has room, then joins it, with a message every time.
  // Someone only waiting for room (waitlisted) joins quietly.
  private func TakeFromQueue(core: ref<RealNRAGESystem>, gang: CName) -> Void {
    while core.CountAt(gang, 1) < RNRules.BaseRecruits() {
      let next: ref<NemesisRecord>;
      for r in core.Records() {
        if r.alive && r.queued && Equals(r.gang, gang) && !r.crew && r.state != RNState.Hunting() && (!IsDefined(next) || r.id < next.id) {
          next = r;
        }
      }
      if !IsDefined(next) {
        return;
      }
      next.queued = false;
      if next.waitlisted {
        next.waitlisted = false;
        RNLog("queue: " + next.Name() + " takes a free " + RNRules.FactionName(gang) + " bottom seat");
      } else {
        core.AddEvent(RNEventKind.StepUp(), gang, n"", next.id, 0, 1);
        RNNotifyGang(this.GetGameInstance(), gang, next.Nick() + " has a place again: back with the " + RNRules.FactionName(gang) + " as " + RNRules.Title(gang, 1) + ", still hating V.");
        RNLog("queue: " + next.Name() + " joins the " + RNRules.FactionName(gang) + " bottom rank");
      }
    }
  }

  // ---- off-screen life (Phase 3) ----

  // Every RNRules.WorldTickHours game hours, each faction may feud with a rival, lose a member to an NCPD arrest
  // or lose one to other causes. Long absences are caught up a few ticks at a time.
  private func WorldTick(core: ref<RealNRAGESystem>) -> Void {
    let now = core.Now();
    let step = RNRules.WorldTickHours() * RNRules.Hour();
    if core.LastLossRoll() == 0.0 {
      core.SetLastLossRoll(now);
      return;
    }
    let ticks = 0;
    let slowStep = RNRules.SlowHours() * RNRules.Hour();
    while now - core.LastLossRoll() >= step && ticks < 24 {
      let before = core.LastLossRoll();
      core.SetLastLossRoll(before + step);
      // Once per SlowHours the slow things turn too.
      let slow = FloorF((before + step) / slowStep) > FloorF(before / slowStep);
      // Self-correcting pace (owner 20:43): few events in the last 6 hours -> chances up by half; a flood -> halved.
      let slices = this.PacedSlices(core, before + step);
      for f in RNRules.NemesisFactions() {
        this.FactionTurn(core, f, slices);
      }
      RNWorldSim.Turn(this, core, this.GetGameInstance(), slow, slices);
      if slow {
        this.InformantTips(core);
        RNLivingCity.Get(this.GetGameInstance()).ContractTurn(core, false);
        RNLivingCity.Get(this.GetGameInstance()).NcpdTurn(core);
        RNLivingCity.Get(this.GetGameInstance()).CrackdownTurn(core);
        RNStreetSystem.Get(this.GetGameInstance()).DriftTurn();
        this.HeatTurn(core);
      }
      ticks += 1;
    }
    if now - core.LastLossRoll() >= step {
      core.SetLastLossRoll(now);
    }
  }

  // The slices for this hour: normally EventSlices; a quiet stretch makes events more likely, a busy one less, so the
  // 6-hour average holds without long droughts or bursts. Events V caused (messages, tips) do not count.
  private func PacedSlices(core: ref<RealNRAGESystem>, at: Float) -> Int32 {
    let n = 0;
    for e in core.Events() {
      if at - e.time <= RNRules.SlowHours() * RNRules.Hour() && at >= e.time && e.kind != RNEventKind.Message() && e.kind != RNEventKind.Tip()
        && e.kind != RNEventKind.Headline() {
        n += 1;
      }
    }
    let slices = RNRules.EventSlices();
    if n < RNRules.QuietEvents() {
      slices = slices * 2 / 3;
    } else if n >= RNRules.BusyEvents() {
      slices = slices * 2;
    }
    return slices;
  }

  private func FactionTurn(core: ref<RealNRAGESystem>, f: CName, slices: Int32) -> Void {
    let roll = RandRange(0, 100 * slices);
    // Factions at war fight twice as often (Phase 3).
    let enemies = RNTurfSystem.Get(this.GetGameInstance()).Enemies(f);
    let atWar = ArraySize(enemies) > 0;
    if roll < RNRules.FeudPercent() || (atWar && roll < 2 * RNRules.FeudPercent()) {
      let foe = RNWorldSim.FeudTarget(core, f, this.GetGameInstance());
      if NotEquals(foe, n"") {
        this.Feud(core, f, foe);
      }
      return;
    }
    roll -= RNRules.FeudPercent();
    if roll < RNRules.ArrestPercent() && !Equals(f, n"NCPD") && !Equals(f, n"Arasaka") && !Equals(f, n"Militech") {
      let who = this.RandomMember(core, f, 1, true);
      if IsDefined(who) {
        this.Remove(core, who, RNFate.Arrested());
        core.AddEvent(RNEventKind.Arrest(), f, n"NCPD", who.id, 0, who.rank);
      }
      return;
    }
    roll -= RNRules.ArrestPercent();
    if roll < RNRules.OtherDeathPercent() {
      let who = this.RandomMember(core, f, 2, true);
      if IsDefined(who) {
        this.Remove(core, who, RNFate.DiedOffscreen());
        core.AddEvent(RNEventKind.Died(), f, n"", who.id, 0, who.rank);
      }
    }
  }

  // Two members of rival factions meet. The higher rank usually wins; the winner gains renown, the loser is beaten
  // or killed. Nemeses who are hunting V right now stay out of it.
  private func Feud(core: ref<RealNRAGESystem>, a: CName, b: CName) -> Void {
    let x = this.RandomMember(core, a, 1, false);
    let y = this.RandomMember(core, b, 1, false);
    if !IsDefined(x) || !IsDefined(y) {
      return;
    }
    let xWins = RandRange(0, 100) < 50 + 10 * (x.rank - y.rank);
    let winner = xWins ? x : y;
    let loser = xWins ? y : x;
    winner.renown += loser.rank;
    winner.Nudge(2, 0, 3);
    loser.Nudge(0, -2, -3);
    // A head who would die here still gets his survival roll, as he would against V.
    // V's story keeps its characters: someone with history with V rarely dies in someone else's fight.
    let killed = RandRange(0, 100) < (loser.HasHistory() ? RNRules.FeudKillPercentStory() : RNRules.FeudKillPercent());
    if killed && RNRules.IsBossRank(loser.rank) && RandRange(0, 100) < RNRules.BossSurvivePercent() {
      killed = false;
      loser.scars += 1;
      RNLog("feud: " + loser.Name() + " should have died but survived (head's survival roll)");
    }
    RNWorldSim.OnFeud(RNTurfSystem.Get(this.GetGameInstance()), winner.gang, loser.gang, killed);
    if killed {
      core.AddEvent(RNEventKind.FeudKill(), winner.gang, loser.gang, winner.id, loser.id, loser.rank);
      this.Remove(core, loser, RNFate.KilledInFeud());
      RNWorldSim.OnDeath(core, loser, winner.gang, this.GetGameInstance());
    } else {
      core.AddEvent(RNEventKind.FeudWon(), winner.gang, loser.gang, winner.id, loser.id, loser.rank);
    }
    RNLog("feud: " + winner.Name() + " (" + RNRules.FactionName(winner.gang) + ") beat " + loser.Name()
      + " (" + RNRules.FactionName(loser.gang) + ")" + (loser.alive ? "" : ", who died"));
    if winner.hate > 0 {
      RNNotifyGang(this.GetGameInstance(), winner.gang, winner.Nick() + " is making a name: beat " + loser.Nick() + " of the " + RNRules.FactionName(loser.gang) + ".");
    } else if !loser.alive && loser.hate > 0 {
      RNNotifyGang(this.GetGameInstance(), loser.gang, loser.Nick() + " is dead, killed by the " + RNRules.FactionName(winner.gang) + ".");
    }
  }

  // A living member of the faction at minRank or above who isn't hunting V (noGrudge: only those who never met V).
  private func RandomMember(core: ref<RealNRAGESystem>, f: CName, minRank: Int32, noGrudge: Bool) -> ref<NemesisRecord> {
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && !RNRules.IsBossRank(r.rank) && Equals(r.gang, f) && r.rank >= minRank && r.state != RNState.Hunting()
        && (!noGrudge || (r.hate == 0 && !r.HasHistory())) {
        ArrayPush(pool, r);
      }
    }
    if ArraySize(pool) == 0 {
      return null;
    }
    return pool[RandRange(0, ArraySize(pool))];
  }

  // For the off-screen world (RNWorldSim).
  public func RemoveMember(core: ref<RealNRAGESystem>, r: ref<NemesisRecord>, fate: Int32) -> Void {
    this.Remove(core, r, fate);
  }

  public func RechromeMember(r: ref<NemesisRecord>) -> Void {
    this.Rechrome(r);
  }

  public func Game() -> GameInstance {
    return this.GetGameInstance();
  }

  // He leaves the hierarchy; his seat opens and the rank below steps up.
  private func Remove(core: ref<RealNRAGESystem>, r: ref<NemesisRecord>, fate: Int32) -> Void {
    r.alive = false;
    r.state = RNState.Dead();
    r.fate = fate;
    RNLog("hierarchy: " + r.Name() + " (" + RNRules.Title(r.gang, r.rank) + ") " + RNFate.Label(fate));
    // The seat stays empty for a while before anyone moves up (ExpireSeats).
    r.seatHeldUntil = core.Now() + RNStoryRules.VacancyHours() * RNRules.Hour();
  }

  // A ranked member with no quarrel with V dies off-screen (headOnly: the head of the gang, for the dev key).
  private func LoseOffscreen(core: ref<RealNRAGESystem>, gang: CName, headOnly: Bool) -> Bool {
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && Equals(r.gang, gang) && r.rank >= 2 && r.state != RNState.Hunting()
        && (headOnly ? r.rank == RNRules.MaxRank() : (r.hate == 0 && !RNRules.IsBossRank(r.rank))) {
        ArrayPush(pool, r);
      }
    }
    if ArraySize(pool) == 0 {
      return false;
    }
    let gone = pool[RandRange(0, ArraySize(pool))];
    core.AddEvent(RNEventKind.Died(), gang, n"", gone.id, 0, gone.rank);
    this.Remove(core, gone, RNFate.DiedOffscreen());
    if headOnly {
      this.ExpireSeat(core, gone); // dev key: open the seats now
    }
    return true;
  }

  // Dev key: a world tick right now (every faction rolls for feuds, arrests and deaths).
  public func WorldTickNow() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let evBefore = core.Events();
    let before = ArraySize(evBefore);
    for f in RNRules.NemesisFactions() {
      this.FactionTurn(core, f, 1);
    }
    RNWorldSim.Turn(this, core, this.GetGameInstance(), true, 1);
    this.HeatTurn(core);
    this.InformantTips(core);
    let evAfter = core.Events();
    let after = ArraySize(evAfter);
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: the streets moved on (" + ToString(Max(0, after - before)) + " new events).");
  }

  // Dev key (Phase 3): the faction that hates V most goes to war with its first rival, then the world moves on a turn.
  public func DevWar() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let gang = this.AngriestFaction(core);
    let rivals = RNRules.Rivals(gang);
    if ArraySize(rivals) == 0 {
      return;
    }
    let r = RNTurfSystem.Get(this.GetGameInstance()).Relation(gang, rivals[0]);
    // The owner 13:25: pressing the key only said "0 new events". The war is declared at once now, and the notice says which.
    r.value = RNTurfRules.WarAt() - 5;
    r.war = true;
    r.since = RealNRAGESystem.Get(this.GetGameInstance()).Now();
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: " + RNRules.FactionName(gang) + " and " + RNRules.FactionName(rivals[0]) + " are at war now.");
    RNLog("dev war: " + NameToString(gang) + " vs " + NameToString(rivals[0]));
  }

  // The owner 20:57: backup, squad and crew placed a few metres off a spawn point were off the navmesh, so some hung in the air.
  // Every offset spawn position is snapped onto the walkable navmesh (within 6 m); if there is none, the original point is used.
  // A spot about rad metres from centre at angle ang, on the navmesh and at least 1.5 m from every spot in taken.
  // Tries eight angles (and a wider ring), then the bare ring point: never the centre itself.
  private func SpreadSpot(centre: Vector4, ang: Float, rad: Float, taken: array<Vector4>) -> Vector4 {
    let k = 0;
    while k < 8 {
      let a = ang + Cast<Float>(k) * 0.785;
      let r = rad + Cast<Float>(k / 4) * 1.5;
      let c = centre;
      c.X += r * CosF(a);
      c.Y += r * SinF(a);
      let s = this.Snap(c, centre);
      let clear = true;
      for t in taken {
        if Vector4.Distance(s, t) < 1.5 {
          clear = false;
        }
      }
      if clear {
        return s;
      }
      k += 1;
    }
    let p = centre;
    p.X += rad * CosF(ang);
    p.Y += rad * SinF(ang);
    RNLog("spawn: no clear navmesh spot round the group, using the ring point");
    return p;
  }

  // A hunt member's spawn place next to the hunt's spot: kept when V cannot see it (behind a wall, or behind V) and it
  // is at least Spawn.HuntMinDistance from V; otherwise the ring round the spot is tried again for such a place, then
  // one a few metres further from V. Nobody appears in V's view or close to V (owner: visible pop-in is a failure).
  // Last resort: the place as it was, logged.
  private func HiddenPlace(p: Vector4, spot: Vector4, taken: array<Vector4>) -> Vector4 {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) || this.HiddenFar(player, p) {
      return p;
    }
    let k = 0;
    while k < 8 {
      let a = Cast<Float>(k) * 0.785;
      let c = spot;
      c.X += 3.5 * CosF(a);
      c.Y += 3.5 * SinF(a);
      let s = this.Snap(c, spot);
      let clear = Vector4.Distance(s, spot) >= 1.5;
      for t in taken {
        if Vector4.Distance(s, t) < 1.5 {
          clear = false;
        }
      }
      if clear && this.HiddenFar(player, s) {
        return s;
      }
      k += 1;
    }
    let dir = spot - player.GetWorldPosition();
    dir.Z = 0.0;
    dir.W = 0.0;
    dir = Vector4.Normalize(dir);
    let far = this.Snap(new Vector4(spot.X + dir.X * 4.0, spot.Y + dir.Y * 4.0, spot.Z, 1.0), spot);
    if Vector4.Distance(far, spot) >= 1.5 && this.HiddenFar(player, far) {
      return far;
    }
    RNLog("spawn: no hidden place " + FloatToStringPrec(RNSpawnSpot.HuntMinDistance(), 0) + " m+ round the spot for a hunt member, using "
      + FloatToStringPrec(Vector4.Distance(p, player.GetWorldPosition()), 0) + " m, " + RNSpawnSpot.SightWord(game, player, p));
    return p;
  }

  // V cannot see the place and it is at least the hunt minimum from V.
  private func HiddenFar(player: ref<PlayerPuppet>, p: Vector4) -> Bool {
    return Vector4.Distance(p, player.GetWorldPosition()) >= RNSpawnSpot.HuntMinDistance()
      && NotEquals(RNSpawnSpot.SightWord(this.GetGameInstance(), player, p), "IN VIEW");
  }

  // A place behind the spot, further from V by back metres and side metres to the side, hidden as HiddenPlace
  // (netrunners, snipers and escorts hang back).
  private func BackPlace(spot: Vector4, back: Float, side: Float) -> Vector4 {
    let pl = GetPlayer(this.GetGameInstance());
    let dir = IsDefined(pl) ? spot - pl.GetWorldPosition() : new Vector4(-1.0, -0.6, 0.0, 0.0);
    dir.Z = 0.0;
    dir.W = 0.0;
    dir = Vector4.Normalize(dir);
    let across = new Vector4(-dir.Y, dir.X, 0.0, 0.0);
    let want = new Vector4(spot.X + dir.X * back + across.X * side, spot.Y + dir.Y * back + across.Y * side, spot.Z, 1.0);
    let none: array<Vector4>;
    return this.HiddenPlace(this.Snap(want, spot), spot, none);
  }

  // Remembers where a hunt member was put, for the spawn log line (LogHuntSpawn).
  private func NoteSpawn(id: EntityID, p: Vector4) -> EntityID {
    ArrayPush(this.m_huntIds, id);
    ArrayPush(this.m_huntSpawnAt, p);
    return id;
  }

  // One line per hunt: every member's distance from V and whether V could see the place.
  private func LogHuntSpawn(rec: ref<NemesisRecord>) -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return;
    }
    let v = player.GetWorldPosition();
    let line = "";
    let near = 99999.0;
    for p in this.m_huntSpawnAt {
      let d = Vector4.Distance(p, v);
      near = MinF(near, d);
      line += (NotEquals(line, "") ? ", " : "") + FloatToStringPrec(d, 0) + " m " + RNSpawnSpot.SightWord(game, player, p);
    }
    RNLog("hunt spawn: " + rec.Name() + "'s " + ToString(ArraySize(this.m_huntSpawnAt)) + " on foot (min " + FloatToStringPrec(RNSpawnSpot.HuntMinDistance(), 0)
      + " m), nearest " + FloatToStringPrec(near, 0) + " m: " + line);
  }

  private func Snap(p: Vector4, fallback: Vector4) -> Vector4 {
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let r = nav.FindPointInSphereOnlyHumanNavmesh(p, 6.0, NavGenAgentSize.Human, false);
    // The owner 20:33: three gangers spawned on an overhang beside a bridge that V could not reach without parkour. A
    // snapped point must be about level with the spot, under the same kind of cover, and a short walk from it.
    if Equals(r.status, worldNavigationRequestStatus.OK) && AbsF(r.point.Z - fallback.Z) < 2.0
      && Equals(RNSpawnSpot.Covered(this.GetGameInstance(), r.point), RNSpawnSpot.Covered(this.GetGameInstance(), fallback)) {
      let path = nav.CalculatePathOnlyHumanNavmesh(r.point, fallback, NavGenAgentSize.Human, 2.0);
      if IsDefined(path) && ArraySize(path.path) >= 2 && path.CalculateLength() <= Vector4.Distance(r.point, fallback) * 2.0 + 6.0
        && !RNSpawnSpot.OnRoad(this.GetGameInstance(), r.point) {
        return r.point;
      }
    }
    return fallback;
  }

  // Real seconds (the engine clock): the pacing gaps are in real time, not game time, which runs several times faster.
  private func RealNow() -> Float {
    return EngineTime.ToFloat(GameInstance.GetEngineTime(this.GetGameInstance()));
  }

  // Dev key (owner 20:48): a text from a vendor V knows, using the longest wording, to check size, wrapping and sound.
  public func DevText() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let people = street.People();
    if ArraySize(people) == 0 {
      RNNotify(this.GetGameInstance(), "RealNRAGE dev: visit a vendor first, so there is someone to text.");
      return;
    }
    let pool = RNDialogue.Lines(RNLines.TextFavour());
    let longest = 0;
    let i = 0;
    while i < ArraySize(pool) {
      if StrLen(pool[i]) > StrLen(pool[longest]) {
        longest = i;
      }
      i += 1;
    }
    street.SendVariant(RNTextKind.Favour(), 0, people[RandRange(0, ArraySize(people))].id, this.AngriestFaction(core), longest);
  }

  // Dev key: a street group of a local faction turns up near V now (replacing one already out).
  // Dev key (rn_dev_drive / rn_dev_drive_bike): a gang car or bike with a driver spawns on the nearest road and is told to
  // drive to V. Everything is logged ("drive test: ...") so the next steps (gangs arriving by vehicle, bikes in traffic)
  // can rest on what the game really does. Not part of play.
  // A point on a road near `centre`. The police system's nearest-road info is empty unless the police are active
  // (log 14:10: "no road point near V" while V stood on a road), so this probes the game's traffic lanes instead:
  // short paths in a ring around the centre, and the nearest place one of them crosses a lane is on a road.
  // Unverified in game: every outcome is logged ("road:").
  private func RoadNear(centre: Vector4, minR: Float, hidden: Bool, out pt: Vector4) -> Bool {
    let sys = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let player = GetPlayer(this.GetGameInstance());
    if minR <= 0.0 && !hidden && IsDefined(sys) && IsDefined(player) && Vector4.Distance(centre, player.GetWorldPosition()) < 5.0 {
      let road: NearestRoadFromPlayerInfo;
      sys.GetNearestRoadFromPlayerInfo(road);
      if !Vector4.IsXYZZero(road.point) && road.pathLength >= 0.0 {
        pt = road.point;
        RNLog("road: from the prevention system");
        return true;
      }
    }
    let traffic = GameInstance.GetTrafficSystem(this.GetGameInstance());
    if !IsDefined(traffic) {
      RNLog("road: no traffic system");
      return false;
    }
    // Each probe is a 25 m path starting minR from the centre, so nothing is found nearer than that (log 14:30: with
    // V standing on the road the car was put on top of V and sank into the ground). Starting angle is random, and
    // with `hidden` (owner 14:46) only lane points V cannot see appear (behind V or behind a wall) are kept, like
    // the spots for hunters (Core/SpawnSpot.reds); one of the valid ones is picked at random.
    let radii = [0.0, 25.0, 50.0];
    let seen = 0;
    for r in radii {
      let found: array<Vector4>;
      let start = RandRangeF(0.0, 30.0);
      let k = 0;
      while k < 12 {
        let ang = start + Cast<Float>(k) * 30.0;
        let near = minR + r;
        let far = new Vector4(centre.X + (near + 25.0) * CosF(Deg2Rad(ang)), centre.Y + (near + 25.0) * SinF(Deg2Rad(ang)), centre.Z, 1.0);
        let from = new Vector4(centre.X + near * CosF(Deg2Rad(ang)), centre.Y + near * SinF(Deg2Rad(ang)), centre.Z, 1.0);
        let path: array<Vector4>;
        ArrayPush(path, from);
        ArrayPush(path, far);
        let hit: Vector4;
        if traffic.IsPathIntersectingWithTraffic(path, 1.0, hit) && !Vector4.IsXYZZero(hit) {
          seen += 1;
          if !hidden || (IsDefined(player) && Vector4.Distance(hit, player.GetWorldPosition()) >= RNSpawnSpot.CarSpawnDistance() && RNSpawnSpot.Ok(this.GetGameInstance(), player, hit, false)) {
            ArrayPush(found, hit);
          }
        }
        k += 1;
      }
      if hidden && ArraySize(found) > 1 && IsDefined(player) {
        // Prefer lane points not far beyond the spawn distance: cars started 105+ m out stalled after a few metres
        // in the test (the AI driver gets no path that far from V).
        let nearer: array<Vector4>;
        for f in found {
          if Vector4.Distance(f, player.GetWorldPosition()) <= RNSpawnSpot.CarSpawnDistance() + 25.0 {
            ArrayPush(nearer, f);
          }
        }
        if ArraySize(nearer) > 0 {
          found = nearer;
        }
      }
      if ArraySize(found) > 0 {
        pt = found[RandRange(0, ArraySize(found))];
        RNLog("road: traffic lane " + FloatToStringPrec(Vector4.Distance(centre, pt), 0) + " m away (" + ToString(ArraySize(found)) + " usable)");
        return true;
      }
    }
    RNLog("road: none " + (hidden ? "out of sight " : "") + "(" + ToString(seen) + " lane crossings seen)");
    return false;
  }

  // ---- vehicles that bring people (owner 14:46): hunters, clash rivals, and gangs on the road ----

  private func WantsVehicle(core: ref<RealNRAGESystem>, key: String, fallback: Int32) -> Bool {
    return core.VehiclesOn() && RandRange(0, 100) < RNData.Int(key, fallback);
  }

  private func VehicleSlot(i: Int32, bike: Bool) -> CName {
    if bike || i == 0 {
      return VehicleComponent.GetDriverSlotName();
    }
    if i == 1 {
      return n"seat_front_right";
    }
    return i == 2 ? n"seat_back_left" : n"seat_back_right";
  }

  // A vehicle appears on the lane point and carries ids (mounted by TickArrivals). The people were already created at
  // the lane. mode: 0 to V, 1 to dest (a place), 2 gang traffic.
  // Seats a vehicle record really has (its data package's seat set); 4 if the game does not say.
  private func SeatsOf(id: TweakDBID) -> Int32 {
    let rec = TweakDBInterface.GetVehicleRecord(id);
    if !IsDefined(rec) {
      return 4;
    }
    let pack = rec.VehDataPackage();
    if !IsDefined(pack) {
      return 4;
    }
    let set = pack.VehSeatSet();
    if !IsDefined(set) {
      return 4;
    }
    let seats: array<wref<VehicleSeat_Record>>;
    set.VehSeats(seats);
    return ArraySize(seats) > 0 ? ArraySize(seats) : 4;
  }

  private func BeginArrival(ids: array<EntityID>, lane: Vector4, dest: Vector4, gang: CName, tag: CName, mode: Int32, opt bike: Bool, opt vehicle: TweakDBID, opt carNo: Int32) -> ref<RNArrival> {
    if ArraySize(ids) == 0 {
      return null;
    }
    let a = new RNArrival();
    let rest: array<EntityID>;
    a.bike = ArraySize(ids) == 1 && (bike || (!TDBID.IsValid(vehicle) && RandRange(0, 100) < 35));
    let b = new DynamicEntitySpec();
    if TDBID.IsValid(vehicle) {
      b.recordID = vehicle;
    } else if a.bike {
      b.recordID = RNData.Bike(gang);
    } else {
      // A car with a seat for everyone (owner 15:12: a third hunter had no seat in a two-seater and floated): the cars
      // that seat them all, one at random; if none does, the first ones that fit ride and the rest are not spawned.
      let cars = RNData.Cars(gang);
      let fit: array<TweakDBID>;
      for c in cars {
        if this.SeatsOf(c) >= ArraySize(ids) {
          ArrayPush(fit, c);
        }
      }
      if ArraySize(fit) > 0 {
        b.recordID = fit[RandRange(0, ArraySize(fit))];
      } else {
        // None seats them all (owner 16:04: "what about 2 cars?"): the biggest car takes the first riders, a second car of
        // the same model follows from further back on the same road for the rest, both out of sight.
        let bestCar = cars[0];
        for c in cars {
          if this.SeatsOf(c) > this.SeatsOf(bestCar) {
            bestCar = c;
          }
        }
        b.recordID = bestCar;
        let seats = this.SeatsOf(bestCar);
        while ArraySize(ids) > seats && seats > 0 {
          ArrayPush(rest, ids[ArraySize(ids) - 1]);
          ArrayErase(ids, ArraySize(ids) - 1);
        }
        RNLog("vehicle: no car with " + ToString(seats + 1) + "+ seats for " + NameToString(gang) + ": " + ToString(ArraySize(ids)) + " ride in the first car, " + ToString(ArraySize(rest)) + " follow in a second");
      }
    }
    // Never more riders than the car seats, whichever way it was picked (test run 9, 2026-12-09: a follow-up car of the
    // same 2-seat model was given 4 of 5 riders; the rest stood at the lane and walked in, some in sight). The rest go
    // in the next car; after the third car anyone left walks in from the lane, out of sight and far off.
    let cap = a.bike ? 1 : Min(4, this.SeatsOf(b.recordID));
    if ArraySize(ids) > cap && cap > 0 && ArraySize(rest) == 0 {
      while ArraySize(ids) > cap {
        ArrayInsert(rest, 0, ids[ArraySize(ids) - 1]);
        ArrayErase(ids, ArraySize(ids) - 1);
      }
      RNLog("vehicle: " + TDBID.ToStringDEBUG(b.recordID) + " seats " + ToString(cap) + ": " + ToString(ArraySize(rest)) + " go in the next car");
    }
    b.position = new Vector4(lane.X, lane.Y, lane.Z + 0.5, 1.0);
    b.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(dest - lane), new Vector4(0.0, 0.0, 1.0, 0.0));
    b.persistState = false;
    b.persistSpawn = false;
    b.tags = [n"RealNRAGE", tag];
    a.car = GameInstance.GetDynamicEntitySystem().CreateEntity(b);
    let max = a.bike ? 1 : 4;
    let n = 0;
    for id in ids {
      if n < max {
        ArrayPush(a.riders, id);
      }
      n += 1;
    }
    a.dest = dest;
    a.mode = mode;
    a.gang = gang;
    a.at = this.RealNow();
    if mode == 1 {
      ArrayPush(this.m_clashIds, a.car);
    }
    ArrayPush(this.m_arrivals, a);
    this.ScheduleArrivals();
    RNLog("vehicle: " + (a.bike ? "bike" : "car") + " " + TDBID.ToStringDEBUG(b.recordID) + " (" + ToString(this.SeatsOf(b.recordID)) + " seats) for " + ToString(ArraySize(a.riders)) + " (" + (mode == 0 ? "to V" : (mode == 1 ? "to a street group" : (mode == 3 ? "civilian traffic" : (mode == 4 ? "NCPD patrol" : "gang traffic")))) + ", "
      + NameToString(gang) + "), " + FloatToStringPrec(Vector4.Distance(lane, dest), 0) + " m out, " + FloatToStringPrec(Vector4.Distance(lane, GetPlayer(this.GetGameInstance()).GetWorldPosition()), 0) + " m from V"
      + ", unseen " + ToString(RNSpawnSpot.OutOfSight(this.GetGameInstance(), GetPlayer(this.GetGameInstance()), lane))
      + ", behind V " + ToString(RNSpawnSpot.Behind(GetPlayer(this.GetGameInstance()), lane)));
    if ArraySize(rest) > 0 {
      if carNo >= 2 {
        RNLog("vehicle: no more cars after the third, " + ToString(ArraySize(rest)) + " walk in from the lane, " + FloatToStringPrec(Vector4.Distance(lane, GetPlayer(this.GetGameInstance()).GetWorldPosition()), 0) + " m from V");
      } else {
        let back = Vector4.Normalize(lane - dest);
        let lane2 = new Vector4(lane.X + back.X * 18.0, lane.Y + back.Y * 18.0, lane.Z, 1.0);
        this.BeginArrival(rest, lane2, dest, gang, tag, mode, false, b.recordID, carNo + 1);
      }
    }
    return a;
  }

  private func ScheduleArrivals() -> Void {
    if this.m_arrTick {
      return;
    }
    this.m_arrTick = true;
    let cb = new RNArrivalTick();
    cb.director = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, 1.0, false);
  }

  // The most riders a car of this gang seats (4 if the game does not say).
  private func MaxSeats(gang: CName) -> Int32 {
    let best = 0;
    for c in RNData.Cars(gang) {
      best = Max(best, this.SeatsOf(c));
    }
    return best > 0 ? best : 4;
  }

  public func TickArrivals() -> Void {
    this.m_arrTick = false;
    if ArraySize(this.m_cullIds) > 0 && this.RealNow() >= this.m_cullAt {
      for cid in this.m_cullIds {
        GameInstance.GetDynamicEntitySystem().DeleteEntity(cid);
      }
      ArrayClear(this.m_cullIds);
    }
    let keep: array<ref<RNArrival>>;
    for a in this.m_arrivals {
      if !this.StepArrival(a) {
        ArrayPush(keep, a);
      }
    }
    this.m_arrivals = keep;
    if ArraySize(this.m_arrivals) > 0 {
      this.ScheduleArrivals();
    }
  }

  // The owner 23:58: gangers who got out of a car (or never got in) stood on the road. If one is on a road and not in
  // combat, it walks to the nearest walkable point off the road. Logged.
  private func MoveOffRoad(npc: ref<ScriptedPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let game = this.GetGameInstance();
    let pos = npc.GetWorldPosition();
    if !RNSpawnSpot.OnRoad(game, pos) {
      return;
    }
    let dest: Vector4;
    if !RNSpawnSpot.OffRoadPoint(game, pos, dest) {
      RNLog("off road: no walkable point off the road near " + npc.GetDisplayName());
      return;
    }
    let spec: AIPositionSpec;
    let wp: WorldPosition;
    WorldPosition.SetVector4(wp, dest);
    AIPositionSpec.SetWorldPosition(spec, wp);
    let cmd = new AIMoveToCommand();
    cmd.movementTarget = spec;
    cmd.movementType = moveMovementType.Walk;
    cmd.rotateEntityTowardsFacingTarget = false;
    cmd.ignoreNavigation = false;
    cmd.useStart = true;
    cmd.useStop = true;
    cmd.finishWhenDestinationReached = true;
    cmd.desiredDistanceFromTarget = 1.0;
    let evt = new AICommandEvent();
    evt.command = cmd;
    npc.QueueEvent(evt);
    RNLog("off road: " + npc.GetDisplayName() + " walks " + FloatToStringPrec(Vector4.Distance(pos, dest), 0) + " m off the road");
  }

  // Clash riders walk on from where the car stopped to within 8 m of the group; the game's own gang hostility (or the
  // war bands) does the fighting from there.
  private func WalkRidersToGroup(a: ref<RNArrival>) -> Void {
    for id in a.riders {
      let npc = GameInstance.FindEntityByID(this.GetGameInstance(), id) as ScriptedPuppet;
      if IsDefined(npc) && !npc.IsDead() {
        let spec: AIPositionSpec;
        let wp: WorldPosition;
        WorldPosition.SetVector4(wp, a.walkTo);
        AIPositionSpec.SetWorldPosition(spec, wp);
        let cmd = new AIMoveToCommand();
        cmd.movementTarget = spec;
        cmd.movementType = moveMovementType.Run;
        cmd.rotateEntityTowardsFacingTarget = false;
        cmd.ignoreNavigation = false;
        cmd.useStart = true;
        cmd.useStop = true;
        cmd.finishWhenDestinationReached = true;
        cmd.desiredDistanceFromTarget = 8.0;
        let evt = new AICommandEvent();
        evt.command = cmd;
        npc.QueueEvent(evt);
      }
    }
    RNLog("vehicle: clash riders walk on to the group, " + FloatToStringPrec(Vector4.Distance(a.dest, a.walkTo), 0) + " m");
  }

  private func MoveRidersOffRoad(a: ref<RNArrival>) -> Void {
    if a.mode == 0 {
      return; // hunters go for V
    }
    for id in a.riders {
      this.MoveOffRoad(GameInstance.FindEntityByID(this.GetGameInstance(), id) as ScriptedPuppet);
    }
  }

  private func DriveUnmount(npc: ref<ScriptedPuppet>, car: ref<VehicleObject>, slot: CName) -> Void {
    let data = new MountEventData();
    data.slotName = slot;
    data.mountParentEntityId = car.GetEntityID();
    data.isInstant = false;
    data.ignoreHLS = true;
    let cmd = new AIUnmountCommand();
    cmd.mountData = data;
    let evt = new AICommandEvent();
    evt.command = cmd;
    npc.QueueEvent(evt);
  }

  // One second of one vehicle's life. True when it is finished with.
  private func StepArrival(a: ref<RNArrival>) -> Bool {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) || ArraySize(a.riders) == 0 {
      return ArraySize(a.riders) == 0;
    }
    let des = GameInstance.GetDynamicEntitySystem();
    let now = this.RealNow();
    let t = now - a.at;
    let car = GameInstance.FindEntityByID(game, a.car) as VehicleObject;
    let vpos = player.GetWorldPosition();
    let target = a.mode == 0 ? vpos : a.dest;
    if a.stage == 0 {
      if !IsDefined(car) {
        if t > 25.0 {
          this.MoveRidersOffRoad(a);
          return true;
        }
        return false;
      }
      if t < 2.0 {
        return false;
      }
      let i = 0;
      while i < ArraySize(a.riders) {
        let p = GameInstance.FindEntityByID(game, a.riders[i]) as ScriptedPuppet;
        if IsDefined(p) && !VehicleComponent.IsMountedToVehicle(game, p) {
          this.DriveMount(p, car, this.VehicleSlot(i, a.bike));
        }
        i += 1;
      }
      let driver = GameInstance.FindEntityByID(game, a.riders[0]) as ScriptedPuppet;
      let driverIn = IsDefined(driver) && VehicleComponent.IsMountedToVehicle(game, driver);
      if a.mode == 3 && !driverIn && t > 12.0 {
        // A civilian record that can't get on a bike: both go, and that record is not used again.
        ArrayPush(this.m_civBad, a.riderRec);
        for r in a.riders {
          des.DeleteEntity(r);
        }
        des.DeleteEntity(a.car);
        RNLog("civilian bikes: the rider never got on, removed (record skipped from now on)");
        return true;
      }
      if (driverIn || t > 20.0) && (a.mode == 2 || a.mode == 3) && RNData.Int("Street.TrafficJoinLanes", 1) != 0 {
        // Gang traffic joins the game's own traffic (the lanes, junctions and lights civilian cars use), as a taxi set
        // free does (DelamainTaxiComponent.GoToFreeRoam). Driving to a point cut corners and went off-road on bikes
        // (play test 22:00). Street.TrafficJoinLanes 0 brings back the drive-to-point.
        let join = new AIVehicleJoinTrafficCommand();
        join.needDriver = true;
        join.useKinematic = false;
        let jevt = new AICommandEvent();
        jevt.command = join;
        car.QueueEvent(jevt);
        car.GetAIComponent().SetInitCmd(join);
        a.stage = 1;
        a.at = now;
        RNLog("vehicle: driver " + (driverIn ? "is in" : "never got in") + " after " + FloatToStringPrec(t, 0) + " s, joining traffic");
        return false;
      }
      if driverIn || t > 20.0 {
        let cmd = new AIVehicleDriveToPointAutonomousCommand();
        // To V or a brawl that is off the road, the car drives to the nearest traffic lane point instead (a target
        // with no road route made it give up 110+ m out in the test); riders walk the rest.
        let driveTo = target;
        let onLane = false;
        if (a.mode == 0 || a.mode == 4) && !a.hasWalk {
          let lanePt: Vector4;
          if this.RoadNear(target, 0.0, false, lanePt) {
            driveTo = lanePt;
            onLane = true;
            RNLog("vehicle: drive command to a lane point " + FloatToStringPrec(Vector4.Distance(lanePt, target), 0) + " m from the target");
          }
        }
        cmd.targetPosition = Vector4.Vector4To3(driveTo);
        cmd.minimumDistanceToTarget = (a.mode == 2 || a.hasWalk || onLane) ? 5.0 : 25.0;
        cmd.maxSpeed = a.mode == 2 ? 16.0 : 24.0;
        cmd.minSpeed = 8.0;
        cmd.clearTrafficOnPath = false;
        cmd.forcedStartSpeed = 5.0;
        cmd.driveDownTheRoadIndefinitely = a.mode == 2;
        let evt = new AICommandEvent();
        evt.command = cmd;
        car.QueueEvent(evt);
        car.GetAIComponent().SetInitCmd(cmd);
        a.stage = 1;
        a.at = now;
        RNLog("vehicle: driver " + (driverIn ? "is in" : "never got in") + " after " + FloatToStringPrec(t, 0) + " s, driving");
      }
      return false;
    }
    if a.stage == 1 && (a.mode == 2 || a.mode == 3) {
      return this.StepTraffic(a, car, vpos);
    }
    if a.stage == 1 {
      if !IsDefined(car) {
        return true;
      }
      let d = Vector4.Distance(car.GetWorldPosition(), target);
      if now - a.lastLogAt >= 15.0 {
        a.lastLogAt = now;
        RNLog("vehicle: driving (mode " + ToString(a.mode) + "), " + FloatToStringPrec(d, 0) + " m from the target, speed " + FloatToStringPrec(car.GetCurrentSpeed(), 1) + ", " + FloatToStringPrec(t, 0) + " s");
      }
      // A car that has stood still 12 s (the road ends, a jam, nothing leads on to the target) lets its riders out
      // now and they walk the rest: it must not idle in the road for minutes where V might see it.
      if car.GetCurrentSpeed() < 0.5 && t > 6.0 {
        if a.stillAt == 0.0 {
          a.stillAt = now;
        }
      } else {
        a.stillAt = 0.0;
      }
      // Stalled 5 s while still far out: the drive command is sent once more before the riders are let out.
      if a.stillAt > 0.0 && now - a.stillAt > 5.0 && d > 95.0 && !a.reissued && (a.mode == 0 || a.mode == 4) {
        a.reissued = true;
        let again: Vector4;
        let to2 = this.RoadNear(target, 0.0, false, again) ? again : target;
        let cmd2 = new AIVehicleDriveToPointAutonomousCommand();
        cmd2.targetPosition = Vector4.Vector4To3(to2);
        cmd2.minimumDistanceToTarget = 5.0;
        cmd2.maxSpeed = 24.0;
        cmd2.minSpeed = 8.0;
        cmd2.clearTrafficOnPath = false;
        cmd2.forcedStartSpeed = 5.0;
        cmd2.driveDownTheRoadIndefinitely = false;
        let evt2 = new AICommandEvent();
        evt2.command = cmd2;
        car.QueueEvent(evt2);
        car.GetAIComponent().SetInitCmd(cmd2);
        RNLog("vehicle: stalled " + FloatToStringPrec(d, 0) + " m out, drive command sent again");
      }
      let stuck = a.stillAt > 0.0 && now - a.stillAt > 12.0;
      if stuck && !a.parking {
        RNLog("vehicle: stopped " + FloatToStringPrec(d, 0) + " m from the target for 12 s, riders will walk the rest");
      }
      if stuck || d < (a.hasWalk ? 14.0 : 40.0) || t > (d > 90.0 ? 150.0 : 75.0) || (t > 10.0 && car.GetCurrentSpeed() < 0.5 && d < 90.0) {
        // Pull over first (owner 13:59: the riders got out in the lane and the empty car blocked traffic): a kerb
        // spot beside the lane, found like the parked street car's; none (a junction) means they stop where they are.
        if !a.parking {
          a.parking = true;
          a.parkAt = now;
          a.parkPos = car.GetWorldPosition();
          let park: Vector4;
          let along: Vector4;
          if this.KerbPose(car.GetWorldPosition(), a.hasWalk ? a.walkTo : target, park, along) {
            a.parkPos = park;
            let pcmd = new AIVehicleDriveToPointAutonomousCommand();
            pcmd.targetPosition = Vector4.Vector4To3(park);
            pcmd.minimumDistanceToTarget = 2.0;
            pcmd.maxSpeed = 7.0;
            pcmd.minSpeed = 2.0;
            pcmd.clearTrafficOnPath = false;
            pcmd.forcedStartSpeed = 3.0;
            pcmd.driveDownTheRoadIndefinitely = false;
            let pevt = new AICommandEvent();
            pevt.command = pcmd;
            car.QueueEvent(pevt);
            RNLog("vehicle: pulling over to the kerb, " + FloatToStringPrec(Vector4.Distance(car.GetWorldPosition(), park), 0) + " m");
            return false;
          }
        } else if Vector4.Distance(car.GetWorldPosition(), a.parkPos) > 4.0 && now - a.parkAt < 14.0 && !(now - a.parkAt > 3.0 && car.GetCurrentSpeed() < 0.5) {
          return false;
        }
        let i = 0;
        while i < ArraySize(a.riders) {
          let p = GameInstance.FindEntityByID(game, a.riders[i]) as ScriptedPuppet;
          if IsDefined(p) {
            this.DriveUnmount(p, car, this.VehicleSlot(i, a.bike));
          }
          i += 1;
        }
        a.stage = 2;
        a.at = now;
        RNLog("vehicle: arrived " + FloatToStringPrec(d, 0) + " m from the target, riders getting out");
      }
      return false;
    }
    if a.stage == 2 {
      if t > 3.0 && IsDefined(car) {
        let i = 0;
        while i < ArraySize(a.riders) {
          let p = GameInstance.FindEntityByID(game, a.riders[i]) as ScriptedPuppet;
          if IsDefined(p) && VehicleComponent.IsMountedToVehicle(game, p) {
            this.DriveUnmount(p, car, this.VehicleSlot(i, a.bike));
          }
          i += 1;
        }
      }
      if t > 12.0 {
        a.stage = 3;
        a.at = now;
        if a.hasWalk {
          this.WalkRidersToGroup(a);
        } else {
          this.MoveRidersOffRoad(a);
        }
      }
      return false;
    }
    // Stage 3: the empty vehicle stays a while, then goes when V is away from it or cannot see it.
    if !IsDefined(car) {
      return true;
    }
    if t > 600.0 || (t > 90.0 && (Vector4.Distance(car.GetWorldPosition(), vpos) > 70.0 || RNSpawnSpot.OutOfSight(game, player, car.GetWorldPosition()))) {
      des.DeleteEntity(a.car);
      return true;
    }
    return false;
  }


  // Gang traffic and civilian bikes on the road (owner 09:58, 2026-12-08). They go only when V is 220 m or more from
  // the car AND from every rider (a rider who got out is measured on his own; no timer, so nobody vanishes in view).
  // A fight the game's AI started (riders dismount by themselves) ends with the survivors back in the car and the
  // car rejoining traffic; a wrecked car or a dead driver sends the survivors off (removed once out of V's sight).
  private func StepTraffic(a: ref<RNArrival>, car: ref<VehicleObject>, vpos: Vector4) -> Bool {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    let des = GameInstance.GetDynamicEntitySystem();
    let now = this.RealNow();
    let t = now - a.at;
    let carThere = IsDefined(car);
    let nearest = 1000000.0;
    if carThere {
      nearest = Vector4.Distance(car.GetWorldPosition(), vpos);
    }
    let seen = 0;
    let alive = 0;
    let out = 0;
    let calm = true;
    let i = 0;
    while i < ArraySize(a.riders) {
      let p = GameInstance.FindEntityByID(game, a.riders[i]) as ScriptedPuppet;
      if IsDefined(p) {
        seen += 1;
        let d = Vector4.Distance(p.GetWorldPosition(), vpos);
        if d < nearest {
          nearest = d;
        }
        if !p.IsDead() {
          alive += 1;
          if !VehicleComponent.IsMountedToVehicle(game, p) {
            out += 1;
            if NPCPuppet.IsInCombat(p as NPCPuppet) {
              calm = false;
            }
          }
        }
      }
      i += 1;
    }
    if seen == 0 && !carThere {
      RNLog(a.parking ? "vehicle: released riders are gone (out of sight)" : "vehicle: car lost, its riders went with it (" + ToString(ArraySize(a.riders)) + " rider(s) not found)");
      return true;
    }
    // The car is gone (streamed out, destroyed) but riders are left, maybe still in the riding pose (owner 15:12, a
    // civilian "on a bike" with no bike): civilians are removed at once, gang riders walk off the road and go once
    // out of V's sight.
    if !carThere && seen > 0 {
      if !a.parking {
        a.parking = true;
        RNLog("vehicle: car lost, " + ToString(seen) + " rider(s) released");
      }
      let q = 0;
      while q < ArraySize(a.riders) {
        let rp = GameInstance.FindEntityByID(game, a.riders[q]) as ScriptedPuppet;
        if IsDefined(rp) {
          if a.mode == 3 || RNSpawnSpot.OutOfSight(game, player, rp.GetWorldPosition()) {
            des.DeleteEntity(a.riders[q]);
          } else {
            this.MoveOffRoad(rp);
          }
        }
        q += 1;
      }
      return false;
    }
    if t > 60.0 && nearest > 220.0 {
      for r in a.riders {
        des.DeleteEntity(r);
      }
      des.DeleteEntity(a.car);
      RNLog(a.mode == 3 ? "civilian bikes: removed, " + FloatToStringPrec(nearest, 0) + " m from V" : "vehicle: gang traffic removed, " + FloatToStringPrec(nearest, 0) + " m from V");
      return true;
    }
    if a.mode != 2 || out == 0 {
      if a.regroupAt > 0.0 && out == 0 && carThere {
        // Everyone is back in: the car joins the lanes again.
        this.RejoinTraffic(car);
        a.regroupAt = 0.0;
        a.calmAt = 0.0;
        RNLog("vehicle: gang traffic back in the car, rejoining traffic");
      }
      a.calmAt = 0.0;
      return false;
    }
    if !calm {
      a.calmAt = 0.0;
      a.regroupAt = 0.0;
      return false;
    }
    if a.calmAt == 0.0 {
      a.calmAt = now;
      return false;
    }
    let driver = GameInstance.FindEntityByID(game, a.riders[0]) as ScriptedPuppet;
    let carOk = carThere && !car.IsDestroyed() && IsDefined(driver) && !driver.IsDead();
    if !carOk {
      // Wrecked car or no driver: survivors leave once out of V's sight.
      if now - a.calmAt > 20.0 {
        let k = 0;
        while k < ArraySize(a.riders) {
          let q = GameInstance.FindEntityByID(game, a.riders[k]) as ScriptedPuppet;
          if IsDefined(q) && !q.IsDead() && RNSpawnSpot.OutOfSight(game, player, q.GetWorldPosition()) {
            des.DeleteEntity(a.riders[k]);
          }
          k += 1;
        }
      }
      return false;
    }
    if a.regroupAt == 0.0 {
      if now - a.calmAt < 8.0 {
        return false;
      }
      a.regroupAt = now;
      let j = 0;
      while j < ArraySize(a.riders) {
        let m = GameInstance.FindEntityByID(game, a.riders[j]) as ScriptedPuppet;
        if IsDefined(m) && !m.IsDead() && !VehicleComponent.IsMountedToVehicle(game, m) {
          this.RegroupMount(m, car, this.VehicleSlot(j, a.bike));
        }
        j += 1;
      }
      RNLog("vehicle: fight over, " + IntToString(out) + " rider(s) told to get back in the car");
      return false;
    }
    if now - a.regroupAt > 45.0 {
      // Stragglers that never got in: put in at once if V can't see it, otherwise ask again.
      let hidden = RNSpawnSpot.OutOfSight(game, player, car.GetWorldPosition());
      let n = 0;
      while n < ArraySize(a.riders) {
        let w = GameInstance.FindEntityByID(game, a.riders[n]) as ScriptedPuppet;
        if IsDefined(w) && !w.IsDead() && !VehicleComponent.IsMountedToVehicle(game, w) {
          if hidden {
            this.DriveMount(w, car, this.VehicleSlot(n, a.bike));
          } else {
            this.RegroupMount(w, car, this.VehicleSlot(n, a.bike));
          }
        }
        n += 1;
      }
      a.regroupAt = now;
    }
    return false;
  }

  private func RegroupMount(npc: ref<ScriptedPuppet>, car: ref<VehicleObject>, slot: CName) -> Void {
    let data = new MountEventData();
    data.slotName = slot;
    data.mountParentEntityId = car.GetEntityID();
    data.isInstant = false;
    data.ignoreHLS = true;
    let cmd = new AIMountCommand();
    cmd.mountData = data;
    let evt = new AICommandEvent();
    evt.command = cmd;
    npc.QueueEvent(evt);
  }

  private func RejoinTraffic(car: ref<VehicleObject>) -> Void {
    let join = new AIVehicleJoinTrafficCommand();
    join.needDriver = true;
    join.useKinematic = false;
    let jevt = new AICommandEvent();
    jevt.command = join;
    car.QueueEvent(jevt);
  }

  private func ArrivalsOf(mode: Int32) -> Int32 {
    let n = 0;
    for a in this.m_arrivals {
      if a.mode == mode {
        n += 1;
      }
    }
    return n;
  }

  // Civilian riders: crowd records of the civilian kind, grown-ups, not light crowd (they can't drive); built once.
  // Records seen to fail getting on a bike (m_civBad) are left out.
  private let m_civRiders: array<TweakDBID>;
  private let m_civBad: array<TweakDBID>;
  private let m_nextCivBikeAt: Float;

  private func CivRider() -> TweakDBID {
    if ArraySize(this.m_civRiders) == 0 {
      let drivers: array<TweakDBID>;
      let others: array<TweakDBID>;
      for record in TweakDBInterface.GetRecords(n"gamedataCharacter_Record") {
        let c = record as Character_Record;
        if IsDefined(c) && c.IsCrowd() && !c.IsChild() && !c.IsLightCrowd() && IsDefined(c.Affiliation())
          && Equals(c.Affiliation().EnumName(), n"Civilian") && IsDefined(c.CharacterType()) && Equals(c.CharacterType().Type(), gamedataNPCType.Human) {
          if IsDefined(c.Driving()) {
            ArrayPush(drivers, c.GetID());
          } else {
            ArrayPush(others, c.GetID());
          }
        }
      }
      this.m_civRiders = ArraySize(drivers) > 0 ? drivers : others;
      RNLog("civilian bikes: " + ToString(ArraySize(drivers)) + " civilian driver records, " + ToString(ArraySize(others)) + " other civilian crowd records; using " + ToString(ArraySize(this.m_civRiders)));
    }
    let n = ArraySize(this.m_civRiders);
    let tries = 0;
    while n > 0 && tries < 8 {
      let id = this.m_civRiders[RandRange(0, n)];
      if !ArrayContains(this.m_civBad, id) {
        return id;
      }
      tries += 1;
    }
    let none: TweakDBID;
    return none;
  }

  // Civilian bikes in the traffic (owner 22:09): a roll every Traffic.CivBikeGapSeconds; a plain bike with a civilian rider
  // starts on a lane out of V's sight and joins the game's own traffic, then goes once far from V.
  private func TickCivBikes(core: ref<RealNRAGESystem>, vPos: Vector4) -> Void {
    if this.RealNow() < this.m_nextCivBikeAt {
      return;
    }
    this.m_nextCivBikeAt = this.RealNow() + RNCivBikeRules.GapSeconds();
    if !RNCivBikeRules.On() || RandRange(0, 100) >= RNCivBikeRules.Percent() {
      return;
    }
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) || player.IsInCombat() {
      return;
    }
    let lc = RNLivingCity.Get(game);
    let why = RNCivBikeRules.Why(true, this.ArrivalsOf(3), RNSpawnSpot.SafeHere(game, player), IsDefined(lc) && lc.StoryBusy());
    if NotEquals(why, "") {
      RNLog("civilian bikes: skipped, " + why);
      return;
    }
    let rider = this.CivRider();
    if !TDBID.IsValid(rider) {
      RNLog("civilian bikes: skipped, no civilian rider record");
      return;
    }
    let lane: Vector4;
    if !this.RoadNear(vPos, RNCivBikeRules.MinDistance(), true, lane) {
      RNLog("civilian bikes: skipped, no lane out of sight");
      return;
    }
    let bikes = RNCivBikeRules.Bikes();
    let bike = bikes[RandRange(0, ArraySize(bikes))];
    let toV = Vector4.Normalize(vPos - lane);
    let m = new DynamicEntitySpec();
    m.recordID = rider;
    m.position = new Vector4(lane.X + toV.X * 5.0, lane.Y + toV.Y * 5.0, lane.Z + 0.3, 1.0);
    m.orientation = Quaternion.BuildFromDirectionVector(toV, new Vector4(0.0, 0.0, 1.0, 0.0));
    m.persistState = false;
    m.persistSpawn = false;
    m.tags = [n"RealNRAGE", n"RealNRAGE.CivBike"];
    let ids: array<EntityID>;
    ArrayPush(ids, GameInstance.GetDynamicEntitySystem().CreateEntity(m));
    let a = this.BeginArrival(ids, lane, vPos, n"Civilian", n"RealNRAGE.CivBike", 3, true, bike);
    if IsDefined(a) {
      a.riderRec = rider;
      RNLog("civilian bikes: spawned at " + FloatToStringPrec(Vector4.Distance(lane, vPos), 0) + " m (" + ToString(this.ArrivalsOf(3)) + " near V)");
    }
  }

  // Gang traffic (owner 14:46): now and then a gang car with two gangers drives the road around V and on, far away, then goes.
  // They are hostile to V but unaware, like a street group (the Street tag, see OnHuntAttached).
  private func TickTraffic(core: ref<RealNRAGESystem>, vPos: Vector4) -> Void {
    if !core.VehiclesOn() || ArraySize(this.m_arrivals) - this.ArrivalsOf(3) > 2 || this.RealNow() < this.m_nextTrafficAt {
      return;
    }
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) || RNSpawnSpot.SafeHere(this.GetGameInstance(), player) {
      return;
    }
    this.m_nextTrafficAt = this.RealNow() + Cast<Float>(RNData.Int("Street.TrafficGapSeconds", 150)) * core.GapFactor();
    if RandRange(0, 100) >= RNData.Int("Street.TrafficPercent", 50) {
      return;
    }
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let here = street.FactionsHere();
    if ArraySize(here) == 0 {
      RNLog("gang traffic: no gang has turf here");
      return;
    }
    let gang = RNLivingCity.Get(this.GetGameInstance()).PickGang(here, core.Now());
    let warHere = this.WarFactionsHere();
    if ArraySize(warHere) > 0 && RandRange(0, 100) < 65 {
      gang = warHere[RandRange(0, ArraySize(warHere))];
    }
    let lane: Vector4;
    if !this.RoadNear(vPos, RNGangTrafficRules.MinDistance(), true, lane) {
      RNLog("gang traffic: no road out of sight for the " + RNRules.FactionName(gang));
      return;
    }
    // A bike carries one (owner 19:31: no bikes at all, since two riders always meant a car).
    let bike = RandRange(0, 100) < RNData.Int("Street.TrafficBikePercent", 40);
    let riders = bike ? 1 : 2;
    let none: array<ref<NemesisRecord>>;
    let records = this.StreetGangerRecords(gang, none, riders);
    let toV = Vector4.Normalize(vPos - lane);
    let ids: array<EntityID>;
    let k = 0;
    while k < riders && k < ArraySize(records) {
      let m = new DynamicEntitySpec();
      m.recordID = records[k];
      m.position = new Vector4(lane.X + toV.X * (5.0 + Cast<Float>(k) * 1.5), lane.Y + toV.Y * (5.0 + Cast<Float>(k) * 1.5), lane.Z + 0.3, 1.0);
      m.orientation = Quaternion.BuildFromDirectionVector(toV, new Vector4(0.0, 0.0, 1.0, 0.0));
      m.persistState = false;
      m.persistSpawn = false;
      m.tags = [n"RealNRAGE", n"RealNRAGE.Street", n"RealNRAGE.Traffic"];
      ArrayPush(ids, GameInstance.GetDynamicEntitySystem().CreateEntity(m));
      k += 1;
    }
    this.BeginArrival(ids, lane, vPos, gang, n"RealNRAGE.Traffic", 2, bike);
  }

  public func DevDrive(bike: Bool) -> Void {
    this.DriveClean();
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) {
      return;
    }
    let road: NearestRoadFromPlayerInfo;
    let found: Vector4;
    if !this.RoadNear(player.GetWorldPosition(), 45.0, true, found) {
      RNNotify(this.GetGameInstance(), "RealNRAGE dev: no road near enough.");
      RNLog("drive test: no road point near V");
      return;
    }
    road.point = found;
    let des = GameInstance.GetDynamicEntitySystem();
    let v = player.GetWorldPosition();
    let b = new DynamicEntitySpec();
    let cars = RNData.Cars(n"TygerClaws");
    b.recordID = bike ? RNData.Bike(n"TygerClaws") : cars[0];
    b.position = new Vector4(road.point.X, road.point.Y, road.point.Z + 0.5, 1.0);
    b.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(v - road.point), new Vector4(0.0, 0.0, 1.0, 0.0));
    b.persistState = false;
    b.persistSpawn = false;
    b.tags = [n"RealNRAGE", n"RealNRAGE.Drive"];
    this.m_driveCar = des.CreateEntity(b);
    let none: array<ref<NemesisRecord>>;
    let recs = this.StreetGangerRecords(n"TygerClaws", none, bike ? 1 : 2);
    let i = 0;
    while i < ArraySize(recs) {
      let m = new DynamicEntitySpec();
      m.recordID = recs[i];
      m.position = new Vector4(road.point.X + 2.0 + Cast<Float>(i), road.point.Y, road.point.Z + 0.2, 1.0);
      m.orientation = b.orientation;
      m.persistState = false;
      m.persistSpawn = false;
      m.tags = [n"RealNRAGE", n"RealNRAGE.Drive"];
      ArrayPush(this.m_driveMen, des.CreateEntity(m));
      i += 1;
    }
    this.m_driveStage = 1;
    this.m_driveAt = this.RealNow();
    this.m_driveDest = v;
    RNLog("drive test: " + (bike ? "bike" : "car") + " spawned " + FloatToStringPrec(Vector4.Distance(road.point, v), 0) + " m from V, "
      + ToString(ArraySize(this.m_driveMen)) + " rider(s)");
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: a gang " + (bike ? "bike" : "car") + " is coming. Watch it, then read the log.");
  }

  private func DriveClean() -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    if EntityID.IsDefined(this.m_driveCar) {
      des.DeleteEntity(this.m_driveCar);
    }
    for id in this.m_driveMen {
      des.DeleteEntity(id);
    }
    ArrayClear(this.m_driveMen);
    this.m_driveCar = new EntityID();
    this.m_driveStage = 0;
  }

  // Steps: 1 wait for the entities, put the first man in the driver's seat (and the second in the passenger seat);
  // 2 after 4 s send the drive command; 3 log progress every 5 s for 40 s; then remove it all.
  private func TickDrive() -> Void {
    if this.m_driveStage == 0 {
      return;
    }
    let game = this.GetGameInstance();
    let t = this.RealNow() - this.m_driveAt;
    let car = GameInstance.FindEntityByID(game, this.m_driveCar) as VehicleObject;
    if this.m_driveStage == 1 {
      if !IsDefined(car) {
        if t > 15.0 {
          RNLog("drive test: the vehicle never appeared");
          this.DriveClean();
        }
        return;
      }
      let driver = GameInstance.FindEntityByID(game, this.m_driveMen[0]) as ScriptedPuppet;
      if !IsDefined(driver) {
        return;
      }
      this.DriveMount(driver, car, VehicleComponent.GetDriverSlotName());
      if ArraySize(this.m_driveMen) > 1 {
        let pass = GameInstance.FindEntityByID(game, this.m_driveMen[1]) as ScriptedPuppet;
        if IsDefined(pass) {
          this.DriveMount(pass, car, n"seat_front_right");
        }
      }
      this.m_driveStage = 2;
      this.m_driveAt = this.RealNow();
      RNLog("drive test: riders told to mount, slot " + NameToString(VehicleComponent.GetDriverSlotName()));
      return;
    }
    if this.m_driveStage == 2 {
      if t < 3.0 {
        return;
      }
      if !IsDefined(car) {
        RNLog("drive test: the vehicle is gone");
        this.DriveClean();
        return;
      }
      // Riders who have not got in yet are told again, every second, for up to 15 s (log 14:30: some stood beside it).
      let driver2 = GameInstance.FindEntityByID(game, this.m_driveMen[0]) as ScriptedPuppet;
      if t < 15.0 && IsDefined(driver2) && !VehicleComponent.IsMountedToVehicle(game, driver2) {
        this.DriveMount(driver2, car, VehicleComponent.GetDriverSlotName());
        if ArraySize(this.m_driveMen) > 1 {
          let pass2 = GameInstance.FindEntityByID(game, this.m_driveMen[1]) as ScriptedPuppet;
          if IsDefined(pass2) {
            this.DriveMount(pass2, car, n"seat_front_right");
          }
        }
        return;
      }
      RNLog("drive test: driver " + (IsDefined(driver2) && VehicleComponent.IsMountedToVehicle(game, driver2) ? "is in" : "never got in") + " after " + FloatToStringPrec(t, 0) + " s");
      let cmd = new AIVehicleDriveToPointAutonomousCommand();
      cmd.targetPosition = Vector4.Vector4To3(this.m_driveDest);
      cmd.minimumDistanceToTarget = 15.0;
      cmd.maxSpeed = 25.0;
      cmd.minSpeed = 8.0;
      cmd.clearTrafficOnPath = false;
      cmd.forcedStartSpeed = 5.0;
      let evt = new AICommandEvent();
      evt.command = cmd;
      car.QueueEvent(evt);
      car.GetAIComponent().SetInitCmd(cmd);
      this.m_driveStage = 3;
      this.m_driveAt = this.RealNow();
      RNLog("drive test: drive command sent");
      return;
    }
    // Stage 3: report.
    let player = GetPlayer(game);
    if !IsDefined(car) || !IsDefined(player) || t > 40.0 {
      RNLog("drive test: finished (" + (IsDefined(car) ? "vehicle still there" : "vehicle gone") + ")");
      this.DriveClean();
      return;
    }
    if FloorF(t / 5.0) != FloorF((t - 1.0) / 5.0) {
      RNLog("drive test: t=" + FloatToStringPrec(t, 0) + " s, vehicle " + FloatToStringPrec(Vector4.Distance(car.GetWorldPosition(), player.GetWorldPosition()), 0)
        + " m from V, speed " + FloatToStringPrec(car.GetCurrentSpeed(), 1) + (car.IsPlayerMounted() ? ", V mounted" : ""));
    }
  }

  private func DriveMount(npc: ref<ScriptedPuppet>, car: ref<VehicleObject>, slot: CName) -> Void {
    let data = new MountEventData();
    data.slotName = slot;
    data.mountParentEntityId = car.GetEntityID();
    data.isInstant = true;
    data.ignoreHLS = true;
    let cmd = new AIMountCommand();
    cmd.mountData = data;
    let evt = new AICommandEvent();
    evt.command = cmd;
    npc.QueueEvent(evt);
  }

  public func DevStreet() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) {
      return;
    }
    if this.m_hasStreet {
      this.m_streetAt = new Vector4(1000000.0, 0.0, 0.0, 1.0);
      this.TickStreet(core, player.GetWorldPosition());
    }
    this.SpawnStreetGroup(core, player);
    RNNotify(this.GetGameInstance(), this.m_hasStreet ? "RealNRAGE (dev): a street group is nearby." : "RealNRAGE (dev): no faction here with anyone free.");
  }

  // Dev key: the next nemesis V leaves for dead lives, and the next one who can run does.
  public func DevLucky() -> Void {
    this.m_devLucky = true;
    this.m_devRun = true;
    RNNotify(this.GetGameInstance(), "RealNRAGE (dev): the next survival and the next escape will succeed.");
  }

  // Dev key: the head of the gang of the angriest nemesis dies, so the seats open and everyone moves up.
  public func OpenSeat() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 && (!IsDefined(best) || rec.hate > best.hate) {
        best = rec;
      }
    }
    let gang = IsDefined(best) ? best.gang : n"TygerClaws";
    if this.LoseOffscreen(core, gang, true) {
      RNNotify(this.GetGameInstance(), "RealNRAGE dev: the " + RNRules.Title(gang, RNRules.MaxRank()) + " of the "
        + RNRules.FactionName(gang) + " is dead. Seats opened down the ladder.");
    }
  }

  // Dev key: the head of the next faction (in roster order, one faction per press) comes after V now, as a boss.
  // Needs V on foot, out of combat, and no hunt running.
  public func BossTest() -> Void {
    let game = this.GetGameInstance();
    let core = RealNRAGESystem.Get(game);
    let player = GetPlayer(game);
    if !IsDefined(core) || !IsDefined(player) {
      return;
    }
    if this.m_huntRecId != 0 {
      RNNotify(game, "RealNRAGE dev: a hunt is already running.");
      return;
    }
    this.EnsureRoster(core);
    let factions = RNRules.NemesisFactions();
    let tries = 0;
    while tries < ArraySize(factions) {
      let gang = factions[this.m_bossTestIdx % ArraySize(factions)];
      this.m_bossTestIdx += 1;
      tries += 1;
      for rec in core.Records() {
        if rec.alive && !rec.IsSpike() && Equals(rec.gang, gang) && RNRules.IsBossRank(rec.rank) {
          this.m_bossTest = true;
          this.m_bossTestSex = this.m_bossTestPick;
          RNLog("boss test: " + rec.Describe());
          this.StartHunt(core, player, rec);
          this.EnsureTicking();
          if this.m_huntRecId == 0 {
            this.m_bossTest = false;
            RNNotify(game, "RealNRAGE dev: no room to spawn here, try somewhere more open.");
          }
          return;
        }
      }
    }
    RNNotify(game, "RealNRAGE dev: no living faction head found.");
  }

  // Dev key: which two signature moves boss fights use from now on (not saved): his own roll, then every pair in
  // turn (1+2, 3+4 shows all four of a gang in two fights). Applies to the fight only, never to the saved roll.
  public func BossTestMoves() -> Void {
    let pairs = [0, 12, 34, 21, 43, 13, 24, 31, 42, 14, 23, 41, 32];
    this.m_bossTestMoves = (this.m_bossTestMoves + 1) % ArraySize(pairs);
    let code = pairs[this.m_bossTestMoves];
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: boss fights use " + (code == 0 ? "the head's own moves" : "moves " + ToString(code / 10) + " then " + ToString(code % 10)) + ".");
  }

  // Dev key: which boss record the next boss tests use. Cycles the head's own sex -> male -> female.
  public func BossTestSex() -> Void {
    this.m_bossTestPick = (this.m_bossTestPick + 1) % 3;
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: boss tests use " + (this.m_bossTestPick == 0 ? "the head's own sex" : (this.m_bossTestPick == 1 ? "the male boss" : "the female boss")) + ".");
  }

  // ---- Boss fights (Nemesis/BossFight.reds) ----

  private func StartBossFight(npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>) -> Void {
    let f = new RNBossFight();
    f.npcId = npc.GetEntityID();
    f.recId = rec.id;
    f.gang = rec.gang;
    let g: CName;
    let fem: Bool;
    f.female = RNBosses.Parse(npc.GetRecordID(), g, fem) ? fem : rec.female;
    f.title = RNBosses.Title(rec.gang, f.female);
    f.phase = 1;
    f.health = 100.0;
    f.spawnedAt = this.RealNow();
    this.m_bossFight = f;
    // The game's boss protections: no takedown, no interrupts from small hits.
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.BossNoTakeDown");
    // A head from an older save rolls now; anyone else fighting as a boss (dev tests) rolls for this fight only.
    if RNRules.IsBossRank(rec.rank) {
      RNSignature.Ensure(rec);
      f.moves = rec.bossMoves;
    } else {
      f.moves = rec.bossMoves >= 11 ? rec.bossMoves : RNSignature.Roll();
    }
    if this.m_bossTestMoves > 0 {
      let pairs = [0, 12, 34, 21, 43, 13, 24, 31, 42, 14, 23, 41, 32];
      f.moves = pairs[this.m_bossTestMoves];
    }
    f.move = -1;
    // A head who lived through a boss fight comes back ready for what hurt them most.
    let counter = rec.bossCounter;
    if counter > 0 && NotEquals(RNBossRewards.CounterStat(counter), gamedataStatType.Invalid) {
      let cstats = GameInstance.GetStatsSystem(npc.GetGame());
      cstats.AddModifier(Cast<StatsObjectID>(npc.GetEntityID()), RPGManager.CreateStatModifier(RNBossRewards.CounterStat(counter), gameStatModifierType.Additive, RNBossRewards.CounterAmount()));
      if counter == RNCause.Blade() || counter == RNCause.Blunt() {
        StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.PainInhibitors");
      }
      RNNotify(npc.GetGame(), f.title + " " + rec.Known() + " came back ready for you: " + RNBossRewards.CounterName(counter) + ". "
        + StrUpper(StrLeft(RNBossRewards.CounterSummary(counter), 1)) + StrMid(RNBossRewards.CounterSummary(counter), 1) + ".");
    }
    RNLog("boss fight: start, " + rec.Name() + " (" + f.title + ") as " + TDBID.ToStringDEBUG(npc.GetRecordID()) + ", moves "
      + RNSignature.Describe(rec.gang, f.moves));
    this.ScheduleBossTick();
  }

  private func ScheduleBossTick() -> Void {
    if this.m_bossTick {
      return;
    }
    this.m_bossTick = true;
    let cb = new RNBossTick();
    cb.director = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, 0.5, false);
  }

  public func TickBossFight() -> Void {
    this.m_bossTick = false;
    let f = this.m_bossFight;
    if !IsDefined(f) || f.over {
      return;
    }
    let game = this.GetGameInstance();
    let now = this.RealNow();
    let npc = GameInstance.FindEntityByID(game, f.npcId) as ScriptedPuppet;
    if !IsDefined(npc) {
      // Streamed out or despawned: the hunt's own code decides what that means; stop after a long absence.
      if now - f.spawnedAt > 600.0 {
        this.EndBossFight("gone");
        return;
      }
      this.ScheduleBossTick();
      return;
    }
    if npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
      this.EndBossFight(npc.IsDead() ? "dead" : "down");
      return;
    }
    let hp = GameInstance.GetStatPoolsSystem(game).GetStatPoolValue(Cast<StatsObjectID>(f.npcId), gamedataStatPoolType.Health, true);
    if hp < 99.5 && f.firstHitAt <= 0.0 {
      f.firstHitAt = now;
    }
    f.health = hp;
    if f.phase == 1 && hp <= RNBossRules.PhaseTwo() {
      this.EnterBossPhase(npc, 2);
    } else if f.phase == 2 && hp <= RNBossRules.PhaseThree() {
      this.EnterBossPhase(npc, 3);
    }
    this.BossTimedEffects(f, now, false);
    if f.armourUntil > 0.0 && now >= f.armourUntil {
      f.armourUntil = 0.0;
      RNLog("boss fight: armour off");
    }
    if f.shieldUntil > 0.0 && !this.BossShieldUp(f, now) {
      f.shieldTotal += now - f.shieldFrom;
      f.shieldUntil = 0.0;
      RNLog("boss fight: shield down after " + FloatToStringPrec(now - f.shieldFrom, 1) + " s");
      RNNotify(game, f.title + "'s crew is down. Hit " + (f.female ? "her" : "him") + " now.");
    }
    this.ScheduleBossTick();
  }

  private func EnterBossPhase(npc: ref<ScriptedPuppet>, phase: Int32) -> Void {
    let f = this.m_bossFight;
    let game = this.GetGameInstance();
    let now = this.RealNow();
    f.phase = phase;
    f.invulnUntil = now + RNBossRules.PhaseInvulnerableSeconds();
    let i = RNSignature.ForPhase(f.moves, phase);
    f.move = i;
    let parts = RNSignature.Parts(f.gang, i);
    let onV = RNSignature.OnV(f.gang, i);
    let moveName = RNSignature.Name(f.gang, i);
    let core = RealNRAGESystem.Get(game);
    let rec = core.FindRecord(f.recId);
    let who = IsDefined(rec) ? f.title + " " + rec.Known() : f.title;
    RNLog("boss fight: phase " + ToString(phase) + " (" + moveName + ", parts " + ToString(parts) + ", " + ToString(ArraySize(onV))
      + " on V) at " + FloatToStringPrec(f.health, 0) + "%, " + FloatToStringPrec(now - (f.firstHitAt > 0.0 ? f.firstHitAt : f.spawnedAt), 0) + " s in");
    let stats = GameInstance.GetStatsSystem(game);
    let sid = Cast<StatsObjectID>(f.npcId);
    let player = GetPlayer(game);
    if RNMovePart.Has(parts, RNMovePart.Backup()) || RNMovePart.Has(parts, RNMovePart.Shield()) {
      let n = this.BossCallCrew(npc, rec, RNBossRules.BackupCount());
      if RNMovePart.Has(parts, RNMovePart.Shield()) && n > 0 {
        f.shieldFrom = now;
        f.shieldUntil = now + RNBossRules.ShieldSeconds();
      }
    }
    if RNMovePart.Has(parts, RNMovePart.Heal()) && !f.healed {
      f.healed = true;
      GameInstance.GetStatPoolsSystem(game).RequestChangingStatPoolValue(sid, gamedataStatPoolType.Health, RNBossRules.HealPercent(), npc, false, true);
    }
    if RNMovePart.Has(parts, RNMovePart.Berserk()) && !f.enraged {
      f.enraged = true;
      StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.BerserkNPCBuff");
      stats.AddModifier(sid, RPGManager.CreateStatModifier(gamedataStatType.PowerLevel, gameStatModifierType.Additive, RNBossRules.EnragePowerLevel()));
    }
    if RNMovePart.Has(parts, RNMovePart.Sande()) {
      this.BossTimedEffect(f, npc, t"BaseStatusEffect.SandevistanBuff", now + RNBossRules.SandeSeconds());
    }
    if RNMovePart.Has(parts, RNMovePart.Steady()) {
      this.BossTimedEffect(f, npc, t"BaseStatusEffect.PainInhibitors", now + RNBossRules.SteadySeconds());
    }
    if RNMovePart.Has(parts, RNMovePart.Camo()) {
      this.BossTimedEffect(f, npc, t"BaseStatusEffect.Cloaked", now + RNBossRules.CamoSeconds());
    }
    if RNMovePart.Has(parts, RNMovePart.Armour()) {
      f.armourUntil = now + RNBossRules.ArmourSeconds();
      f.armourPercent = ClampF(RNSignature.ArmourPercent(f.gang), 0.0, 95.0);
    }
    if IsDefined(player) && (RNMovePart.Has(parts, RNMovePart.Behind()) || RNMovePart.Has(parts, RNMovePart.Close())) {
      this.BossBlink(npc, player, RNMovePart.Has(parts, RNMovePart.Behind()));
    }
    if IsDefined(player) {
      for id in onV {
        if IsDefined(TweakDBInterface.GetStatusEffectRecord(id)) {
          this.BossTimedEffect(f, player, id, now + RNBossRules.PlayerEffectSeconds());
        } else {
          RNLog("boss fight: effect " + TDBID.ToStringDEBUG(id) + " missing from the game, skipped");
        }
      }
    }
    // What V hears: the boss shouts it, in his own game voice.
    GameObject.PlayVoiceOver(npc, RNSignature.Bark(f.gang, i), n"Scripts:RealNRAGE.BossPhase");
    // V now knows this move (GANGS page), unless this fight uses dev-picked moves.
    if IsDefined(rec) && this.m_bossTestMoves == 0 && f.moves == rec.bossMoves {
      RNSignature.LearnPhase(rec, phase);
    }
    // What V sees: the move by name in the notice, and on the boss bar with the phase (Hooks/BossBarNameHook.reds).
    RNNotify(game, who + ": " + moveName + ". " + RNSignature.Tell(f.gang, i));
    this.BossBarLabel();
  }

  // Puts a status effect on V or the boss and notes when to take it off.
  private func BossTimedEffect(f: ref<RNBossFight>, target: ref<GameObject>, id: TweakDBID, until: Float) -> Void {
    StatusEffectHelper.ApplyStatusEffect(target, id, f.npcId);
    ArrayPush(f.fxTarget, target.GetEntityID());
    ArrayPush(f.fxId, id);
    ArrayPush(f.fxUntil, until);
  }

  // Takes off the fight's effects whose time is up (all of them when the fight ends).
  private func BossTimedEffects(f: ref<RNBossFight>, now: Float, all: Bool) -> Void {
    let i = ArraySize(f.fxId) - 1;
    while i >= 0 {
      if all || now >= f.fxUntil[i] {
        let t = GameInstance.FindEntityByID(this.GetGameInstance(), f.fxTarget[i]) as GameObject;
        if IsDefined(t) {
          StatusEffectHelper.RemoveStatusEffect(t, f.fxId[i]);
        }
        ArrayErase(f.fxTarget, i);
        ArrayErase(f.fxId, i);
        ArrayErase(f.fxUntil, i);
      }
      i -= 1;
    }
  }

  // Ghost Step and the like: the boss reappears behind V (or right in front, for a lunge), on the navmesh. No spot,
  // no blink.
  private func BossBlink(npc: ref<ScriptedPuppet>, player: ref<GameObject>, behind: Bool) -> Void {
    let p = player.GetWorldPosition();
    let fwd = player.GetWorldForward();
    let d = behind ? -RNBossRules.BlinkDistance() : RNBossRules.BlinkDistance();
    let c = new Vector4(p.X + fwd.X * d, p.Y + fwd.Y * d, p.Z, 1.0);
    let r = GameInstance.GetNavigationSystem(this.GetGameInstance()).FindPointInSphereOnlyHumanNavmesh(c, 1.5, NavGenAgentSize.Human, false);
    if !Equals(r.status, worldNavigationRequestStatus.OK) || AbsF(r.point.Z - p.Z) > 2.0 {
      RNLog("boss fight: no navmesh spot " + (behind ? "behind" : "in front of") + " V, no blink");
      return;
    }
    // An AI teleport command: the teleportation facility leaves a fighting NPC where he is (seen in the test run).
    let cmd = new AITeleportCommand();
    cmd.position = r.point;
    let face = Vector4.ToRotation(Vector4.Normalize(new Vector4(p.X - r.point.X, p.Y - r.point.Y, 0.0, 0.0)));
    cmd.rotation = face.Yaw;
    cmd.doNavTest = false;
    npc.GetAIControllerComponent().SendCommand(cmd);
  }

  // Hooks/HitHook.reds, after a hit: an armoured boss gets back his armour percent of the damage.
  public func BossArmourAfterHit(target: ref<GameObject>, damage: Float) -> Void {
    let f = this.m_bossFight;
    if !IsDefined(f) || f.over || !IsDefined(target) || NotEquals(target.GetEntityID(), f.npcId) || damage <= 0.0 {
      return;
    }
    if f.armourUntil <= 0.0 || this.RealNow() >= f.armourUntil {
      return;
    }
    let npc = target as ScriptedPuppet;
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    GameInstance.GetStatPoolsSystem(this.GetGameInstance()).RequestChangingStatPoolValue(Cast<StatsObjectID>(f.npcId),
      gamedataStatPoolType.Health, damage * f.armourPercent / 100.0, npc, false, false);
  }

  // The boss bar text: title and name, then the phase and the move in use ("II · Ghost Step").
  public func BossBarText(base: String) -> String {
    let f = this.m_bossFight;
    if !IsDefined(f) || f.over || f.phase < 2 || f.move < 0 {
      return base;
    }
    return base + "  \u{00B7}  " + (f.phase == 2 ? "II" : "III") + ": " + RNSignature.Name(f.gang, f.move);
  }

  public func NoteBossBar(bar: ref<BossHealthBarGameController>, base: String) -> Void {
    this.m_bossBar = bar;
    this.m_bossBarBase = base;
    this.BossBarLabel();
  }

  private func BossBarLabel() -> Void {
    if IsDefined(this.m_bossBar) && NotEquals(this.m_bossBarBase, "") {
      this.m_bossBar.RNSetBossName(this.BossBarText(this.m_bossBarBase));
    }
  }

  // Gang fighters called in mid-fight, from a spot out of V's sight (FindSpot: behind V, on the navmesh), so they
  // run in rather than appear. Returns how many were sent.
  private func BossCallCrew(npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>, count: Int32) -> Int32 {
    let player = GetPlayer(this.GetGameInstance());
    let spot: Vector4;
    if !IsDefined(player) || !IsDefined(rec) || !this.FindSpot(player, spot) {
      RNLog("boss fight: no spot out of sight for the crew, none called");
      return 0;
    }
    let des = GameInstance.GetDynamicEntitySystem();
    let used: array<TweakDBID>;
    let taken: array<Vector4>;
    ArrayPush(taken, spot);
    let i = 0;
    while i < count {
      let b = new DynamicEntitySpec();
      b.recordID = this.BackupRecord(rec, i, used);
      ArrayPush(used, b.recordID);
      b.position = this.HiddenPlace(this.SpreadSpot(spot, 6.2831 * Cast<Float>(i) / Cast<Float>(count), 2.5, taken), spot, taken);
      ArrayPush(taken, b.position);
      b.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(player.GetWorldPosition() - spot), new Vector4(0.0, 0.0, 1.0, 0.0));
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup", n"RealNRAGE.BossCrew"];
      // Out of sight and Spawn.HuntMinDistance+ from V, like every other hunt member (FindSpot + HiddenPlace).
      let id = this.NoteSpawn(des.CreateEntity(b), b.position);
      ArrayPush(this.m_bossFight.crew, id);
      i += 1;
    }
    RNLog("boss fight: " + ToString(count) + " crew called from " + FloatToStringPrec(Vector4.Distance(spot, player.GetWorldPosition()), 0) + " m");
    return count;
  }

  // The crew shield holds while any of his crew stands (a member not streamed in yet counts for its first 10 s), and
  // never past Boss.ShieldSeconds.
  private func BossShieldUp(f: ref<RNBossFight>, now: Float) -> Bool {
    if f.shieldUntil <= 0.0 || now >= f.shieldUntil {
      return false;
    }
    for id in f.crew {
      let p = GameInstance.FindEntityByID(this.GetGameInstance(), id) as ScriptedPuppet;
      if IsDefined(p) {
        if !p.IsDead() && !ScriptedPuppet.IsDefeated(p) {
          return true;
        }
      } else if now - f.shieldFrom < 10.0 {
        return true;
      }
    }
    return false;
  }

  // Hooks/HitHook.reds: a hit on the boss does no damage during a phase's opening beat or while his crew shield holds.
  public func BossTakesNoDamage(target: ref<GameObject>) -> Bool {
    let f = this.m_bossFight;
    if !IsDefined(f) || f.over || !IsDefined(target) || NotEquals(target.GetEntityID(), f.npcId) {
      return false;
    }
    let now = this.RealNow();
    return now < f.invulnUntil || this.BossShieldUp(f, now);
  }

  private func EndBossFight(why: String) -> Void {
    let how = why;
    let f = this.m_bossFight;
    if !IsDefined(f) || f.over {
      return;
    }
    f.over = true;
    let now = this.RealNow();
    let npc = GameInstance.FindEntityByID(this.GetGameInstance(), f.npcId) as ScriptedPuppet;
    if IsDefined(npc) && npc.IsDead() {
      how = "dead";
    } else if IsDefined(npc) && ScriptedPuppet.IsDefeated(npc) {
      how = "down";
    }
    if f.shieldUntil > 0.0 {
      f.shieldTotal += now - f.shieldFrom;
    }
    this.BossTimedEffects(f, now, true);
    f.armourUntil = 0.0;
    if f.firstHitAt > 0.0 {
      let rcore = RealNRAGESystem.Get(this.GetGameInstance());
      let rrec = rcore.FindRecord(f.recId);
      // What hurt them most this time: if they live, they come back ready for it (Core/BossRewards.reds).
      let cause = rcore.HitCause(f.npcId);
      if IsDefined(rrec) && cause > 0 {
        rrec.bossCounter = cause;
      }
      if Equals(how, "dead") && IsDefined(npc) {
        RNBossRewards.DropWeapon(npc, f.gang);
        this.m_shardRec = f.recId;
        this.m_shardGang = f.gang;
        this.m_shardAt = npc.GetWorldPosition();
        this.m_shardUntil = now + RNBossRewards.ShardWaitSeconds();
        let cb = new RNShardTick();
        cb.director = this;
        GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, 1.0, false);
      }
    }
    let from = f.firstHitAt > 0.0 ? f.firstHitAt : f.spawnedAt;
    RNLog("boss fight: over (" + how + ") after " + FloatToStringPrec(now - from, 0) + " s from V's first hit, phase " + ToString(f.phase)
      + ", shield " + FloatToStringPrec(f.shieldTotal, 0) + " s" + (f.enraged ? ", enraged" : "") + (f.healed ? ", healed" : ""));
    // N54 news about the fight, Boss.NewsDelayGameHours later (Core/BossNews.reds). Only a fight V took part in.
    if f.firstHitAt > 0.0 {
      let game = this.GetGameInstance();
      let lc = RNLivingCity.Get(game);
      let street = RNStreetSystem.Get(game);
      let core = RealNRAGESystem.Get(game);
      if IsDefined(lc) && IsDefined(street) && IsDefined(core) {
        lc.QueueBossNews(core, f.recId, f.gang, street.CurrentSubDistrict());
      }
    }
  }

  // The shard on a dead boss's body: eddies and leads on the gang's lieutenants, when V walks up to it.
  public func TickShard() -> Void {
    if this.m_shardRec == 0 {
      return;
    }
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if this.RealNow() > this.m_shardUntil {
      RNLog("boss rewards: the shard was never taken");
      this.m_shardRec = 0;
      return;
    }
    if !IsDefined(player) || Vector4.Distance(player.GetWorldPosition(), this.m_shardAt) > RNBossRewards.ShardReach() {
      let cb = new RNShardTick();
      cb.director = this;
      GameInstance.GetDelaySystem(game).DelayCallback(cb, 1.0, false);
      return;
    }
    let core = RealNRAGESystem.Get(game);
    let boss = core.FindRecord(this.m_shardRec);
    let gang = this.m_shardGang;
    this.m_shardRec = 0;
    let eddies = RNBossRewards.ShardEddies();
    if eddies > 0 {
      GameInstance.GetTransactionSystem(game).GiveItem(player, MarketSystem.Money(), eddies);
    }
    // Leads: the highest-ranked members of the gang V doesn't know about yet.
    let names = "";
    let n = 0;
    let rank = RNRules.MaxRank() - 1;
    while rank >= 2 && n < RNBossRewards.ShardLeads() {
      for m in core.Records() {
        if n < RNBossRewards.ShardLeads() && m.Active() && m.ServesIn(gang) && m.rank == rank && !m.exposed {
          m.exposed = true;
          RNSignature.LearnFromLead(m);
          this.HideoutNear(core, m, this.m_shardAt);
          core.AddEvent(RNEventKind.Interrogated(), gang, n"", m.id, 0, m.rank);
          names += (n > 0 ? " and " : "") + RNRules.Title(gang, m.rank) + " " + m.Name();
          n += 1;
        }
      }
      rank -= 1;
    }
    let who = IsDefined(boss) ? boss.Name() + "'s" : "The boss's";
    RNNotify(game, who + " shard: " + (eddies > 0 ? ToString(eddies) + " eddies" : "no eddies")
      + (n > 0 ? ", and where to find " + names + ". Track them from CONTACTS." : ". Nothing else worth reading."));
    RNLog("boss rewards: shard taken, " + ToString(eddies) + " eddies, " + ToString(n) + " leads");
  }

  // Dev key: the fight in progress in one line ("" when none).
  public func BossFightState() -> String {
    let f = this.m_bossFight;
    if !IsDefined(f) || f.over {
      return "";
    }
    let shield = this.BossShieldUp(f, this.RealNow());
    return f.Describe() + (shield ? " no-damage" : "") + " crew " + ToString(ArraySize(f.crew));
  }

  // Dev key: drops the boss's health to just under his next phase (no-op in phase 3).
  public func BossNextPhase() -> Void {
    let f = this.m_bossFight;
    if !IsDefined(f) || f.over || f.phase >= 3 {
      return;
    }
    let target = (f.phase == 1 ? RNBossRules.PhaseTwo() : RNBossRules.PhaseThree()) - 1.0;
    let pools = GameInstance.GetStatPoolsSystem(this.GetGameInstance());
    let sid = Cast<StatsObjectID>(f.npcId);
    let hp = pools.GetStatPoolValue(sid, gamedataStatPoolType.Health, true);
    if hp > target {
      pools.RequestChangingStatPoolValue(sid, gamedataStatPoolType.Health, target - hp, null, false, true);
    }
  }

  // Rows for the hierarchy screen (dev overlay), one per member of a gang, head first:
  //   rank|title|name|hate|beaten|scars|state|hours until he comes for V|alive
  public func HierarchyRows(faction: String) -> array<String> {
    let gang = StringToName(faction);
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rows: array<String>;
    if !IsDefined(core) {
      return rows;
    }
    let now = core.Now();
    let rank = RNRules.MaxRank();
    while rank >= 1 {
      for r in core.Records() {
        if !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank {
          let hours = r.alive && r.state == RNState.Waiting() ? MaxF(0.0, (r.returnAt - now) / RNRules.Hour()) : 0.0;
          ArrayPush(rows, ToString(r.rank) + "|" + RNRules.Title(r.gang, r.rank) + "|" + r.Name() + "|" + ToString(r.hate)
            + "|" + ToString(r.timesBeatenByV) + "|" + ToString(r.scars) + "|" + RNState.Label(r.state)
            + "|" + FloatToStringPrec(hours, 1) + "|" + ToString(r.alive));
        }
      }
      rank -= 1;
    }
    return rows;
  }

  public func FactionList() -> array<String> {
    let out: array<String>;
    for f in RNRules.NemesisFactions() {
      ArrayPush(out, NameToString(f) + "|" + RNRules.FactionName(f));
    }
    return out;
  }

  // Promotion: swap him to a tougher record for his new rank, same body type. His name stays, and so does his look
  // when the new record has the same body (data layer step 3: a gang's templates of one body share their looks);
  // SpawnHunt checks the new template has it and drops it if not, and the new look is kept from then on.
  private func Rechrome(rec: ref<NemesisRecord>) -> Bool {
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(rec.recordID));
    let options = RNChrome.ForRank(rec.gang, rec.rank, female);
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
    let sameBody = Equals(RNLooks.Body(TDBID.ToStringDEBUG(rec.recordID)), RNLooks.Body(TDBID.ToStringDEBUG(pick)));
    rec.recordID = pick;
    if sameBody && NotEquals(rec.appearance, n"") {
      if !IsDefined(this.m_looks) {
        this.m_looks = new RNLooks();
      }
      this.m_looks.Preload(pick);
      RNLog("looks: " + rec.Name() + " keeps " + NameToString(rec.appearance) + " after promotion");
    } else {
      rec.appearance = n"";
    }
    return true;
  }

  // ---- the hunt ----

  public func Tick() -> Void {
    let game = this.GetGameInstance();
    if !IsDefined(this.m_downed) {
      this.m_downed = new RNDownedPrompt();
    }
    this.m_downed.Start(this, game);
    if !IsDefined(this.m_talkPrompt) {
      this.m_talkPrompt = new RNTalkPrompt();
    }
    this.m_talkPrompt.Start(this, game);
    this.StartPromptPoll();
    let player = GetPlayer(game);
    let core = RealNRAGESystem.Get(game);
    if IsDefined(player) && IsDefined(core) {
      this.SettlePending(core);
      this.ExpireSeats(core);
      this.PruneLeads(core);
      this.EnsureRoster(core);
      this.WorldTick(core);
      RNLivingCity.Get(game).Tick(core);
      this.CheckContracts(core);
      RNStreetSystem.Get(game).FlushHeatTexts();
      // In a flashback V is Johnny: no hunts, crew or street groups, and no interrogation (the menus are shut too).
      if !player.IsReplacer() {
        this.WatchJobs(core);
        this.TickHunt(core, player);
      }
      // After the hunt check, so a survivor who can come for V now does (play test 12:15: `]` set his return time to
      // 0 and he resurfaced off-screen instead of coming back in person).
      this.ResurfaceOffscreen(core);
    }
    this.ScheduleTick();
  }

  // A save from before Phase 2 has nemeses but no standing, which would keep its ranked nemeses off the streets:
  // each faction starts at the fear its members' history with V has earned (beatings and cheated deaths).
  private func SeedStanding(core: ref<RealNRAGESystem>) -> Void {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    if street.IsSeeded() {
      return;
    }
    street.MarkSeeded();
    for f in RNRules.NemesisFactions() {
      let fear = 0;
      for r in core.Records() {
        if Equals(r.gang, f) && !r.IsSpike() {
          fear += RNStreetRules.FearForBeating() * r.timesBeatenByV + RNStreetRules.FearForKilling() * r.scars;
          if r.fate == RNFate.KilledByV() {
            fear += RNStreetRules.FearForKilling();
          }
        }
      }
      if fear > 0 {
        let city = street.CityStanding(f);
        // Old-scale points, scaled by the Heat speed like every other gain (it was always fast-scale before).
        city.fear = RNRules.Clamp(Max(city.fear, fear * core.HeatMult()), 0, RNStreetRules.HeatMax());
        RNLog("standing seeded from history: " + RNRules.FactionName(f) + " fear " + ToString(city.fear));
      }
    }
  }

  // Dev key: the faction that hates V most fears V 10 more, city-wide (lets the next rank out).
  public func DevStanding() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let gang = this.AngriestFaction(core);
    let city = RNStreetSystem.Get(this.GetGameInstance()).CityStanding(gang);
    city.fear = RNRules.Clamp(city.fear + RNStreetRules.HeatPct(10), 0, RNStreetRules.HeatMax());
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: the " + RNRules.FactionName(gang) + " fear V " + ToString(city.fear / 10) + "%.");
  }

  private func TickHunt(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>) -> Void {
    this.SeedStanding(core);
    let des = GameInstance.GetDynamicEntitySystem();
    let vPos = player.GetWorldPosition();
    this.TickStreet(core, vPos);
    // Have the local gangs' looks loaded before a street group needs them.
    if !IsDefined(this.m_looks) {
      this.m_looks = new RNLooks();
    }
    for g in RNStreetSystem.Get(this.GetGameInstance()).FactionsHere() {
      for id in RNChrome.Backup(g, false) {
        this.m_looks.Preload(id);
      }
      for id in RNChrome.Backup(g, true) {
        this.m_looks.Preload(id);
      }
    }

    if this.m_huntRecId != 0 {
      let rec = core.FindRecord(this.m_huntRecId);
      let gone = !des.IsSpawned(this.m_huntNemesisId) && !des.IsSpawning(this.m_huntNemesisId);
      let far = false;
      let him = des.GetEntity(this.m_huntNemesisId) as GameObject;
      if IsDefined(him) && !this.m_huntIsTarget {
        far = Vector4.Distance(vPos, him.GetWorldPosition()) > 250.0;
      }
      if this.m_huntIsTarget {
        let camp = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(this.m_campHideout);
        far = !IsDefined(camp) || Vector4.Distance(vPos, camp.Position()) > RNTurfRules.CampDespawnDistance();
      }
      if this.m_huntIsTarget && (!IsDefined(rec) || far) {
        // V left the area of a tracked lead's hideout: they stay there, out of the world until V comes back.
        if IsDefined(rec) && rec.alive {
          rec.state = RNState.Waiting();
          RNLog("tracked lead left at the hideout: " + rec.Describe());
        }
        this.EndHunt(true);
        return;
      }
      if this.m_huntIsTarget {
        return;
      }
      // The owner 22:16: a hunt that began in the corridor followed V into the apartment. Once V has been somewhere safe for
      // 6 real seconds the hunters give up and leave (they come back later, as after losing V).
      if RNSpawnSpot.SafeHere(this.GetGameInstance(), player) {
        if this.m_safeSince <= 0.0 {
          this.m_safeSince = this.RealNow();
        }
        if this.RealNow() - this.m_safeSince > 6.0 {
          if IsDefined(rec) && rec.alive {
            rec.state = RNState.Waiting();
            rec.returnAt = core.Now() + 2.0 * RNRules.Hour();
          }
          RNLog("hunt called off: V is somewhere safe");
          this.m_safeSince = 0.0;
          this.EndHunt(true);
          return;
        }
      } else {
        this.m_safeSince = 0.0;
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
      for id in this.m_leftoverIds {
        des.DeleteEntity(id);
      }
      ArrayClear(this.m_leftoverIds);
      ArrayClear(this.m_gangMoveIds);
      this.m_hasLeftovers = false;
      RNLog("cleaned up hunt leftovers");
    }

    // The owner 20:11: nothing turns up while V is somewhere the game makes safe (apartments, Lizzie's Bar, the Afterlife):
    // no hunts, camps, rescues or street groups until V is out again.
    // The owner 20:56: after a load nothing spawns for 2 real seconds, so the zone the game reports is real before it is checked.
    if !this.m_loadWaited {
      this.m_loadWaited = true;
      this.m_loadAt = this.RealNow();
      this.m_calmUntil = this.RealNow() + 2.0;
      return;
    }
    // Log 22:09: a hunt started 26 s after a load while V stood in an apartment, so the zone was probably not set yet
    // (0 = not reported). Hold everything until the game reports a zone, for up to 90 real seconds.
    // The area V is in, logged when it changes: to see which names the game uses for homes and refuges.
    // The last outdoor height, for the tower check (outdoors only: not in any interior area).
    if !IsEntityInInteriorArea(player) {
      core.NoteOutdoorZ(vPos.Z);
    }
    let place = RNSpawnSpot.Place(this.GetGameInstance());
    if NotEquals(place, this.m_lastPlace) {
      this.m_lastPlace = place;
      RNLog("area: " + place + ", zone " + ToString(RNSpawnSpot.Zone(this.GetGameInstance(), player)) + (RNSpawnSpot.SafePlace(place) ? " (counts as safe)" : "")
        + ", safe interior " + ToString(RNSpawnSpot.InSafeInterior(this.GetGameInstance(), player)) + ", tower " + ToString(RNSpawnSpot.InTower(this.GetGameInstance(), player)));
    }
    if RNSpawnSpot.Zone(this.GetGameInstance(), player) == 0 && this.RealNow() - this.m_loadAt < 90.0 {
      this.HeldForHuntNow("the game has not reported V's zone since the load yet");
      return;
    }
    if RNSpawnSpot.SafeHere(this.GetGameInstance(), player) {
      // The owner 13:10 asked to see denied spawns in the log: the first tick in a safe place, then every 2 minutes.
      if !this.m_wasSafe || this.RealNow() - this.m_heldLogAt > 120.0 {
        this.m_heldLogAt = this.RealNow();
        RNLog("safe place: spawns held (zone " + ToString(RNSpawnSpot.Zone(this.GetGameInstance(), player)) + ", area "
          + RNSpawnSpot.Place(this.GetGameInstance()) + ", safe interior " + ToString(RNSpawnSpot.InSafeInterior(this.GetGameInstance(), player)) + ", tower " + ToString(RNSpawnSpot.InTower(this.GetGameInstance(), player)) + ")");
      }
      this.m_wasSafe = true;
      return;
    }
    if this.m_wasSafe {
      this.m_wasSafe = false;
      this.m_calmUntil = this.RealNow() + RandRangeF(15.0, 75.0);
      RNLog("left a safe place: events held for a few seconds, then one at a time");
    }
    if this.RealNow() < this.m_calmUntil || this.RealNow() < this.m_nextEventAt {
      if !this.HuntNowBypass("the spacing after a load, a safe place or the last event") {
        return;
      }
    }
    // A crew member held hostage: pinned and placed by HostagePoll (once a real second, from CampPoll), not here: this
    // tick's event gaps kept the rescue from coming at all (play test 2026-12-08 20:13).
    // A tracked lead waits at their hideout, pinned on the map (owner, 00:16): they are placed there when V comes
    // near, whether V walks, drives or fights their way in.
    // The pin is there as soon as V tracks them and their hideout is known, whatever the heat (play test 13:43:
    // tracking a lead the heat didn't let out yet showed nothing at all). They are only AT the hideout once the
    // faction's heat lets their rank out (TrackedLead).
    this.UpdateLeadPin(core, this.TrackedRecord(core));
    // Nothing new is sent after V during a dialogue, a scene or a shop visit, nor for 30 s after (owner 20:33: a hunter
    // spawned behind V in Misty's shop mid-reading; a survivor stood behind Meredith and fired the second the talk ended).
    if RNSpawnSpot.Busy(this.GetGameInstance(), player) {
      this.m_calmAt = this.RealNow() + 30.0;
      this.HeldForHuntNow("V is in a dialogue, a scene or a shop");
      return;
    }
    if this.RealNow() < this.m_calmAt {
      if !this.HuntNowBypass("the 30 s of calm after a dialogue, a scene or a shop") {
        return;
      }
    }
    // The tracked lead's camp is placed by CampPoll (once a real second, play test 20:25), not here: this tick
    // runs every 10 s and its 3-minute gap after any hunt kept a camp from coming at all.

    if player.IsInCombat() || VehicleComponent.IsMountedToVehicle(this.GetGameInstance(), player) {
      this.HeldForHuntNow(player.IsInCombat() ? "V is in combat" : "V is in a vehicle");
      return;
    }
    // On a story or side-quest objective nothing new is sent after V (owner 10:10).
    let lcGate = RNLivingCity.Get(this.GetGameInstance());
    if IsDefined(lcGate) && lcGate.StoryBusy() {
      this.HuntWhy("V is on a story objective");
      return;
    }
    this.NoteQuietGangs();
    this.CallBosses(core);
    // A hunter who already sent V a fair warning comes next and nobody else is picked or warns in the meantime: the
    // squad follows once the 2 game minutes are up and every check above passes, with no second text (owner
    // 2026-12-08: the warning texts repeated while the hunt could not start).
    let fair = this.FairPending(core);
    if IsDefined(fair) && fair.returnAt > core.Now() {
      this.HuntWhy("fair warning sent by " + fair.Name() + ", the squad follows when the 2 game minutes are up");
      return;
    }
    // One hunt at a time with a cooldown, then a random moment in the next window (owner 17:06, 2026-12-06).
    let windowOpen = IsDefined(fair) || this.HuntWindowOpen(core);
    let due = IsDefined(fair) ? fair : (windowOpen ? this.NextDue(core) : null);
    if windowOpen && !IsDefined(due) {
      this.HuntWhy(this.NobodyDueWhy(core));
    }
    if IsDefined(due) {
      this.HuntWhy("");
      if this.Hesitates(core, due) {
        return;
      }
      this.m_huntNowAt = 0.0;
      if this.StartHunt(core, player, due) && this.m_fairRecId == due.id {
        this.m_fairRecId = 0;
      }
      return;
    }
    // A pending hunt-now has skipped the event spacing: it must not let a street group through as well.
    if !this.HuntNowPending() && !this.m_hasStreet && core.Now() >= this.m_nextStreetAt && RandRange(0, 10000) < this.StreetChanceHere() {
      this.SpawnStreetGroup(core, player);
    }
  }

  // ---- Phase 2: the street pushes back ----

  // Before a hunt: a truce holds him back; a faction that fears V here may lose its nerve; an informant may warn V
  // first (he then comes on the next tick after a short delay). True if the hunt does not start now.
  private func Hesitates(core: ref<RealNRAGESystem>, due: ref<NemesisRecord>) -> Bool {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let now = core.Now();
    // A hunt never starts into a street group (or its rivals): they would fight each other (owner 18:58: Tyger Claws
    // came for V and the Maelstrom group nearby attacked them). It waits until V has left that group.
    // The name logged is the hunter's; the group is named by its gang (test run 00:42 read the hunter as the group).
    // A hunt-now target keeps his place at the front instead of being pushed back, and the wait is logged once.
    if this.m_hasStreet {
      let held = "a " + RNRules.FactionName(this.m_streetFaction) + " street group is about (hunts never start into one): hunter " + due.Name() + " waits";
      if this.HuntNowPending() || this.m_fairRecId == due.id {
        this.HuntWhy(held);
      } else {
        due.returnAt = now + 0.1 * RNRules.Hour();
        // Logged once per street group: the line used to name a different waiting hunter every 10 s.
        if !this.m_streetHoldLogged {
          this.m_streetHoldLogged = true;
          RNLog("hunt put off: a " + RNRules.FactionName(this.m_streetFaction) + " street group is about (hunts never start into one), first waiting: " + due.Name());
        }
      }
      return true;
    }
    this.m_streetHoldLogged = false;
    // Someone back from the dead who chose to hunt comes at once: no truce, postponing or warning (owner 19:30).
    if due.presumedDead {
      return false;
    }
    if street.HasTruce(due.gang) {
      due.returnAt = street.TruceEnds(due.gang) + 0.5 * RNRules.Hour();
      RNLog("hunt held back by the truce with the " + RNRules.FactionName(due.gang) + ": " + due.Name());
      if this.m_fairRecId == due.id {
        this.CancelFair(due.Name() + "'s fair warning is called off: the truce came first");
      }
      return true;
    }
    // Warned already: the decision to come is made, so no second roll, debt or warning (all ran before the text).
    if this.m_fairRecId == due.id {
      return false;
    }
    if this.m_warnedRecId == due.id {
      this.m_warnedRecId = 0;
      return false;
    }
    let here = street.StandingAt(due.gang, street.CurrentDistrict());
    let p = RNStreetRules.PostponePercent(due.rank, here.fear, here.respect);
    if p > 0 && RandRange(0, 100) < p {
      due.returnAt = now + RNStreetRules.PostponeHours() * RNRules.Hour();
      RNLog("hunt put off (" + RNStreetRules.StandingLabel(RNStreetRules.Standing(here.fear, here.respect)) + " here): " + due.Name());
      return true;
    }
    // Living City (LC3c): a debtor in the hunter's gang warns V first.
    let lcDebt = RNLivingCity.Get(this.GetGameInstance());
    if IsDefined(lcDebt) && lcDebt.DebtWarn(due.gang, due) {
      due.returnAt = now + 300.0;
      return true;
    }
    // Living City (LC1c, fair warning): a hunt led by rank 3 or higher is announced by a text at least 2 game minutes
    // before the squad turns up, so the boss always speaks first.
    // Sent only once nothing stands in the way: every hold of the tick has passed by now (story gate, safe place,
    // busy, combat, vehicle, spacing, street group, truce, the postpone roll), and there must be a navmesh spot behind
    // V right now (play log 20:18: both texts went out, then "no spot on the navmesh behind V").
    let lcFair = RNLivingCity.Get(this.GetGameInstance());
    if due.rank >= 3 && IsDefined(lcFair) && lcFair.On(RNLC.Backup()) {
      let probe: Vector4;
      if !this.FindSpot(GetPlayer(this.GetGameInstance()), probe) {
        this.HuntWhy("no spot on the navmesh behind V for " + due.Name() + "'s squad (no warning sent yet)");
        return true;
      }
      this.m_fairRecId = due.id;
      this.m_fairAt = this.RealNow();
      due.returnAt = now + 120.0;
      street.SendFairWarning(due.id, due.gang);
      RNLog("hunt: fair warning sent by " + due.Name() + ", the squad follows in 2 game minutes");
      return true;
    }
    // Under a contract, people V knows are too scared to warn V.
    let informant = street.HasContract(due.gang) ? null : street.AnyInformant();
    if IsDefined(informant) && RandRange(0, 100) < RNStreetRules.WarnPercent() {
      this.m_warnedRecId = due.id;
      due.returnAt = now + 0.25 * RNRules.Hour();
      street.Send(RNTextKind.Warning(), due.id, informant.id, due.gang);
      core.AddEvent(RNEventKind.Tip(), due.gang, n"", due.id, 0, due.rank);
      return true;
    }
    return false;
  }

  // Who may hunt V: anyone with a grudge, whatever the faction's heat stage (owner, 22:44), except the head. The
  // head comes for V only as a boss hunt (owner 2026-12-08, Core/BossHunt.reds): heat at 90%+, the gang worn down to
  // the minimum at every rank, and its boss-hunt cooldown over. This replaces the older ways a head could hunt (a
  // lead at stage 5, or ranks 2 to 4 all empty, the owner 19:29), which skipped the cooldown and so could be farmed.
  // A head V has a lead on still waits at their hideout as a tracked lead (MayComeOut).
  public func MayHunt(rec: ref<NemesisRecord>) -> Bool {
    if !RNRules.IsBossRank(rec.rank) {
      return true;
    }
    return this.BossHuntOpen(rec.gang);
  }

  // ---- The boss hunt (owner 2026-12-08, Core/BossHunt.reds) ----

  // Active members at ranks 1 to 4 of a gang (index 0 = rank 1).
  private func ActiveByRank(core: ref<RealNRAGESystem>, gang: CName) -> array<Int32> {
    let n: array<Int32> = [0, 0, 0, 0];
    for r in core.Records() {
      if r.ServesIn(gang) && r.rank >= 1 && r.rank <= 4 {
        n[r.rank - 1] += 1;
      }
    }
    return n;
  }

  // Whether the gang's head may come for V now. why: what holds it, or "" when nothing does.
  public func BossHuntCheck(gang: CName, out why: String) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let heat = street.Heat(gang);
    if heat < RNBossHuntRules.HeatNeeded() {
      why = "heat " + FloatToStringPrec(Cast<Float>(heat) / 10.0, 1) + "% is under " + ToString(RNBossHuntRules.HeatNeeded() / 10) + "%";
      return false;
    }
    let after = core.BossHuntAfter(gang);
    if core.Now() < after {
      why = "on cooldown for " + FloatToStringPrec((after - core.Now()) / RNRules.Hour(), 1) + " more game hours (boss cooldown)";
      return false;
    }
    let active = this.ActiveByRank(core, gang);
    let short = "";
    let line = "";
    let r = 4;
    while r >= 1 {
      let miss = RNBossHuntRules.Missing(r, active[r - 1]);
      let need = RNBossHuntRules.MissingNeeded(r);
      line += (r < 4 ? ", " : "") + RNBossHuntRules.RankWord(r) + " " + ToString(miss) + "/" + ToString(RNBossHuntRules.FullAt(r)) + " missing (need " + ToString(need) + ")";
      if miss < need {
        short += (NotEquals(short, "") ? ", " : "") + RNBossHuntRules.RankWord(r);
      }
      r -= 1;
    }
    if NotEquals(short, "") {
      why = "not worn down enough: " + line + "; short at " + short;
      return false;
    }
    why = line;
    return true;
  }

  public func BossHuntOpen(gang: CName) -> Bool {
    let why: String;
    return this.BossHuntCheck(gang, why);
  }

  // The living, waiting head of a gang (null if the seat is empty or they are out).
  private func HeadOf(core: ref<RealNRAGESystem>, gang: CName) -> ref<NemesisRecord> {
    for r in core.Records() {
      if r.ServesIn(gang) && RNRules.IsBossRank(r.rank) {
        return r;
      }
    }
    return null;
  }

  // Each hunt tick, at most every 20 real seconds: for every gang at 90%+ heat, checks the boss trigger and logs it
  // when the answer changes (which rank is short, cooldown, ready). When it is met, the head is called out: given
  // the contract as his reason to come and a grudge of at least a bounty hunter's, and due now. He then goes through
  // the normal hunt flow (queue, fair warning text, squad, maybe a car), first in line.
  private func CallBosses(core: ref<RealNRAGESystem>) -> Void {
    if this.RealNow() < this.m_bossCheckAt {
      return;
    }
    this.m_bossCheckAt = this.RealNow() + 20.0;
    let street = RNStreetSystem.Get(this.GetGameInstance());
    for f in RNRules.NemesisFactions() {
      let why: String;
      let open = this.BossHuntCheck(f, why);
      let at = ArrayFindFirst(this.m_bossGangs, f);
      let said = at >= 0 ? this.m_bossWhy[at] : "";
      // Only gangs near the mark are worth a line; a gang that drops under it is logged once.
      let hot = street.Heat(f) >= RNBossHuntRules.HeatNeeded();
      let text = open ? "READY: " + why : why;
      // Compared without the numbers that drift (heat, hours left), so a cooling bar or a running clock logs once.
      let key = StrBeginsWith(why, "heat ") ? "heat" : (StrBeginsWith(why, "on cooldown") ? "cooldown" : text);
      let fresh = (hot || at >= 0) && NotEquals(key, said);
      if fresh {
        RNLog("boss hunt check, " + RNRules.FactionName(f) + ": " + text);
        if at >= 0 {
          this.m_bossWhy[at] = key;
        } else {
          ArrayPush(this.m_bossGangs, f);
          ArrayPush(this.m_bossWhy, key);
        }
      }
      if open {
        this.CallHead(core, f, fresh);
      }
    }
  }

  // The boss trigger is met for gang f: its head is called out (see CallBosses).
  // fresh: the READY line was just logged, so a reason the head can't come is logged with it, once.
  private func CallHead(core: ref<RealNRAGESystem>, f: CName, fresh: Bool) -> Void {
    let head = this.HeadOf(core, f);
    if !IsDefined(head) {
      if fresh {
        RNLog("boss hunt check, " + RNRules.FactionName(f) + ": met, but the head's seat is empty (dead, presumed dead or not refilled yet)");
      }
      return;
    }
    if head.state != RNState.Waiting() || head.Pending() || head.tracked {
      if fresh {
        RNLog("boss hunt check, " + RNRules.FactionName(f) + ": met, but " + head.Name() + (head.tracked ? " is V's tracked lead (waits at their hideout)" : " is busy (out or pending)"));
      }
      return;
    }
    let changed = false;
    if head.hate < RNHeatRules.BountyHate() {
      head.hate = RNHeatRules.BountyHate();
      changed = true;
    }
    if head.origin == RNOrigin.None() {
      head.origin = RNOrigin.Contract();
      changed = true;
    }
    if head.returnAt > core.Now() {
      head.returnAt = core.Now();
      changed = true;
    }
    if changed {
      RNLog("boss hunt: the " + RNRules.FactionName(f) + " call out their head, " + head.Name() + " (hate " + ToString(head.hate) + "): due now");
    }
  }

  // Who may turn up in the world without a grudge (a sighting, or a tracked lead): the faction's heat stage must
  // reach his rank (RNStreetRules.RankMayComeOut); the head also needs a lead from one of his lieutenants.
  public func MayComeOut(rec: ref<NemesisRecord>) -> Bool {
    if RNRules.IsBossRank(rec.rank) && !rec.exposed {
      return false;
    }
    let city = RNStreetSystem.Get(this.GetGameInstance()).CityStanding(rec.gang);
    return RNStreetRules.RankMayComeOut(rec.rank, city.fear, city.respect);
  }

  // The lead V is tracking, whether or not the heat lets them out yet.
  private func TrackedRecord(core: ref<RealNRAGESystem>) -> ref<NemesisRecord> {
    for r in core.Records() {
      if r.alive && r.tracked && !r.crew && r.state != RNState.Hunting() {
        return r;
      }
    }
    return null;
  }

  // Anyone revealed can be tracked and is at their hideout whatever the heat (owner, 13:59): revealing them is what
  // the heat gates (RNStreetRules.MayRevealAbove).
  private func TrackedLead(core: ref<RealNRAGESystem>) -> ref<NemesisRecord> {
    return this.TrackedRecord(core);
  }

  // CONTACTS > LEADS (owner 19:31): V drops a lead they don't want. It leaves the list, its journal quest and pin go,
  // and a fixer's bounty on them is off. Nothing else about them changes (they still remember V).
  public func DropLead(recId: Int32) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = core.FindRecord(recId);
    if !IsDefined(rec) || !rec.exposed || rec.crew {
      return false;
    }
    this.ForgetLead(rec);
    this.UpdateLeadPin(core, this.TrackedRecord(core));
    RNLog("lead dropped by V: " + rec.Describe());
    return true;
  }

  // Every lead V is not tracking right now (clears out old ones, from older builds too). How many went.
  public func DropIdleLeads() -> Int32 {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let n = 0;
    for r in core.Records() {
      if r.exposed && !r.tracked && !r.crew {
        this.ForgetLead(r);
        n += 1;
      }
    }
    RNLog("leads dropped by V: " + ToString(n));
    return n;
  }

  public func IdleLeadCount() -> Int32 {
    let n = 0;
    for r in RealNRAGESystem.Get(this.GetGameInstance()).Records() {
      if r.Active() && r.exposed && !r.tracked && !r.crew {
        n += 1;
      }
    }
    return n;
  }

  private func ForgetLead(rec: ref<NemesisRecord>) -> Void {
    RNJobs.Get(this.GetGameInstance()).Forget(rec.id);
    rec.exposed = false;
    rec.tracked = false;
    rec.leadAt = 0.0;
    rec.sentBy = n"";
    rec.bounty = 0;
  }

  // V answered a fixer's job in the phone: go after them (Track toggles, so only if not tracked already).
  public func TrackFromPhone(recId: Int32) -> Void {
    let rec = RealNRAGESystem.Get(this.GetGameInstance()).FindRecord(recId);
    if IsDefined(rec) && rec.alive && rec.exposed && !rec.tracked {
      this.Track(recId);
    }
  }

  // From the CONTACTS screen: V goes after an exposed member. Only one at a time. False if he can't be tracked.
  public func Track(recId: Int32) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = core.FindRecord(recId);
    if !IsDefined(rec) || !rec.alive || !rec.exposed || rec.crew {
      return false;
    }
    let was = rec.tracked;
    for r in core.Records() {
      r.tracked = false;
    }
    rec.tracked = !was;
    if rec.tracked {
      RealNRAGESystem.Get(this.GetGameInstance()).AddEvent(RNEventKind.Tracked(), rec.gang, n"", rec.id, 0, rec.rank);
    }
    // A lead's hideout stays where it is when V tracks them again, even with V close by (friend's test: tracking
    // again moved Sideswipe from hideout #2 to #7 and back, once 600 m off). It only changes when the hideout falls
    // to another gang or V clears it (UpdateLeadPin). A new hideout is never picked close to V (AssignHideout).
    if rec.tracked && !this.AssignHideout(core, rec, new Vector4(0.0, 0.0, 0.0, 1.0), false)
        && !(IsDefined(GetPlayer(this.GetGameInstance())) && this.HideoutNear(core, rec, GetPlayer(this.GetGameInstance()).GetWorldPosition())) {
      RNNotify(this.GetGameInstance(), "Tracking " + rec.Nick() + ". Nobody knows where the " + RNRules.FactionName(rec.gang)
        + " hole up yet: their hideouts show up as V runs into them.");
    }
    this.EnsureTicking();
    // Pin (or unpin) now rather than on the next tick, so the map shows it as soon as the menu closes.
    this.UpdateLeadPin(core, this.TrackedRecord(core));
    // Tracked again while they are out at their camp (play test 20:11: untrack and track again lost the job, so
    // beating them closed nothing): the job quest comes back.
    if rec.tracked && this.m_huntIsTarget && this.m_huntRecId == rec.id {
      let jobs = RNJobs.Get(this.GetGameInstance());
      jobs.Open(this.JobKindFor(rec), rec.id);
      jobs.OnlyLead(this.JobKindFor(rec), rec.id);
    }
    RNLog((rec.tracked ? "tracking " : "stopped tracking ") + rec.Describe() + ", hideout #" + ToString(rec.hideout)
      + ", pin " + ToString(this.m_leadPin.value));
    return true;
  }

  // ---- Phase 3: hideouts (camps) ----

  // A lead whose faction has no hideout known yet: whoever sold V the lead knows a place, a few hundred metres from
  // where V is (past the distance at which a lead is placed, so V has to go there). False if none could be found.
  // A point inside or on a tower: far above the nearest traffic lane (RoadNear finds lanes within about 75 m); where no
  // lane is found the point is allowed (open ground, the Badlands). The same height the spawn guard uses.
  private func HideoutInTower(pos: Vector4) -> Bool {
    let lane: Vector4;
    if !this.RoadNear(pos, 0.0, false, lane) {
      return false;
    }
    return pos.Z - lane.Z >= RNSpawnSpot.TowerHeight();
  }

  public func HideoutNear(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, center: Vector4) -> Bool {
    if this.AssignHideout(core, rec, center, false) {
      return true;
    }
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let district = RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict();
    let i = 0;
    while i < 8 {
      let angle = RandRangeF(0.0, 6.2831);
      let dist = RandRangeF(300.0, 450.0);
      let spot = new Vector4(center.X + CosF(angle) * dist, center.Y + SinF(angle) * dist, center.Z, 1.0);
      let r = nav.FindPointInSphereOnlyHumanNavmesh(spot, 40.0, NavGenAgentSize.Human, false);
      if Equals(r.status, worldNavigationRequestStatus.OK) && !this.HideoutInTower(r.point) {
        let h = turf.Learn(rec.gang, r.point, district, core.Now());
        if IsDefined(h) && Equals(h.gang, rec.gang) {
          rec.hideout = h.id;
          RNLog("hideout: " + rec.Name() + " holes up at #" + ToString(h.id) + ", a place the seller knew");
          return true;
        }
      }
      i += 1;
    }
    RNLog("hideout: no place found near V for " + rec.Name());
    return false;
  }

  // A lead V knows about holes up at one of their faction's hideouts. fallback: a spot to use (and remember as a
  // hideout) if the faction has none known yet, such as where V questioned one of them. False if none.
  public func AssignHideout(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, fallback: Vector4, hasFallback: Bool) -> Bool {
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    if rec.hideout != 0 && IsDefined(turf.FindHideout(rec.hideout)) && Equals(turf.FindHideout(rec.hideout).gang, rec.gang) {
      return true;
    }
    let player = GetPlayer(this.GetGameInstance());
    let vPos = IsDefined(player) ? player.GetWorldPosition() : fallback;
    let h = turf.PickFor(rec.gang, rec.district, vPos, RNTurfRules.LeadMinDistance());
    // Never a hideout up a tower, even one saved before this rule (owner 13:33).
    if IsDefined(h) && this.HideoutInTower(new Vector4(h.x, h.y, h.z, 1.0)) {
      RNLog("hideout: #" + ToString(h.id) + " is up a tower, not used");
      h = null;
    }
    if !IsDefined(h) && hasFallback && !this.HideoutInTower(fallback) {
      h = turf.Learn(rec.gang, fallback, RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict(), core.Now());
    }
    if !IsDefined(h) {
      rec.hideout = 0;
      return false;
    }
    rec.hideout = h.id;
    if TDBID.IsValid(h.district) {
      rec.district = h.district;
    }
    RNLog("hideout: " + rec.Name() + " holes up at #" + ToString(h.id) + " in " + RNStreetSystem.DistrictName(h.district));
    return true;
  }

  // The district a lead holes up in, for talk ("" if nobody knows; then their own district, if any).
  public func HideoutDistrict(rec: ref<NemesisRecord>) -> String {
    let h = rec.hideout != 0 ? RNTurfSystem.Get(this.GetGameInstance()).FindHideout(rec.hideout) : null;
    if IsDefined(h) && TDBID.IsValid(h.district) {
      return RNStreetSystem.DistrictName(h.district);
    }
    return TDBID.IsValid(rec.district) ? RNStreetSystem.DistrictName(rec.district) : "the city";
  }

  // Where a lead is, for messages and CONTACTS: "a Tyger Claws hideout in Kabuki, about 600 m north-east of V", or ""
  // if nobody knows. The district is left out when the game didn't say (it used to read "in Night City").
  public func HideoutText(rec: ref<NemesisRecord>) -> String {
    if rec.hideout == 0 {
      return "";
    }
    let h = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(rec.hideout);
    if !IsDefined(h) {
      return "";
    }
    let text = "a " + RNRules.FactionName(NotEquals(h.gang, n"") ? h.gang : rec.gang) + " hideout";
    if TDBID.IsValid(h.district) {
      text += " in " + RNStreetSystem.DistrictName(h.district);
    }
    let player = GetPlayer(this.GetGameInstance());
    if IsDefined(player) {
      text += ", " + RNWhere.FromV(player.GetWorldPosition(), h.Position());
    }
    return text;
  }

  // One map pin, on the tracked lead's hideout, while the faction's heat lets them out. Made again after a load.
  private func UpdateLeadPin(core: ref<RealNRAGESystem>, lead: ref<NemesisRecord>) -> Void {
    // A hideout lost in a raid or cleared by V: the lead moves to another.
    if IsDefined(lead) && lead.hideout != 0 {
      let held = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(lead.hideout);
      if !IsDefined(held) || NotEquals(held.gang, lead.gang) {
        lead.hideout = 0;
      }
    }
    if IsDefined(lead) && lead.hideout == 0 {
      // Nowhere of theirs known yet: they hole up somewhere a few hundred metres off (a lead V paid for must lead
      // somewhere).
      let player = GetPlayer(this.GetGameInstance());
      if IsDefined(player) {
        this.HideoutNear(core, lead, player.GetWorldPosition());
      }
    }
    // The pin stays through the lead's camp (CampPoll moves it onto them): a new pin there was only tracked for GPS
    // once the map opened (play tests 2026-12-08: 3 of 9 camps).
    let want = IsDefined(lead) && lead.hideout != 0;
    if want && this.m_leadPin.value != 0ul && this.m_leadPinRec == lead.id && this.m_leadPinHideout == lead.hideout {
      if this.m_leadPinMoved && !(this.m_huntIsTarget && this.m_huntRecId == lead.id) {
        let back = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(lead.hideout);
        if IsDefined(back) {
          let bp = back.Position();
          bp.Z += 2.0;
          GameInstance.GetMappinSystem(this.GetGameInstance()).SetMappinPosition(this.m_leadPin, bp);
          RNLog("lead pin: back on hideout #" + ToString(back.id) + " (the camp is over)");
        }
        this.m_leadPinMoved = false;
      }
      return;
    }
    this.m_leadPinMoved = false;
    let mappins = GameInstance.GetMappinSystem(this.GetGameInstance());
    if this.m_leadPin.value != 0ul {
      mappins.UnregisterMappin(this.m_leadPin);
      this.m_leadPin.value = 0ul;
    }
    if !IsDefined(lead) {
      // Nobody tracked any more: a job quest still open went cold (a lead V got was closed when V got them).
      let jobs = RNJobs.Get(this.GetGameInstance());
      jobs.Drop(RNJobKind.Bounty());
      jobs.Drop(RNJobKind.Lead());
      jobs.Drop(RNJobKind.Contract());
    }
    if !want {
      return;
    }
    let h = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(lead.hideout);
    if !IsDefined(h) {
      return;
    }
    // Journal jobs (Nemesis/Journal.reds): the lead is a minor quest with a quest pin; otherwise the bounty marker.
    // A pin on a fixed spot needs a static mappin definition: the dynamic one only draws when it follows an object
    // (play test 12:29: "Marked on the map" but no pin).
    let kind = this.JobKindFor(lead);
    let jobsNow = RNJobs.Get(this.GetGameInstance());
    let journal = jobsNow.Open(kind, lead.id);
    jobsNow.OnlyLead(kind, lead.id);
    let pin = RNJobs.Pin(journal);
    let pos = h.Position();
    pos.Z += 2.0;
    this.m_leadPin = mappins.RegisterMappin(pin, pos);
    this.m_campWaitSince = 0.0;
    this.m_pinTracked = false;
    ArrayClear(this.m_pinDrawnLogged);
    let first = this.m_leadPinRec != lead.id;
    this.m_leadPinRec = lead.id;
    this.m_leadPinHideout = lead.hideout;
    let vAt = IsDefined(GetPlayer(this.GetGameInstance())) ? GetPlayer(this.GetGameInstance()).GetWorldPosition() : pos;
    RNLog("lead pin: " + lead.Name() + " at hideout #" + ToString(h.id) + " (mappin " + ToString(this.m_leadPin.value) + ") at "
      + FloatToStringPrec(pos.X, 0) + "," + FloatToStringPrec(pos.Y, 0) + "," + FloatToStringPrec(pos.Z, 0) + ", "
      + FloatToStringPrec(Vector4.Distance(vAt, pos), 0) + " m from V");
    if first {
      core.AddEvent(RNEventKind.LeadSurfaced(), lead.gang, n"", lead.id, 0, lead.rank, h.id);
      if !journal {
        RNNotify(this.GetGameInstance(), RNRules.Title(lead.gang, lead.rank) + " " + lead.Name() + " is holed up at "
          + this.HideoutText(lead) + ". Marked on your map.");
      }
    }
  }

  // Arrival at the tracked lead's hideout (play test 20:25, 2026-12-07: a fixer's target never came, a lead came late).
  // Once a real second: within Camp.SpawnDistance of the hideout they are placed when the spot is out of V's sight or
  // behind V, or in view but still Camp.InViewMinDistance or more away (too far to see them appear); closer and in
  // view, after Camp.WaitSeconds at the latest. No "go away first" step: a target V walks straight up to still comes.
  private func CampPoll() -> Void {
    if this.RealNow() - this.m_campPollAt < 1.0 {
      return;
    }
    this.m_campPollAt = this.RealNow();
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    let core = RealNRAGESystem.Get(game);
    // A crew member held hostage comes first (play test 2026-12-08 20:13: the rescue sat in the 10 s tick behind every
    // event gap and never came while a lead's camp was up nearby). True: the rescue is near, so no lead camp now.
    this.FollowLeadPin();
    if this.HostagePoll(core, player) {
      return;
    }
    if !IsDefined(player) || !IsDefined(core) || player.IsReplacer() || this.m_huntRecId != 0 || !this.m_loadWaited
        || RNInMenu(game) || RNSpawnSpot.Zone(game, player) == 0 || RNSpawnSpot.SafeHere(game, player) {
      return;
    }
    let lead = this.TrackedLead(core);
    if !IsDefined(lead) || lead.hideout == 0 || lead.state == RNState.Hunting() {
      this.m_campWaitSince = 0.0;
      return;
    }
    // The tracked lead holds V's crew member: the rescue places them with the hostage, not a plain camp (else beating
    // them closed the job with no hostage ever seen).
    let held = this.Hostage(core);
    if IsDefined(held) && held.captorId == lead.id {
      this.m_campWaitSince = 0.0;
      return;
    }
    let h = RNTurfSystem.Get(game).FindHideout(lead.hideout);
    if !IsDefined(h) {
      return;
    }
    let away = Vector4.Distance(player.GetWorldPosition(), h.Position());
    if away > RNCampRules.SpawnDistance() {
      this.m_campWaitSince = 0.0;
      return;
    }
    // Never placed right next to V, whether behind V or out of sight (play test 2026-12-08 20:00: placed 7 m off,
    // "behind V", after waiting at 16 m in view). V steps back past this and they are there.
    if away < RNCampRules.MinDistance() {
      this.CampWhy(lead, away, "V is closer than " + FloatToStringPrec(RNCampRules.MinDistance(), 0) + " m");
      return;
    }
    if RNSpawnSpot.Busy(game, player) || this.RealNow() < this.m_calmAt {
      this.CampWhy(lead, away, "V is in a conversation or scene");
      return;
    }
    if RNLivingCity.Get(game).StoryBusy() {
      this.HuntWhy("the tracked lead's camp waits: V is on a story objective");
      this.CampWhy(lead, away, "V is on a story objective");
      return;
    }
    if this.m_campWaitSince <= 0.0 {
      this.m_campWaitSince = this.RealNow();
    }
    let waited = this.RealNow() - this.m_campWaitSince;
    let why = "";
    if RNSpawnSpot.OutOfSight(game, player, h.Position()) {
      why = "out of sight";
    } else if RNSpawnSpot.Behind(player, h.Position()) {
      why = "behind V";
    } else if away >= RNCampRules.InViewMinDistance() {
      why = "in view, far enough off";
    } else if waited >= RNCampRules.WaitSeconds() {
      why = "in view, placed after waiting " + FloatToStringPrec(waited, 0) + " s";
    }
    if Equals(why, "") {
      this.CampWhy(lead, away, "the spot is in V's view");
      return;
    }
    RNLog("camp: placing " + lead.Name() + " (#" + ToString(lead.id) + ", " + RNJobKind.Name(this.JobKindFor(lead)) + ") at hideout #"
      + ToString(h.id) + ", V " + FloatToStringPrec(away, 0) + " m off, " + why);
    this.m_campWaitSince = 0.0;
    this.m_campWhy = "";
    this.StartCamp(core, player, lead, h);
  }

  // While the tracked lead is in their camp, the hideout pin follows them (once a real second, from CampPoll).
  private func FollowLeadPin() -> Void {
    if !this.m_leadPinMoved || this.m_leadPin.value == 0ul || !this.m_huntIsTarget || this.m_huntRecId != this.m_leadPinRec {
      return;
    }
    let him = GameInstance.GetDynamicEntitySystem().GetEntity(this.m_huntNemesisId) as ScriptedPuppet;
    if !IsDefined(him) || him.IsDead() {
      return;
    }
    let p = him.GetWorldPosition();
    p.Z += 2.0;
    GameInstance.GetMappinSystem(this.GetGameInstance()).SetMappinPosition(this.m_leadPin, p);
  }

  // Why the camp is not placed yet, logged when it changes and every 10 real seconds while it holds.
  private func CampWhy(lead: ref<NemesisRecord>, away: Float, why: String) -> Void {
    if NotEquals(why, this.m_campWhy) || this.RealNow() - this.m_campLogAt > 10.0 {
      this.m_campWhy = why;
      this.m_campLogAt = this.RealNow();
      RNLog("camp: " + lead.Name() + " waits, V " + FloatToStringPrec(away, 0) + " m off: " + why);
    }
  }

  // The journal job a tracked lead is: a fixer's bounty, the contract target, or V's own lead.
  private func JobKindFor(lead: ref<NemesisRecord>) -> Int32 {
    return NotEquals(lead.sentBy, n"") ? RNJobKind.Bounty()
      : (RNLivingCity.Get(this.GetGameInstance()).ContractTarget() == lead.id ? RNJobKind.Contract() : RNJobKind.Lead());
  }

  // V is near the tracked lead's hideout: they and their people are there, not expecting V.
  private func StartCamp(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, rec: ref<NemesisRecord>, h: ref<RNHideout>) -> Void {
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let spot = h.Position();
    let r = nav.FindPointInSphereOnlyHumanNavmesh(spot, 10.0, NavGenAgentSize.Human, false);
    if Equals(r.status, worldNavigationRequestStatus.OK) {
      spot = r.point;
    }
    // The hideout may lie inside or on top of a building (a made-up one most of all). Now that V is close and the
    // ground is loaded, look for a street-level spot with open sky nearby and move the hideout (and so the pin) there.
    let street = this.CampSpot(player, h.Position(), spot);
    RNLog("camp spot: hideout at " + FloatToStringPrec(h.x, 0) + "," + FloatToStringPrec(h.y, 0) + "," + FloatToStringPrec(h.z, 0)
      + ", snapped " + FloatToStringPrec(spot.X, 0) + "," + FloatToStringPrec(spot.Y, 0) + "," + FloatToStringPrec(spot.Z, 0)
      + (RNSpawnSpot.StreetLevel(this.GetGameInstance(), player, spot, RNSpawnSpot.CampHeightDifference()) ? " (street level)" : " (INSIDE or off level)")
      + ", using " + FloatToStringPrec(street.X, 0) + "," + FloatToStringPrec(street.Y, 0) + "," + FloatToStringPrec(street.Z, 0)
      + (RNSpawnSpot.StreetLevel(this.GetGameInstance(), player, street, RNSpawnSpot.CampHeightDifference()) ? " (street level)" : " (no street spot found)"));
    spot = street;
    h.x = spot.X;
    h.y = spot.Y;
    h.z = spot.Z;
    this.m_huntIsTarget = true;
    this.m_huntVChose = true;
    this.m_pinTarget = true;
    this.m_campHideout = h.id;
    if this.m_leadPin.value != 0ul {
      let mp = GameInstance.GetMappinSystem(this.GetGameInstance());
      let pp = spot;
      pp.Z += 2.0;
      mp.SetMappinPosition(this.m_leadPin, pp);
      this.m_leadPinMoved = true;
      let gps = mp.GetManuallyTrackedMappinID();
      RNLog("lead pin: kept for the camp (mappin " + ToString(this.m_leadPin.value) + "), moved to the camp spot; GPS tracked "
        + ToString(gps.value == this.m_leadPin.value));
    }
    this.SpawnHunt(core, player, rec, spot, false);
    RNLog("camp: " + rec.Name() + " placed at hideout #" + ToString(h.id));
  }

  // The spot nearest the hideout that is on open ground at about V's level. Tries the snapped point first, then
  // points on rings round the hideout; if the ground check never passes, the snapped point is used as before.
  private func CampSpot(player: ref<PlayerPuppet>, centre: Vector4, snapped: Vector4) -> Vector4 {
    let game = this.GetGameInstance();
    let maxDz = RNSpawnSpot.CampHeightDifference();
    if RNSpawnSpot.StreetLevel(game, player, snapped, maxDz) {
      return snapped;
    }
    let nav = GameInstance.GetNavigationSystem(game);
    let vpos = player.GetWorldPosition();
    let vz = vpos.Z;
    let ring = 0;
    while ring < 5 {
      let dist = 8.0 + Cast<Float>(ring) * 12.0;
      let tries = 0;
      while tries < 8 {
        let angle = RandRangeF(0.0, 6.2831);
        let c = new Vector4(centre.X + CosF(angle) * dist, centre.Y + SinF(angle) * dist, vz, 1.0);
        let r = nav.FindPointInSphereOnlyHumanNavmesh(c, 6.0, NavGenAgentSize.Human, false);
        if Equals(r.status, worldNavigationRequestStatus.OK) && RNSpawnSpot.StreetLevel(game, player, r.point, maxDz) {
          return r.point;
        }
        tries += 1;
      }
      ring += 1;
    }
    return snapped;
  }

  // V cleared a hideout by beating or killing the one who held it: it lies empty for a while.
  private func ClearHideout(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>) -> Void {
    let h = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(rec.hideout);
    if !IsDefined(h) || NotEquals(h.gang, rec.gang) {
      return;
    }
    core.AddEvent(RNEventKind.HideoutCleared(), h.gang, n"", rec.id, 0, rec.rank, h.id);
    RNNotify(this.GetGameInstance(), "V cleared the " + RNRules.FactionName(h.gang) + " hideout in " + RNStreetSystem.DistrictName(h.district) + ".");
    h.gang = n"";
    h.changedAt = core.Now();
    RNStreetSystem.Get(this.GetGameInstance()).Shift(rec.gang, RNStreetRules.FearForKilling(), RNStreetRules.RespectForKilling());
  }


  public func OnGrabbed(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let check = new NemesisInterrogation();
    check.director = this;
    check.npc = npc;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(check, RNStreetRules.InterrogateSeconds(), false);
  }

  public func Interrogate(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    if !StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.Grappled") {
      return;
    }
    this.GetIntel(npc, RNIntelMode.Grab(), -1, 0.0);
  }

  // A ganger V may still question (or jack into): a nemesis faction, not V's crew, not asked before.
  public func CanQuestion(npc: ref<ScriptedPuppet>) -> Bool {
    if !IsDefined(npc) || npc.IsDead() {
      return false;
    }
    let hash = EntityID.GetHash(npc.GetEntityID());
    if ArrayContains(this.m_talked, hash) {
      return false;
    }
    let core = RealNRAGESystem.Get(npc.GetGame());
    let rec = core.RecordForEntity(npc.GetEntityID());
    if IsDefined(rec) && (rec.crew || rec.IsSpike()) {
      return false;
    }
    let gang = IsDefined(rec) ? rec.gang : TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    return RNRules.IsNemesisFaction(gang);
  }

  // The game's loot prompt on a downed ganger waits until V has finished with the interrogation (owner 16:24):
  // true while they may still be questioned and have not refused. Talking, jacking in or a refusal frees the loot.
  public func WithholdLoot(npc: ref<ScriptedPuppet>) -> Bool {
    // Off by default since questioning moved to the crouch key (owner 21:02: F loots at once, C interrogates);
    // rules.yaml Talk.HoldLoot 1 brings the old hold back.
    if RNData.Int("Talk.HoldLoot", 0) == 0 {
      return false;
    }
    if !IsDefined(npc) || npc.IsDead() || !ScriptedPuppet.IsDefeated(npc) {
      return false;
    }
    let hash = EntityID.GetHash(npc.GetEntityID());
    // After a refusal the loot stays away for as long as the panel offers another ask (owner 17:40: it showed while
    // the fear panel said BREAKING); it is free while they won't talk.
    if ArrayContains(this.m_refused, hash) && !ArrayContains(this.m_askable, hash) {
      return false;
    }
    return this.CanQuestion(npc);
  }

  // The fear panel tells the director whether the one V is looking at can be asked right now; when that flips on a
  // body that refused earlier, its loot prompt is made again so it hides or shows.
  private let m_askable: array<Uint32>;
  public func NoteAsk(npc: ref<ScriptedPuppet>, can: Bool) -> Void {
    let hash = EntityID.GetHash(npc.GetEntityID());
    let was = ArrayContains(this.m_askable, hash);
    if Equals(can, was) {
      return;
    }
    if can {
      ArrayPush(this.m_askable, hash);
      if ArraySize(this.m_askable) > 32 {
        ArrayErase(this.m_askable, 0);
      }
    } else {
      ArrayRemove(this.m_askable, hash);
    }
    if ArrayContains(this.m_refused, hash) {
      this.RefreshLoot(npc);
    }
  }

  // Ganglers V burned out with a jack-in: entity hash and how they were down before it.
  private let m_burnHash: array<Uint32>;
  private let m_burnPrev: array<Int32>;

  private func NoteBurn(id: EntityID, prev: Int32) -> Void {
    ArrayPush(this.m_burnHash, EntityID.GetHash(id));
    ArrayPush(this.m_burnPrev, prev);
    if ArraySize(this.m_burnHash) > 16 {
      ArrayErase(this.m_burnHash, 0);
      ArrayErase(this.m_burnPrev, 0);
    }
  }

  // How they were down before the burnout (an RNCause), or -1 if this wasn't a burnout. Forgotten once asked.
  private func TakeBurn(id: EntityID) -> Int32 {
    let i = ArrayFindFirst(this.m_burnHash, EntityID.GetHash(id));
    if i < 0 {
      return -1;
    }
    let prev = this.m_burnPrev[i];
    ArrayErase(this.m_burnHash, i);
    ArrayErase(this.m_burnPrev, i);
    return prev;
  }

  // What the fear rules need about a downed ganger: who, how high they stand, how much they hate V, how afraid their
  // faction already is of V here.
  public func FearInfo(npc: ref<ScriptedPuppet>) -> ref<RNFearInfo> {
    let info = new RNFearInfo();
    let core = RealNRAGESystem.Get(npc.GetGame());
    let rec = core.RecordForEntity(npc.GetEntityID());
    let gang = IsDefined(rec) ? rec.gang : TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    info.name = IsDefined(rec) ? rec.Nick() : "The " + RNRules.FactionName(gang) + " ganger";
    info.rank = IsDefined(rec) ? rec.rank : 0;
    info.hate = IsDefined(rec) ? rec.hate : 0;
    info.spared = IsDefined(rec) ? rec.spared : 0;
    info.beaten = IsDefined(rec) && rec.timesBeatenByV > 0;
    let street = RNStreetSystem.Get(npc.GetGame());
    info.factionFear = street.StandingAt(gang, street.CurrentDistrict()).fear;
    // Their character: a named member's by id, a plain ganger's by who they are in the world.
    let seed = IsDefined(rec) ? rec.id : Cast<Int32>(EntityID.GetHash(npc.GetEntityID()) % 100000u) + 1000;
    info.profile = RNFearProfile.Make(seed, info.rank);
    info.profile.loyalty = IsDefined(rec) ? rec.Loyalty() : info.profile.loyalty;
    return info;
  }

  // The downed ganger the fear panel is on (entity hash, 0 for none): blows V lands on them do no damage, they are
  // only meant to frighten (owner 16:20: a melee hit killed them).
  private let m_captiveHash: Uint32;

  public func SetCaptive(hash: Uint32) -> Void {
    this.m_captiveHash = hash;
  }

  public func IsCaptive(hash: Uint32) -> Bool {
    return this.m_captiveHash != 0u && this.m_captiveHash == hash;
  }

  // Hits V landed on someone since the fear panel last asked about them (entity hashes), one entry per hit.
  private let m_hurtHashes: array<Uint32>;

  public func TakeHurt(hash: Uint32) -> Int32 {
    let n = 0;
    let i = ArraySize(this.m_hurtHashes) - 1;
    while i >= 0 {
      if this.m_hurtHashes[i] == hash {
        ArrayErase(this.m_hurtHashes, i);
        n += 1;
      }
      i -= 1;
    }
    return n;
  }

  // False once they have refused: asking again is off, jacking in stays as the backup (owner 14:36).
  // Fear is where it stands now: after a refusal V can ask again once it has risen enough (owner 15:43).
  public func CanAsk(npc: ref<ScriptedPuppet>, fear: Float) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let i = ArrayFindFirst(this.m_refused, EntityID.GetHash(npc.GetEntityID()));
    return i < 0 || fear >= this.m_refusedFear[i] + RNFearRules.AskAgainRise();
  }

  // Whether V can offer this downed ganger a place in the crew: a named member below the heads, crew not full, and
  // one offer only.
  public func CanRecruit(npc: ref<ScriptedPuppet>) -> Bool {
    if !IsDefined(npc) || !this.CanQuestion(npc) {
      return false;
    }
    let core = RealNRAGESystem.Get(npc.GetGame());
    let rec = core.RecordForEntity(npc.GetEntityID());
    if !IsDefined(rec) || rec.crew || rec.rank >= 4 || RNRules.IsBossRank(rec.rank) {
      return false;
    }
    if this.CrewSize(core) >= RNStreetRules.MaxCrew() {
      return false;
    }
    return !ArrayContains(this.m_recruitTried, EntityID.GetHash(npc.GetEntityID()));
  }

  // V offers a downed ganger a place in the crew (owner 20:19). The chance comes from their fear and is always low.
  // Returns the fear lost to a refusal (0 on success).
  public func TryRecruit(npc: ref<ScriptedPuppet>, fear: Float) -> Float {
    if !this.CanRecruit(npc) {
      return 0.0;
    }
    let game = npc.GetGame();
    let core = RealNRAGESystem.Get(game);
    let rec = core.RecordForEntity(npc.GetEntityID());
    ArrayPush(this.m_recruitTried, EntityID.GetHash(npc.GetEntityID()));
    if ArraySize(this.m_recruitTried) > 64 {
      ArrayErase(this.m_recruitTried, 0);
    }
    let p = RNStreetRules.RecruitPercent(rec.rank, rec.hate, Cast<Int32>(fear));
    let roll = RandRange(0, 100);
    RNLog("recruit: " + rec.Describe() + ", fear " + FloatToStringPrec(fear, 0) + ", roll " + ToString(roll) + " < " + ToString(p) + "?");
    if roll < p {
      this.JoinCrew(core, rec);
      RNNotifyUrgent(game, rec.Nick() + " takes the offer and rides with V.");
      this.RefreshLoot(npc);
      return 0.0;
    }
    let lines = [" spits at the offer.", " says V can keep the crew.", " would rather bleed out.", " laughs, then stops, then says no."];
    RNNotifyUrgent(game, rec.Nick() + lines[RandRange(0, ArraySize(lines))]);
    this.RefreshLoot(npc);
    return 25.0;
  }

  // Intel from a ganger (owner, 12:23): grabbed and held, questioned while down (they may refuse), or jacked into
  // by force (they always give it up, but their synapses may burn out and kill them).
  // fearChance: the chance the fear panel showed (0..100) for a question, or -1 to use the plain rule (a grab).
  // Returns the fear lost to a refusal (0 otherwise) so the panel can take it off.
  public func GetIntel(npc: ref<ScriptedPuppet>, mode: Int32, opt fearChance: Int32, opt fear: Float) -> Float {
    if !this.CanQuestion(npc) || (mode != RNIntelMode.JackIn() && !this.CanAsk(npc, fear)) {
      return 0.0;
    }
    let game = npc.GetGame();
    let hash = EntityID.GetHash(npc.GetEntityID());
    let core = RealNRAGESystem.Get(game);
    let street = RNStreetSystem.Get(game);
    let rec = core.RecordForEntity(npc.GetEntityID());
    let gang = IsDefined(rec) ? rec.gang : TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    this.EnsureRoster(core);
    let rank = IsDefined(rec) ? rec.rank : 0;
    let who = IsDefined(rec) ? rec.Nick() : "The " + RNRules.FactionName(gang) + " ganger";
    let here = street.StandingAt(gang, street.CurrentDistrict());
    street.Shift(gang, RNStreetRules.FearForInterrogating() * (mode == RNIntelMode.JackIn() ? 2 : 1), 0);
    if IsDefined(rec) {
      rec.fear = RNRules.Clamp(rec.fear + RNStreetRules.FearFromInterrogation(), 0, 100);
    }
    let whoId = IsDefined(rec) ? rec.id : 0;
    if mode != RNIntelMode.JackIn() {
      let roll = RandRange(0, 100);
      let need = fearChance >= 0 && mode == RNIntelMode.Question() ? fearChance : RNIntelMode.TalkPercent(mode, rank, here.fear);
      RNLog("interrogation (mode " + ToString(mode) + "): " + who + " (rank " + ToString(rank) + "), roll " + ToString(roll) + " < " + ToString(need) + "?");
      if roll >= need {
        // Refused: no second ask until fear has risen, but jacking in is still there (owner 14:36, 15:43).
        let at = ArrayFindFirst(this.m_refused, hash);
        if at >= 0 {
          this.m_refusedFear[at] = fear;
        } else {
          ArrayPush(this.m_refused, hash);
          ArrayPush(this.m_refusedFear, fear);
          if ArraySize(this.m_refused) > 64 {
            ArrayErase(this.m_refused, 0);
            ArrayErase(this.m_refusedFear, 0);
          }
        }
        core.AddEvent(RNEventKind.NoTalk(), gang, n"", 0, whoId, Max(rank, 1) + 1, 1);
        RNNotifyUrgent(game, who + " won't talk.");
        this.RefreshLoot(npc);
        return RNFearRules.RefusalCost();
      }
    } else {
      RNLog("jack-in: " + who + " (rank " + ToString(rank) + ")");
    }
    ArrayPush(this.m_talked, hash);
    if ArraySize(this.m_talked) > 64 {
      ArrayErase(this.m_talked, 0);
    }
    let burned = false;
    let jackIntel = true;
    if mode == RNIntelMode.JackIn() {
      // The owner 16:41: a jack-in guarantees nothing. A burnout gives no intel at all; with no burnout, the higher they
      // stand the likelier the ICE keeps what they know from V.
      let burn = RandRange(0, 100);
      let risk = RNJackSkill.Burnout(game, rank);
      burned = burn < risk;
      RNLog("jack-in burnout roll " + ToString(burn) + " < " + ToString(risk) + "?");
      if !burned {
        let got = RandRange(0, 100);
        let chance = RNJackSkill.Intel(game, rank);
        jackIntel = got < chance;
        RNLog("jack-in intel roll " + ToString(got) + " < " + ToString(chance) + "?");
        if !jackIntel {
          core.AddEvent(RNEventKind.NoTalk(), gang, n"", 0, whoId, Max(rank, 1) + 1, 4);
          RNNotifyUrgent(game, "V finds nothing useful in " + who + "'s head.");
        }
      }
    }
    let told: ref<NemesisRecord>;
    if mode != RNIntelMode.JackIn() || (!burned && jackIntel) {
      told = this.TellLead(npc, rec, gang, rank, who, whoId);
    }
    // A captive who is breaking gives up more than the next rung (owner 15:43).
    if mode == RNIntelMode.Question() && fearChance >= 0 && RNFearRules.Band(fearChance) == 2 {
      this.GiveExtra(npc, told, gang, rank, who);
    }
    if mode == RNIntelMode.JackIn() {
      if burned {
        // No doubt about this one: V was plugged into them when they died.
        // Not a sure kill any more (owner 16:10): V made the choice, and they may live, adapted to how they were down
        // and to the burnout.
        let prev = core.HitCause(npc.GetEntityID());
        this.NoteBurn(npc.GetEntityID(), prev > 0 ? prev : RNCause.Blunt());
        core.NoteHitByV(npc.GetEntityID(), RNCause.Burnout(), false);
        let player = GetPlayer(game);
        // The quickhack's own effect (Brain Melt, shown as Synapse Burnout in the game): the head burns and they drop
        // with the game's burnout death animation (owner 16:08). Stronger the higher they stand. If it somehow
        // hasn't finished them a few seconds on, they die anyway.
        let effect = rank >= 4 ? t"BaseStatusEffect.BrainMeltLevel4" : (rank >= 2 ? t"BaseStatusEffect.BrainMeltLevel3" : t"BaseStatusEffect.BrainMeltLevel2");
        let applied = StatusEffectHelper.ApplyStatusEffect(npc, effect, player.GetEntityID());
        RNLog("jack-in burnout: effect " + (applied ? "applied" : "refused"));
        let finish = new RNBurnoutFinish();
        finish.npc = npc;
        GameInstance.GetDelaySystem(game).DelayCallback(finish, applied ? 4.0 : 0.2, false);
        RNNotifyUrgent(game, who + "'s synapses burned out.");
      }
    }
    if !burned {
      this.RefreshLoot(npc);
    }
    return 0.0;
  }

  // The game only pushes a body's loot choices when its interaction layer switches on, so once the hold is over (they
  // talked or refused) the layer is switched off and on again and the prompt comes back at once.
  private func RefreshLoot(npc: ref<ScriptedPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let off = new InteractionSetEnableEvent();
    off.enable = false;
    off.layer = n"Loot";
    npc.QueueEvent(off);
    let cb = new RNLootRefresh();
    cb.npc = npc;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(cb, 0.4, false);
  }

  // What a broken captive hands over besides a lead: their eddies, the place the faction keeps its cash, or how many
  // guards sit with the lead they named (the camp really has that many).
  private func GiveExtra(npc: ref<ScriptedPuppet>, lead: ref<NemesisRecord>, gang: CName, rank: Int32, who: String) -> Void {
    let game = npc.GetGame();
    let player = GetPlayer(game);
    let what = RNFearRules.Extra(RandRange(0, 100));
    if what == 2 && !IsDefined(lead) {
      what = 0;
    }
    if what == 0 {
      let n = RNFearRules.EddiesGiven(rank, RandRange(0, 100));
      GameInstance.GetTransactionSystem(game).GiveMoney(player, n, n"money");
      RNNotifyUrgent(game, who + " gives up their eddies: " + ToString(n) + ".");
    } else if what == 1 {
      let n = RNFearRules.StashGiven(rank, RandRange(0, 100));
      GameInstance.GetTransactionSystem(game).GiveMoney(player, n, n"money");
      RNNotifyUrgent(game, who + " tells V where the " + RNRules.FactionName(gang) + " keep their cash in " + RNStreetSystem.DistrictName(RNStreetSystem.Get(game).CurrentDistrict()) + ". V takes " + ToString(n) + " eddies from it.");
    } else {
      let guards = RNRules.BackupCount(lead.rank);
      RNNotifyUrgent(game, who + (guards == 0 ? " says " + lead.Nick() + " holes up with nobody but themselves." : " says " + lead.Nick() + " holes up with " + ToString(guards) + " guards."));
    }
    RNLog("fear extra " + ToString(what) + " from " + who);
  }

  // The next rung up, as a lead: the message and the feed entry.
  private func TellLead(npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>, gang: CName, rank: Int32, who: String, whoId: Int32) -> ref<NemesisRecord> {
    let game = npc.GetGame();
    let core = RealNRAGESystem.Get(game);
    let street = RNStreetSystem.Get(game);
    // Only the next rung up, and only once the faction's heat has reached the questioned one's own colour (owner,
    // 13:59): a green questioned before green heat has nothing on anyone above them. No shortcut up the ladder.
    let heat = street.FactionStage(gang);
    if !RNStreetRules.MayRevealAbove(rank, heat) {
      RNLog("interrogation: " + who + " (rank " + ToString(rank) + ") can't reveal above them at heat stage " + ToString(heat));
      core.AddEvent(RNEventKind.NoTalk(), gang, n"", 0, whoId, Max(rank, 1) + 1, 2);
      RNNotifyUrgent(game, who + " talks, but has nothing on anyone above them.");
      return null;
    }
    // Once the gang's heat is gold (stage 5), a blue or purple may name the head himself (owner 2026-12-08, the boss
    // lead): a roll of RNBossHuntRules.LeadPercent. A blue who doesn't falls back to the next rung up as usual.
    let lead: ref<NemesisRecord>;
    let goldRoll = -1;
    if RNBossHuntRules.GoldLead(Max(rank, 1), heat) {
      let head = this.HeadOf(core, gang);
      if IsDefined(head) && !head.exposed {
        goldRoll = RandRange(0, 100);
        let need = RNBossHuntRules.LeadPercent(rank);
        RNLog("interrogation: boss lead roll " + ToString(goldRoll) + " < " + ToString(need) + "? (" + who + ", rank " + ToString(rank) + ", gold heat)");
        if goldRoll < need {
          lead = head;
        } else if rank >= 4 {
          RNLog("interrogation: " + who + " would not give up the head");
          core.AddEvent(RNEventKind.NoTalk(), gang, n"", 0, whoId, head.rank, 3);
          RNNotifyUrgent(game, who + " won't give up the " + RNRules.Title(gang, head.rank) + ". Not this time.");
          return null;
        }
      }
    }
    // A plain ganger knows rank 2, a rank-4 lieutenant knows the head, and below gold heat very rarely tells.
    if !IsDefined(lead) {
      lead = this.LeadAbove(core, gang, rank, IsDefined(rec) ? rec.id : 0);
    }
    if !IsDefined(lead) {
      core.AddEvent(RNEventKind.NoTalk(), gang, n"", 0, whoId, Max(rank, 1) + 1, 2);
      RNNotifyUrgent(game, who + " talks, but you already know everyone they know.");
      return null;
    }
    if RNRules.IsBossRank(lead.rank) && goldRoll < 0 && RandRange(0, 100) >= RNStreetRules.HeadRevealPercent() {
      RNLog("interrogation: " + who + " would not give up the head");
      core.AddEvent(RNEventKind.NoTalk(), gang, n"", 0, whoId, lead.rank, 3);
      RNNotifyUrgent(game, who + " won't give up the " + RNRules.Title(gang, lead.rank) + ". Not yet.");
      return null;
    }
    lead.exposed = true;
    RNSignature.LearnFromLead(lead);
    if !TDBID.IsValid(lead.district) {
      lead.district = street.CurrentDistrict();
    }
    // Never the spot V is standing on (play test 14:38): one of their known hideouts away from V, or a place a few
    // hundred metres off.
    this.HideoutNear(core, lead, npc.GetWorldPosition());
    core.AddEvent(RNEventKind.Interrogated(), gang, n"", lead.id, whoId, lead.rank);
    let where = this.HideoutText(lead);
    RNNotifyUrgent(game, who + " talks: " + RNRules.Title(gang, lead.rank) + " " + lead.Name() + RNRules.FactionOf(gang)
      + (NotEquals(where, "") ? " holes up at " + where : "") + ". Track them from CONTACTS.");
    return lead;
  }

  // The next rung up and only that (owner, 22:40): a living member of the gang one rank above (a plain ganger
  // counts as rank 1) whom V doesn't know about yet.
  private func LeadAbove(core: ref<RealNRAGESystem>, gang: CName, rank: Int32, notId: Int32) -> ref<NemesisRecord> {
    let r = Max(rank, 1) + 1;
    if r > RNRules.MaxRank() {
      return null;
    }
    let pool: array<ref<NemesisRecord>>;
    for m in core.Records() {
      if m.ServesIn(gang) && m.rank == r && !m.exposed && m.id != notId {
        ArrayPush(pool, m);
      }
    }
    if ArraySize(pool) == 0 {
      return null;
    }
    return pool[RandRange(0, ArraySize(pool))];
  }

  // An informant's lead: someone V doesn't know about at ranks 2..4 (never the head), lowest rank first.
  // Capped one rank above the faction's heat colour (RNStreetRules.LeadRankCap), like questioning.
  public func InformantLead(core: ref<RealNRAGESystem>, gang: CName) -> ref<NemesisRecord> {
    let cap = RNStreetRules.LeadRankCap(RNStreetSystem.Get(this.GetGameInstance()).FactionStage(gang));
    let r = 2;
    while r < RNRules.MaxRank() && r <= cap {
      let lead = this.LeadAbove(core, gang, r - 1, 0);
      if IsDefined(lead) {
        return lead;
      }
      r += 1;
    }
    return null;
  }

  // A beaten nemesis V leaves alive for a while has been spared.
  private func WatchForMercy(npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>) -> Void {
    let check = new NemesisMercyCheck();
    check.director = this;
    check.recId = rec.id;
    check.scars = rec.scars;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(check, RNStreetRules.SpareSeconds(), false);
  }

  public func ConfirmMercy(recId: Int32, scars: Int32) -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = core.FindRecord(recId);
    // Dead, or "killed" and cheated death since (scars went up): not mercy.
    if !IsDefined(rec) || !rec.alive || rec.crew || rec.scars != scars {
      return;
    }
    let street = RNStreetSystem.Get(this.GetGameInstance());
    rec.spared += 1;
    rec.hate = Max(0, rec.hate + RNStreetRules.HateFromSparing());
    rec.fear = RNRules.Clamp(rec.fear + RNStreetRules.FearFromSparing(), 0, 100);
    street.Shift(rec.gang, 0, RNStreetRules.RespectForSparing());
    let p = RNStreetRules.JoinPercent(rec.rank, rec.hate, rec.fear, rec.spared);
    let roll = RandRange(0, 100);
    RNLog("spared: " + rec.Describe() + ", join roll " + ToString(roll) + " < " + ToString(p) + "?");
    if roll < p && this.CrewSize(core) < RNStreetRules.MaxCrew() {
      this.JoinCrew(core, rec);
    }
  }

  public func CrewSize(core: ref<RealNRAGESystem>) -> Int32 {
    let n = 0;
    for r in core.Records() {
      if r.alive && r.crew {
        n += 1;
      }
    }
    return n;
  }

  // He leaves his faction for V. His seat opens and the ladder fills it.
  public func JoinCrew(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>) -> Void {
    // Heads never join V (owner, 22:40).
    if RNRules.IsBossRank(rec.rank) || rec.crew {
      return;
    }
    let oldGang = rec.gang;
    let oldRank = rec.rank;
    rec.formerGang = oldGang;
    rec.ClearNameCache();
    rec.gang = RNRules.CrewGang();
    rec.crew = true;
    rec.hate = 0;
    rec.exposed = false;
    rec.tracked = false;
    rec.state = RNState.Waiting();
    rec.fate = RNFate.JoinedV();
    core.AddEvent(RNEventKind.JoinedCrew(), oldGang, n"", rec.id, 0, oldRank);
    RNStreetSystem.Get(this.GetGameInstance()).Send(RNTextKind.Joined(), rec.id, 0, oldGang);
    RNLog("crew: " + rec.Describe() + " left the " + RNRules.FactionName(oldGang));
    this.FillSeat(core, oldGang, oldRank);
  }

  private func OnCrewDown(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>, killed: Bool) -> Void {
    if !killed {
      return;
    }
    rec.alive = false;
    rec.state = RNState.Dead();
    rec.fate = RNFate.KilledInFeud();
    core.UnlinkEntity(npc.GetEntityID());
    core.AddEvent(RNEventKind.CrewFought(), rec.formerGang, n"", rec.id, 0, rec.rank);
    RNStreetSystem.Get(npc.GetGame()).Send(RNTextKind.CrewLost(), rec.id, 0, rec.formerGang);
    RNLog("crew: " + rec.Name() + " died fighting for V");
  }

  // Crew do not always come, and not at once (owner 10:10): 60% of hunts, a text in their gang's voice 4 s after the
  // hunter notice ("I'm on my way!"), and they arrive 10 s after that.
  private let m_crewCaller: Int32;

  private func CallCrew(core: ref<RealNRAGESystem>) -> Void {
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.alive && r.crew && !r.IsHostage() {
        ArrayPush(pool, r);
      }
    }
    if ArraySize(pool) == 0 && ArraySize(this.m_crewRecIds) == 0 {
      return;
    }
    if RandRange(0, 100) >= RNData.Int("Crew.ComePercent", 60) {
      RNLog("crew: not this time");
      return;
    }
    this.m_crewCaller = ArraySize(pool) > 0 ? pool[RandRange(0, ArraySize(pool))].id : 0;
    let call = new RNCrewCall();
    call.director = this;
    call.stage = 0;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(call, 4.0, false);
  }

  public func CrewCallStep(stage: Int32) -> Void {
    let game = this.GetGameInstance();
    let core = RealNRAGESystem.Get(game);
    let player = GetPlayer(game);
    if !IsDefined(player) || this.m_huntRecId == 0 || RNInMenu(game) {
      return;
    }
    if stage == 0 {
      let caller = core.FindRecord(this.m_crewCaller);
      if IsDefined(caller) && caller.alive {
        let text = new RNTalkText();
        let gang = caller.formerGang;
        RNNotifyUrgent(game, caller.Nick() + ":\n" + text.Pick(RNCrewVoice.For(gang)));
      }
      let call = new RNCrewCall();
      call.director = this;
      call.stage = 1;
      GameInstance.GetDelaySystem(game).DelayCallback(call, 10.0, false);
      return;
    }
    this.SpawnCrew(core, player);
  }

  // Crew who come to back V up when a hunter arrives, a few metres from V.
  private func SpawnCrew(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>) -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    // Crew still out from the last fight join this one instead of being spawned again.
    let out: array<Int32>;
    let k = ArraySize(this.m_crewRecIds) - 1;
    while k >= 0 {
      let e = this.m_crewEntIds[k];
      if des.IsSpawned(e) || des.IsSpawning(e) {
        ArrayPush(out, this.m_crewRecIds[k]);
        ArrayPush(this.m_huntIds, e);
        ArrayRemove(this.m_leftoverIds, e);
      } else {
        ArrayErase(this.m_crewRecIds, k);
        ArrayErase(this.m_crewEntIds, k);
      }
      k -= 1;
    }
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.alive && r.crew && !r.IsHostage() && !ArrayContains(out, r.id) {
        ArrayPush(pool, r);
      }
    }
    let n = Min(RNStreetRules.CrewPerHunt() - ArraySize(out), ArraySize(pool));
    if n <= 0 {
      if ArraySize(out) > 0 {
        this.ScheduleArmCrew();
      }
      return;
    }
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let i = 0;
    while i < n {
      let k = RandRange(0, ArraySize(pool));
      let rec = pool[k];
      ArrayErase(pool, k);
      let c = player.GetWorldPosition();
      c.X += RandRangeF(-5.0, 5.0);
      c.Y += RandRangeF(-5.0, 5.0);
      let found = nav.FindPointInSphereOnlyHumanNavmesh(c, 5.0, NavGenAgentSize.Human, false);
      if Equals(found.status, worldNavigationRequestStatus.OK) {
        let spec = new DynamicEntitySpec();
        spec.recordID = rec.recordID;
        if NotEquals(rec.appearance, n"") {
          spec.appearanceName = rec.appearance;
        }
        spec.position = found.point;
        spec.orientation = player.GetWorldOrientation();
        spec.persistState = false;
        spec.persistSpawn = false;
        spec.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Crew"];
        let id = des.CreateEntity(spec);
        ArrayPush(this.m_huntIds, id);
        ArrayPush(this.m_crewRecIds, rec.id);
        ArrayPush(this.m_crewEntIds, id);
        core.LinkEntity(id, rec.id);
        RNLog("crew: " + rec.Name() + " comes to back V up");
      }
      i += 1;
    }
    this.ScheduleArmCrew();
  }

  private func ScheduleArmCrew() -> Void {
    let arm = new NemesisArmCrew();
    arm.director = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(arm, 3.0, false);
  }

  // Crew and hunters see each other as enemies (once both have spawned).
  public func ArmCrew() -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    let crew: array<ref<ScriptedPuppet>>;
    let foes: array<ref<ScriptedPuppet>>;
    for id in this.m_huntIds {
      let p = des.GetEntity(id) as ScriptedPuppet;
      if IsDefined(p) {
        if des.IsTagged(id, n"RealNRAGE.Crew") {
          ArrayPush(crew, p);
        } else {
          ArrayPush(foes, p);
        }
      }
    }
    for c in crew {
      for f in foes {
        c.GetAttitudeAgent().SetAttitudeTowards(f.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
        f.GetAttitudeAgent().SetAttitudeTowards(c.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
        TargetTrackingExtension.InjectThreat(c, f);
        TargetTrackingExtension.InjectThreat(f, c);
      }
    }
    RNLog("crew: " + ToString(ArraySize(crew)) + " crew against " + ToString(ArraySize(foes)));
  }

  // Each world tick an informant may hand V a lead on a ranked member of the faction that hates V most.
  private func InformantTips(core: ref<RealNRAGESystem>) -> Void {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let now = core.Now();
    for p in street.Informants() {
      if now - p.lastTip >= 24.0 * RNRules.Hour() && RandRange(0, 100) < RNStreetRules.TipPercent() {
        let gang = this.AngriestFaction(core);
        let lead = this.InformantLead(core, gang);
        if IsDefined(lead) {
          p.lastTip = now;
          lead.exposed = true;
          RNSignature.LearnFromLead(lead);
          if !TDBID.IsValid(lead.district) {
            lead.district = p.district;
          }
          this.AssignHideout(core, lead, new Vector4(0.0, 0.0, 0.0, 1.0), false);
          core.AddEvent(RNEventKind.Tip(), gang, n"", lead.id, 0, lead.rank);
          street.Send(RNTextKind.Lead(), lead.id, p.id, gang);
        }
      }
    }
  }

  public func InformantWaitHours(p: ref<RNPerson>) -> Float {
    let left = 24.0 - (RealNRAGESystem.Get(this.GetGameInstance()).Now() - p.lastTip) / RNRules.Hour();
    return MaxF(0.0, left);
  }

  // V pays an informant for a lead (CONTACTS, after confirmation). Nothing is taken if they have nothing yet.
  public func BuyLead(personId: Int32) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let p = street.FindPerson(personId);
    if !IsDefined(p) || !p.informant {
      return false;
    }
    if this.InformantWaitHours(p) > 0.0 {
      RNNotify(this.GetGameInstance(), p.Name() + " has nothing new yet.");
      return false;
    }
    let gang = this.AngriestFaction(core);
    let lead = this.InformantLead(core, gang);
    if !IsDefined(lead) {
      RNNotify(this.GetGameInstance(), p.Name() + ": nothing on the " + RNRules.FactionName(gang) + " you don't already know.");
      return false;
    }
    if !this.Pay(RNStreetRules.InformantLeadCost()) {
      RNNotify(this.GetGameInstance(), "Not enough eddies: " + p.Name() + " wants " + ToString(RNStreetRules.InformantLeadCost()) + ".");
      return false;
    }
    p.lastTip = core.Now();
    lead.exposed = true;
    RNSignature.LearnFromLead(lead);
    if !TDBID.IsValid(lead.district) {
      lead.district = p.district;
    }
    this.AssignHideout(core, lead, new Vector4(0.0, 0.0, 0.0, 1.0), false);
    core.AddEvent(RNEventKind.Tip(), gang, n"", lead.id, 0, lead.rank);
    street.Send(RNTextKind.Lead(), lead.id, p.id, gang);
    RNLog("informant: bought a lead from " + p.Name() + ": " + lead.Describe());
    return true;
  }

  // The faction whose members hate V most in total (Tyger Claws if nobody does yet).
  public func AngriestFaction(core: ref<RealNRAGESystem>) -> CName {
    let best = n"TygerClaws";
    let bestHate = 0;
    for f in RNRules.NemesisFactions() {
      let h = this.FactionHate(core, f);
      if h > bestHate {
        best = f;
        bestHate = h;
      }
    }
    return best;
  }

  public func FactionHate(core: ref<RealNRAGESystem>, gang: CName) -> Int32 {
    let total = 0;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && Equals(r.gang, gang) {
        total += r.hate;
      }
    }
    return total;
  }

  // ---- diplomacy (from the CONTACTS screen) ----

  public func Pay(cost: Int32) -> Bool {
    let player = GetPlayer(this.GetGameInstance());
    let ts = GameInstance.GetTransactionSystem(this.GetGameInstance());
    if !IsDefined(player) || ts.GetItemQuantity(player, MarketSystem.Money()) < cost {
      return false;
    }
    return ts.RemoveItem(player, MarketSystem.Money(), cost);
  }

  // A sit-down through a fixer: tribute, plus more the hotter the faction is (Core/Heat.reds).
  public func TributeCost(gang: CName) -> Int32 {
    let heat = RNStreetSystem.Get(this.GetGameInstance()).Heat(gang);
    if RNLivingCity.Get(this.GetGameInstance()).FreeSitDown(gang) {
      return 0;
    }
    return RNStreetRules.TributeCost(this.FactionHate(RealNRAGESystem.Get(this.GetGameInstance()), gang)) + RNHeatRules.SitDownExtra(heat);
  }

  // V pays a faction off: a truce for a day, every grudge cools, and the faction respects V a little more.
  public func PayTribute(gang: CName) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let cost = this.TributeCost(gang);
    if cost > 0 && !this.Pay(cost) {
      RNNotify(this.GetGameInstance(), "Not enough eddies: the " + RNRules.FactionName(gang) + " want " + ToString(cost) + ".");
      return false;
    }
    if cost == 0 {
      RNLivingCity.Get(this.GetGameInstance()).UseFreeSitDown(gang);
      RNLog("diplomacy: free sit-down (a debtor's favour)");
    }
    let head: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && Equals(r.gang, gang) {
        r.hate = Max(0, r.hate - RNStreetRules.TributeCooling());
        if RNRules.IsBossRank(r.rank) {
          head = r;
        }
      }
    }
    street.SetTruce(gang, RNStreetRules.TruceHours());
    // The sit-down knocks the heat down a stage.
    let before = street.Heat(gang);
    street.CapHeat(gang, RNHeatRules.SitDownTarget(before));
    core.AddEvent(RNEventKind.SitDown(), gang, n"", 0, 0, RNStreetRules.Stage(street.Heat(gang)));
    let city = street.CityStanding(gang);
    city.respect = RNRules.Clamp(city.respect + RNStreetRules.RespectForTribute() * RealNRAGESystem.Get(this.GetGameInstance()).HeatMult(), -RNStreetRules.HeatMax(), RNStreetRules.HeatMax());
    for s in street.StandingsFor(gang) {
      s.respect = RNRules.Clamp(s.respect + RNStreetRules.RespectForTribute(), -100, 100);
    }
    if IsDefined(head) {
      core.AddEvent(RNEventKind.Truce(), gang, n"", head.id, 0, head.rank);
    }
    street.Send(RNTextKind.Truce(), IsDefined(head) ? head.id : 0, 0, gang);
    RNLog("diplomacy: paid " + ToString(cost) + " tribute to the " + RNRules.FactionName(gang));
    return true;
  }

  // Dev keys for the Living City: 0 headline now, 1 a private contract offer now, 2 NCPD raids the nearest raidable hideout.
  public func DevLivingCity(what: Int32) -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let lc = RNLivingCity.Get(this.GetGameInstance());
    if what == 0 {
      lc.DevHeadline(core);
    } else if what == 1 {
      lc.ContractTurn(core, true);
    } else if what == 2 {
      let list = lc.TipTargets();
      if ArraySize(list) > 0 {
        lc.DoRaid(core, list[0], false);
      } else {
        RNNotify(this.GetGameInstance(), "No raidable hideout (all paid for, in a safe district, or none known).");
      }
    } else if what == 3 {
      this.DevFixerJob(core);
    } else if what == 4 {
      lc.DevScene(core);
    } else if what == 5 {
      this.DevHostage(core);
    } else if what == 6 {
      this.DevSurrender();
    } else if what == 7 {
      RNStreetSystem.Get(this.GetGameInstance()).DevHeatText(this.AngriestFaction(core));
    }
  }

  // Data layer test keys (Phase 5). A fixer passes on a gang's bounty now (journal jobs: in the phone).
  private func DevFixerJob(core: ref<RealNRAGESystem>) -> Void {
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    for downed in RNRules.NemesisFactions() {
      let enemies = turf.Enemies(downed);
      let from = ArraySize(enemies) > 0 ? enemies[0] : (Equals(downed, n"TygerClaws") ? n"Valentinos" : n"TygerClaws");
      let lead = this.InformantLead(core, downed);
      if IsDefined(lead) && !lead.tracked {
        lead.exposed = true;
        RNSignature.LearnFromLead(lead);
        lead.sentBy = from;
        lead.bounty = 300 + 150 * lead.rank;
        this.AssignHideout(core, lead, new Vector4(0.0, 0.0, 0.0, 1.0), false);
        // The dev key ignores the offer caps, but says what they would have done.
        let block = this.FixerBlock(core);
        RNStreetSystem.Get(this.GetGameInstance()).SendFixerJob(lead.id, from);
        RNJobs.Get(this.GetGameInstance()).NoteOffer();
        this.NoteLeadSent(from, core.Now());
        RNLog("dev: fixer job on " + lead.Describe() + " for the " + RNRules.FactionName(from)
          + (block != 0 ? " (caps ignored: " + RNJobRules.BlockWhy(block) + ")" : ""));
        return;
      }
    }
    RNNotify(this.GetGameInstance(), "RealNRAGE (dev): nobody to put a bounty on.");
  }

  // One of V's crew is taken hostage by the faction that hates V most (needs a crew member: rn_dev_crew).
  private func DevHostage(core: ref<RealNRAGESystem>) -> Void {
    if !this.JumpCrew(core, this.AngriestFaction(core), true) {
      RNNotify(this.GetGameInstance(), "RealNRAGE (dev): no hostage taken (no crew, one already held, or no captor with a hideout).");
    }
  }

  // Everyone still standing in the street group gives up where they are (street life poses).
  private func DevSurrender() -> Void {
    let n = 0;
    for id in this.m_streetIds {
      let npc = GameInstance.FindEntityByID(this.GetGameInstance(), id) as ScriptedPuppet;
      if IsDefined(npc) && !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) && this.Life().Surrender(npc, true) {
        n += 1;
      }
    }
    RNNotify(this.GetGameInstance(), "RealNRAGE (dev): " + ToString(n) + " gave up" + (this.m_hasStreet ? "." : " (no street group: press rn_dev_street first)."));
  }

  // LC3c: the employer of an unseen contract kill moves up if a seat is free.
  public func ContractStepUp(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>) -> Void {
    this.ClimbIfSeat(core, rec);
  }

  public func PayOffCost(rec: ref<NemesisRecord>) -> Int32 {
    return RNStreetRules.PayOffCost(rec.rank, rec.hate);
  }

  // V buys off one nemesis's grudge. Not while he's out hunting V.
  public func PayOff(recId: Int32) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = core.FindRecord(recId);
    if !IsDefined(rec) || !rec.alive || rec.hate <= 0 || rec.state == RNState.Hunting() {
      return false;
    }
    let cost = this.PayOffCost(rec);
    if !this.Pay(cost) {
      RNNotify(this.GetGameInstance(), "Not enough eddies: " + rec.Nick() + " wants " + ToString(cost) + ".");
      return false;
    }
    rec.hate = 0;
    core.AddEvent(RNEventKind.PaidOff(), rec.gang, n"", rec.id, 0, rec.rank);
    RNStreetSystem.Get(this.GetGameInstance()).Send(RNTextKind.PaidOff(), rec.id, 0, rec.gang);
    RNLog("diplomacy: paid " + ToString(cost) + " to " + rec.Describe());
    return true;
  }

  // ---- Phase 2 dev keys ----

  // Every vendor V knows likes V enough to become an informant.
  public func DevInformants() -> Void {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let n = 0;
    for p in street.People() {
      p.like = Max(p.like, RNStreetRules.InformantLike() - RNStreetRules.LikePerVisit());
      p.lastVisit = 0.0;
      n += 1;
    }
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: " + ToString(n) + " vendors will become informants on your next visit.");
  }

  // The angriest waiting nemesis (below head) leaves his faction and joins V's crew.
  public func DevJoinCrew() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && !r.crew && r.hate > 0 && r.rank < 4 && r.state == RNState.Waiting()
        && (!IsDefined(best) || r.hate > best.hate) {
        best = r;
      }
    }
    if !IsDefined(best) {
      RNNotify(this.GetGameInstance(), "RealNRAGE dev: no waiting nemesis below rank 4.");
      return;
    }
    this.JoinCrew(core, best);
  }

  // The waiting nemesis whose time has come and who hates V most.
  // Nobody hunts V without a reason: V fought them, or they came by revenge, a bounty or a contract (owner, 05:01).
  public func HasReason(rec: ref<NemesisRecord>) -> Bool {
    return rec.HasHistory() || rec.origin != RNOrigin.None();
  }

  // True once the cooldown is over and the random moment inside the next window has come. The moment is rolled
  // when the cooldown ends: somewhere in the next WindowRealMinutes real minutes (scaled by the density setting).
  private func HuntWindowOpen(core: ref<RealNRAGESystem>) -> Bool {
    if core.Now() < this.m_huntCooldownUntil {
      return false;
    }
    if this.m_huntFireAt <= 0.0 {
      let window = Cast<Float>(core.HuntMinutes()) * 60.0;
      this.m_huntFireAt = this.RealNow() + RandRangeF(0.0, window);
      RNLog("hunt window: the next hunt may start in " + FloatToStringPrec(this.m_huntFireAt - this.RealNow(), 0) + " s");
    }
    return this.RealNow() >= this.m_huntFireAt;
  }

  // Game seconds before the same member may hunt again: RealNRAGE.Hunts.MemberGapGameMinutes (60) at normal, scaled
  // with the hunt frequency (half at frequent, double at infrequent).
  private func MemberGap(core: ref<RealNRAGESystem>) -> Float {
    return Cast<Float>(RNData.Int("Hunts.MemberGapGameMinutes", 60)) * RNRules.Hour() / 60.0 * Cast<Float>(core.HuntMinutes()) / 10.0;
  }

  // Waiting, with a reason, time up, and not already on the map (a street group member or an active hunter would be
  // duplicated or despawned and respawned: The owner 17:06).
  private func IsDue(rec: ref<NemesisRecord>, now: Float) -> Bool {
    // The same member does not hunt again until a while after their last hunt began (a multiple of the hunt timing).
    if rec.huntedAt > 0.0 && now - rec.huntedAt < this.MemberGap(RealNRAGESystem.Get(this.GetGameInstance())) {
      return false;
    }
    // A presumed-dead survivor is only ever due as a return hunt; the rest come back quietly (ResurfaceOffscreen).
    if rec.presumedDead && !this.ReturnHunts(rec) {
      return false;
    }
    return rec.alive && !rec.IsSpike() && rec.hate > 0 && rec.state == RNState.Waiting() && rec.returnAt <= now
      && !rec.Pending() && !RNStreetSystem.Get(this.GetGameInstance()).HuntsQuiet(rec.gang) && this.HasReason(rec) && this.MayHunt(rec) && !ArrayContains(this.m_streetRecIds, rec.id);
  }

  // Each gang lets two members hunt at a time; the rest queue, oldest first, and wait their turn (a member who has
  // hunted, however it ended, goes to the back). Hunters already out count against the two.
  private func InPool(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, now: Float) -> Bool {
    let slots = RNData.Int("Hunts.PoolPerGang", 2);
    let ahead = 0;
    // A head called out for a boss hunt skips the queue; hunters the gang already has out still use up its slots.
    let boss = RNRules.IsBossRank(rec.rank);
    for r in core.Records() {
      if Equals(r.gang, rec.gang) && r.id != rec.id && r.alive && !r.IsSpike() {
        if r.state == RNState.Hunting() && !ArrayContains(this.m_streetRecIds, r.id) {
          slots -= 1;
        } else if !boss && this.IsDue(r, now) && (r.queuedAt < rec.queuedAt || (r.queuedAt == rec.queuedAt && r.id < rec.id)) {
          ahead += 1;
        }
      }
    }
    return ahead < slots;
  }

  private func NextDue(core: ref<RealNRAGESystem>) -> ref<NemesisRecord> {
    let now = core.Now();
    let best: ref<NemesisRecord>;
    // The hunt-now key's own pick comes first while it waits, so its notice and the tick name the same hunter.
    if this.HuntNowPending() && this.m_huntNowRecId != 0 {
      let chosen = core.FindRecord(this.m_huntNowRecId);
      if IsDefined(chosen) && this.IsDue(chosen, now) {
        return chosen;
      }
    }
    // Join or leave the queue.
    for rec in core.Records() {
      if this.IsDue(rec, now) {
        if rec.queuedAt <= 0.0 {
          rec.queuedAt = now;
        }
      } else if rec.queuedAt > 0.0 {
        rec.queuedAt = 0.0;
      }
    }
    for rec in core.Records() {
      if this.IsDue(rec, now) && this.InPool(core, rec, now) {
        // Someone back from the dead comes first: that's the story.
        // A head called out for a boss hunt comes before anyone but the back-from-the-dead.
        let boss = RNRules.IsBossRank(rec.rank);
        let bestBoss = IsDefined(best) && RNRules.IsBossRank(best.rank);
        let better = !IsDefined(best) || (rec.presumedDead && !best.presumedDead)
          || (Equals(rec.presumedDead, best.presumedDead) && boss && !bestBoss)
          || (Equals(rec.presumedDead, best.presumedDead) && Equals(boss, bestBoss) && rec.hate > best.hate);
        if better {
          best = rec;
        }
      }
    }
    return best;
  }

  // Why nobody is due when the hunt window is open: hunts need a member with a reason to come (a grudge, revenge, a
  // bounty or a contract; README "nobody hunts V without a reason"), heat alone sends nobody.
  // One log line when a gang goes quiet (no new hunts) and when V's harm wakes it again.
  private func NoteQuietGangs() -> Void {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    for f in RNRules.NemesisFactions() {
      let quiet = street.HuntsQuiet(f);
      if quiet && !ArrayContains(this.m_quietGangs, f) {
        ArrayPush(this.m_quietGangs, f);
        // Only gangs with some heat are worth a line (at a load every untouched gang is quiet).
        if street.Heat(f) > 0 {
          RNLog("hunts: the " + RNRules.FactionName(f) + " have gone quiet (V left them alone 12 game hours): no new hunts until V hurts one of theirs");
        }
      } else if !quiet && ArrayContains(this.m_quietGangs, f) {
        ArrayRemove(this.m_quietGangs, f);
        RNLog("hunts: V hurt the " + RNRules.FactionName(f) + " again: their hunts can start again");
      }
    }
  }

  private func NobodyDueWhy(core: ref<RealNRAGESystem>) -> String {
    let now = core.Now();
    let grudge = 0;
    let resting = 0;
    let queued = 0;
    let quiet = 0;
    let street = RNStreetSystem.Get(this.GetGameInstance());
    for r in core.Records() {
      if r.alive && !r.IsSpike() && !r.crew && r.hate > 0 && r.state == RNState.Waiting() {
        grudge += 1;
        if street.HuntsQuiet(r.gang) {
          quiet += 1;
        } else if r.returnAt > now || (r.huntedAt > 0.0 && now - r.huntedAt < this.MemberGap(core)) {
          resting += 1;
        } else if this.IsDue(r, now) {
          queued += 1;
        }
      }
    }
    if grudge == 0 {
      return "nobody holds a grudge against V yet (beat a ganger and let them live, or leave one for dead)";
    }
    if queued > 0 {
      return ToString(queued) + " due but their gangs already have two out";
    }
    return ToString(grudge) + " hold a grudge, " + ToString(quiet) + " of them in gangs V has left alone 12 game hours, " + ToString(resting)
      + " still recovering or resting; the rest have no reason or no heat to come out";
  }

  // Dev key: bring the next nemesis now, whatever the clock says.
  public func HuntNow() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    let blocked: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 && rec.state == RNState.Waiting() && !rec.Pending() && this.MayHunt(rec) {
        if Equals(this.HuntNowBlock(core, rec), "") {
          if !IsDefined(best) || rec.hate > best.hate {
            best = rec;
          }
        } else if !IsDefined(blocked) || rec.hate > blocked.hate {
          blocked = rec;
        }
      }
    }
    if !IsDefined(best) {
      if IsDefined(blocked) {
        let why = this.HuntNowBlock(core, blocked);
        RNLog("hunt now: refused: " + blocked.Describe() + " can't hunt: " + why);
        RNNotify(this.GetGameInstance(), "RealNRAGE: " + blocked.Nick() + " can't hunt: " + why + ".");
        return;
      }
      RNLog("hunt now: no waiting nemesis");
      RNNotify(this.GetGameInstance(), "RealNRAGE: no nemesis is waiting");
      return;
    }
    best.returnAt = 0.0;
    this.m_huntNowAt = this.RealNow();
    this.m_huntNowRecId = best.id;
    this.m_huntNowSkip = "";
    this.m_huntWhy = "";
    this.m_huntCooldownUntil = 0.0;
    this.m_huntFireAt = 0.001;
    this.EnsureTicking();
    if this.m_huntRecId != 0 {
      RNNotify(this.GetGameInstance(), best.Nick() + " is next, once the current hunt is over.");
    } else if this.m_hasStreet {
      RNNotify(this.GetGameInstance(), best.Nick() + " comes once V is away from the " + RNRules.FactionName(this.m_streetFaction) + " street group.");
    }
    RNLog("hunt now: " + best.Describe() + " is due (hunts start out of combat and on foot)");
  }

  // Why the hunt-now key can't send this member even with the clock set aside: the parts of IsDue it does not
  // override. Empty when nothing blocks them.
  private func HuntNowBlock(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>) -> String {
    let now = core.Now();
    if RNStreetSystem.Get(this.GetGameInstance()).HuntsQuiet(rec.gang) {
      return "the " + RNRules.FactionName(rec.gang) + " have gone quiet (V left them alone 12 game hours; hurt one of theirs to wake them)";
    }
    if RNStreetSystem.Get(this.GetGameInstance()).HasTruce(rec.gang) {
      return "the " + RNRules.FactionName(rec.gang) + " have a truce with V";
    }
    if !this.HasReason(rec) {
      return "no reason to come (no history with V and no grudge origin)";
    }
    if ArrayContains(this.m_streetRecIds, rec.id) {
      return "already out in a street group";
    }
    if rec.huntedAt > 0.0 && now - rec.huntedAt < this.MemberGap(core) {
      return "hunted " + FloatToStringPrec((now - rec.huntedAt) / RNRules.Hour() * 60.0, 0) + " game minutes ago; the same member waits "
        + FloatToStringPrec(this.MemberGap(core) / RNRules.Hour() * 60.0, 0);
    }
    return "";
  }

  // While a hunt-now or a warned hunter is waiting for the tick, a hold the tick normally keeps quiet goes in the log
  // (once per reason).
  private func HeldForHuntNow(why: String) -> Void {
    if this.HuntNowPending() || this.m_fairRecId != 0 {
      this.HuntWhy(why);
    }
  }

  // The hunter whose fair warning is out and whose hunt has not started yet, or null. Called off quietly (log only, no
  // text) if they can no longer come, or if the hunt could not start for RealNRAGE.Hunts.FairWarningHoldMinutes real
  // minutes after the text (V went on a long quest or stayed somewhere safe): the vague "see you soon" then simply
  // never happened, and a later hunt may warn again. Until then the hunt comes as soon as every hold clears.
  private func FairPending(core: ref<RealNRAGESystem>) -> ref<NemesisRecord> {
    if this.m_fairRecId == 0 {
      return null;
    }
    let rec = core.FindRecord(this.m_fairRecId);
    if !IsDefined(rec) || !rec.alive || rec.state != RNState.Waiting() || rec.Pending() || ArrayContains(this.m_streetRecIds, rec.id) || !this.MayHunt(rec) {
      this.CancelFair("fair warning called off: " + (IsDefined(rec) ? rec.Name() : "the hunter") + " can no longer come");
      return null;
    }
    if RNStreetSystem.Get(this.GetGameInstance()).HuntsQuiet(rec.gang) {
      this.CancelFair(rec.Name() + "'s fair warning called off: the " + RNRules.FactionName(rec.gang) + " have gone quiet");
      return null;
    }
    let hold = RNData.Float("Hunts.FairWarningHoldMinutes", 10.0) * 60.0;
    if this.RealNow() - this.m_fairAt > hold {
      this.CancelFair(rec.Name() + "'s fair warning lapsed: the hunt could not start within " + FloatToStringPrec(hold / 60.0, 0) + " real minutes (last hold: "
        + (NotEquals(this.m_huntWhy, "") ? this.m_huntWhy : "none logged") + ")");
      return null;
    }
    return rec;
  }

  private func CancelFair(why: String) -> Void {
    this.m_fairRecId = 0;
    this.m_fairAt = 0.0;
    RNLog("hunt: " + why);
  }

  // A hunt-now key press waits for the tick for 2 real minutes at most, so a forgotten one never changes play.
  private func HuntNowPending() -> Bool {
    if this.m_huntNowAt > 0.0 && this.RealNow() - this.m_huntNowAt > 120.0 {
      this.m_huntNowAt = 0.0;
    }
    return this.m_huntNowAt > 0.0;
  }

  // The dev key forces a hunt past the pure timing holds (spacing between events, calm after a scene). True if the
  // hold is skipped; logged once per hold. Normal play never gets here with a hunt-now pending.
  private func HuntNowBypass(hold: String) -> Bool {
    if !this.HuntNowPending() {
      if this.m_fairRecId != 0 {
        this.HuntWhy(hold + " (a warned hunter waits)");
      }
      return false;
    }
    let why = "hunt now: skipping " + hold;
    if NotEquals(this.m_huntNowSkip, why) {
      this.m_huntNowSkip = why;
      RNLog(why);
    }
    return true;
  }

  // Dev key: the angriest waiting nemesis climbs one rank (with new chrome) if a seat above is empty.
  public func PromoteNext() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 && rec.state == RNState.Waiting() {
        if !IsDefined(best) || rec.hate > best.hate {
          best = rec;
        }
      }
    }
    if !IsDefined(best) {
      RNNotify(this.GetGameInstance(), "RealNRAGE: no nemesis is waiting");
      return;
    }
    if this.ClimbIfSeat(core, best) {
      RNLog("promote (dev): " + best.Describe());
      RNNotify(this.GetGameInstance(), best.Nick() + " is now " + RNRules.Title(best.gang, best.rank) + ".");
    } else {
      RNNotify(this.GetGameInstance(), best.Nick() + " stays " + RNRules.Title(best.gang, best.rank) + ": no empty seat above.");
    }
  }

  // True if the hunt started.
  private func StartHunt(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, rec: ref<NemesisRecord>) -> Bool {
    let spot: Vector4;
    if !this.FindSpot(player, spot) {
      this.HuntWhy("no spot on the navmesh behind V for " + rec.Name() + (this.m_fairRecId == rec.id ? " (warned already: no second text)" : ""));
      return false;
    }
    RNLog("hunt: V's area is " + RNSpawnSpot.Place(this.GetGameInstance()) + ", zone is " + ToString(RNSpawnSpot.Zone(this.GetGameInstance(), player)) + " (2 = safe)");
    this.m_huntCooldownUntil = core.Now() + Cast<Float>(core.HuntMinutes()) * RNRules.Hour() / 60.0;
    this.m_huntFireAt = -1.0;
    rec.queuedAt = 0.0;
    rec.huntedAt = core.Now();
    this.m_nextEventAt = this.RealNow() + 180.0 * core.GapFactor();
    // Back from the dead: the story comes out, and he takes his place in the hierarchy again (whoever has the least
    // quarrel with V at his rank moves down, see EnsureRoster).
    let back = rec.presumedDead;
    if back {
      rec.presumedDead = false;
      rec.seatHeldUntil = 0.0;
      rec.RevealStory();
      rec.AddStory(RNStoryKind.Returned(), rec.LastSurvivedCause(), RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict(), core.Now(), true, 0);
      if !this.ClimbIfSeat(core, rec) {
        this.TakeSeatBack(core, rec);
      }
      // "I'm back and I'm coming for you" (owner 2026-12-09): a survivor who comes for V at once sends this one
      // text instead of both the "I'm back" and the fair warning (which a return hunt never sends).
      RNStreetSystem.Get(this.GetGameInstance()).SendPersonal(RNTextKind.ImBackComing(), rec);
      rec.returnHunted = true;
    }
    this.m_huntIsTarget = false;
    this.m_huntVChose = false;
    // A boss hunt starts the gang's boss cooldown, 48 game hours by default (Core/BossHunt.reds). It stays
    // with the gang whatever happens to the head in the fight.
    let isBoss = RNRules.IsBossRank(rec.rank);
    let bossCar = true;
    if this.m_bossTest && !isBoss {
      // A dev-key boss test: the same arrival rule, without the gang's boss cooldown.
      let tbody: TweakDBID;
      let tfemale = this.m_bossTestSex > 0 ? this.m_bossTestSex == 2 : rec.female;
      bossCar = RNBosses.Pick(rec.gang, tfemale, tbody) && RNBosses.CanRide(tbody) && RNRules.BackupCount(rec.rank) > 0;
    }
    if isBoss {
      core.SetBossHuntAfter(rec.gang, core.Now() + RNBossHuntRules.CooldownHours() * RNRules.Hour());
      RNLog("boss hunt: " + rec.Name() + " sets out for the " + RNRules.FactionName(rec.gang) + "; their next boss hunt no sooner than "
        + FloatToStringPrec(RNBossHuntRules.CooldownHours(), 0) + " game hours from now (boss cooldown)");
      // By car only if the boss body can ride (big and exo bodies can't), and never as the driver: with nobody to
      // drive, the boss comes on foot.
      let body: TweakDBID;
      let bfemale = this.m_bossTestSex > 0 ? this.m_bossTestSex == 2 : rec.female;
      let ride = RNBosses.Pick(rec.gang, bfemale, body) && RNBosses.CanRide(body);
      bossCar = ride && RNRules.BackupCount(rec.rank) > 0;
      RNLog("boss hunt: " + rec.Name() + (bossCar ? " may come by car, as a passenger" : " comes on foot (" + (ride ? "nobody to drive" : "this body can't ride") + ")"));
    }
    // Sometimes they come by car or bike: from a road lane V cannot see, driven to V.
    let lane: Vector4;
    let byCar = bossCar && this.WantsVehicle(core, "Street.HuntCarPercent", 25) && this.RoadNear(player.GetWorldPosition(), 50.0, true, lane);
    if byCar {
      let toV = Vector4.Normalize(player.GetWorldPosition() - lane);
      spot = new Vector4(lane.X + toV.X * 5.0, lane.Y + toV.Y * 5.0, lane.Z + 0.3, 1.0);
    }
    this.SpawnHunt(core, player, rec, spot, true);
    // By car, riders beyond the seats come in a second car (BeginArrival splits them).
    this.SpawnEscort(core, player, rec, spot);
    this.LogHuntSpawn(rec);
    if byCar {
      let riders = this.m_huntIds;
      // The boss rides beside the driver: one of the escort takes the wheel (seat 0 is the driver's).
      if isBoss && ArraySize(riders) > 1 {
        let first = riders[0];
        riders[0] = riders[1];
        riders[1] = first;
      }
      if isBoss && ArraySize(riders) < 2 {
        RNLog("boss hunt: nobody spawned to drive, " + rec.Name() + " walks in from the road");
      } else {
        this.BeginArrival(riders, lane, player.GetWorldPosition(), rec.gang, n"RealNRAGE.Hunt", 0);
      }
    }
    this.CallCrew(core);
    if back {
      this.EnsureRoster(core);
    }
    core.AddEvent(RNEventKind.Hunting(), rec.gang, n"", rec.id, 0, rec.rank, back ? 1 : 0);
    let lcT = RNLivingCity.Get(this.GetGameInstance());
    if IsDefined(lcT) && lcT.On(RNLC.Adaptive()) && rec.adapted != 0 && NotEquals(RNTactics.Phrase(rec), "") && !back {
      RNNotifyGang(this.GetGameInstance(), rec.gang, rec.Known() + " is back, " + RNTactics.Phrase(rec) + ".");
    }
    // Back from the dead: their own "I'm back and I'm coming" text (sent above) is the only word V gets.
    if !back {
      RNNotify(this.GetGameInstance(), isBoss
        ? "The " + RNRules.FactionName(rec.gang) + " are down to the bone. " + RNRules.Title(rec.gang, rec.rank) + " " + rec.Known() + " is coming for you in person."
        : RNRules.Title(rec.gang, rec.rank) + " " + rec.Known() + " is hunting you.");
    }
    return true;
  }

  // Spawns him and his backup at spot. hunting: he comes for V; else he waits there as a tracked lead.
  private func SpawnHunt(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, rec: ref<NemesisRecord>, spot: Vector4, hunting: Bool) -> Void {
    // Nemeses promoted before chrome existed (or whose record vanished) catch up here.
    this.m_nextEventAt = this.RealNow() + 180.0 * core.GapFactor();
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(rec.recordID));
    let tier = RNChrome.ForRank(rec.gang, rec.rank, female);
    if rec.rank >= 2 && !ArrayContains(tier, rec.recordID) {
      this.Rechrome(rec);
    }
    let des = GameInstance.GetDynamicEntitySystem();
    let spec = new DynamicEntitySpec();
    spec.recordID = rec.recordID;
    if NotEquals(rec.appearance, n"") {
      // A look kept through a promotion is checked against the new template: missing, it is dropped and a new one is
      // kept from this spawn. Template not loaded yet: used as before (the game falls back to a default look if the
      // name is unknown), and checked next time.
      let has = IsDefined(this.m_looks) ? this.m_looks.Has(rec.recordID, rec.appearance) : -1;
      if has == 0 {
        RNLog("looks: " + NameToString(rec.appearance) + " is not in " + TDBID.ToStringDEBUG(rec.recordID) + "'s template, dropped");
        rec.appearance = n"";
      } else {
        spec.appearanceName = rec.appearance;
      }
    }
    spec.position = spot;
    spec.orientation = player.GetWorldOrientation();
    spec.persistState = false;
    spec.persistSpawn = false;
    spec.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Nemesis"];
    if !hunting {
      ArrayPush(spec.tags, n"RealNRAGE.Target");
    }
    // The head of a faction fights as a boss: boss rules and health bar always, and his gang's own boss record
    // (Core/Bosses.reds; Build 35: no recycled game bosses). The boss record is not saved; his own stays for
    // everything else. His own look is kept when the boss record's template has it.
    if RNRules.IsBossRank(rec.rank) || this.m_bossTest {
      ArrayPush(spec.tags, n"RealNRAGE.Boss");
      let boss: TweakDBID;
      let female = this.m_bossTestSex > 0 ? this.m_bossTestSex == 2 : rec.female;
      if RNBosses.Pick(rec.gang, female, boss) {
        spec.recordID = boss;
        let keep = NotEquals(spec.appearanceName, n"") && Equals(female, rec.female) && IsDefined(this.m_looks) && this.m_looks.Has(boss, spec.appearanceName) == 1;
        if !keep {
          spec.appearanceName = n"";
        }
        // The gang's boss outfit (tools/assets/bosslooks.py) wins over his own look, unless the template is known
        // to lack it (RealNRAGE.archive or ArchiveXL missing): then the record's own appearance rules, as before.
        let outfit = StringToName(RNBosses.LookName(rec.gang, female));
        if RNData.Int("Boss.OwnLooks", 1) == 1 && (!IsDefined(this.m_looks) || this.m_looks.Has(boss, outfit) != 0) {
          spec.appearanceName = outfit;
          keep = false;
        }
        ArrayPush(spec.tags, n"RealNRAGE.BossBody");
        RNLog("boss: " + rec.Name() + " fights as " + TDBID.ToStringDEBUG(boss) + " (" + RNBosses.Title(rec.gang, female) + (keep ? ", own look" : "") + ")");
      } else {
        RNLog("boss: no boss record for " + NameToString(rec.gang) + (female ? " (female)" : " (male)") + ", " + rec.Name() + " keeps his own record");
      }
    } else {
      // A survivor's tactics bring the weapon for them (Core/OwnRecords.reds): our copy of his record, same body and look.
      let lc = RNLivingCity.Get(this.GetGameInstance());
      if IsDefined(lc) && lc.On(RNLC.Adaptive()) {
        let armed = RNOwnRecords.ForTactics(rec);
        if armed != rec.recordID {
          spec.recordID = armed;
          RNLog("tactics: " + rec.Name() + " comes armed as " + TDBID.ToStringDEBUG(armed));
        }
      }
    }
    this.m_bossTest = false;
    this.m_bossTestSex = 0;
    this.m_huntNemesisId = des.CreateEntity(spec);
    ArrayClear(this.m_huntIds);
    ArrayClear(this.m_huntSpawnAt);
    this.NoteSpawn(this.m_huntNemesisId, spot);
    core.LinkEntity(this.m_huntNemesisId, rec.id);

    let backup = RNRules.BackupCount(rec.rank);
    let i = 0;
    // The owner 13:22: Thor came with two identical gangers. Backup records are picked without repeats where the gang has
    // enough, and each one gets a look no other member of the hunt has.
    let usedRecs: array<TweakDBID>;
    let usedLooks: array<CName>;
    let taken: array<Vector4>;
    ArrayPush(taken, spot);
    if !hunting {
      this.Life().Camp(this.m_huntNemesisId, spec.recordID, spot, spec.orientation);
    }
    ArrayPush(usedRecs, rec.recordID);
    ArrayPush(usedLooks, spec.appearanceName);
    while i < backup {
      let b = new DynamicEntitySpec();
      b.recordID = this.BackupRecord(rec, i, usedRecs);
      ArrayPush(usedRecs, b.recordID);
      let look = this.m_looks.Pick(b.recordID, usedLooks);
      if NotEquals(look, n"") {
        b.appearanceName = look;
        ArrayPush(usedLooks, look);
      }
      b.position = spot;
      // The owner 18:08: the nemesis and a ganger spawned on top of each other. Backup stands on a ring around the nemesis,
      // evenly spread (and clear of the squad member's spot at +4 m on the X axis), never at a random offset.
      let ang = 0.9 + (6.2831 - 1.8) * (Cast<Float>(i) + 0.5) / Cast<Float>(backup) + RandRangeF(-0.1, 0.1);
      let rad = 3.0 + RandRangeF(0.0, 1.0);
      // Play test 20:25: two spawned inside each other (the snap failed and fell back to the leader's spot).
      b.position = this.HiddenPlace(this.SpreadSpot(spot, ang, rad, taken), spot, taken);
      ArrayPush(taken, b.position);
      b.orientation = spec.orientation;
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = hunting ? [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup"] : [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup", n"RealNRAGE.Target"];
      let bid = this.NoteSpawn(des.CreateEntity(b), b.position);
      if !hunting {
        this.Life().Camp(bid, b.recordID, b.position, b.orientation);
      }
      i += 1;
    }

    this.m_huntRecId = rec.id;
    rec.state = RNState.Hunting();
    ArrayClear(this.m_squadRecIds);
    if hunting && RNStreetSystem.Get(this.GetGameInstance()).HasContract(rec.gang) {
      this.SpawnSquad(core, rec, spot, spec.orientation);
    }
    RNLog((hunting ? "hunt started: " : "tracked lead placed: ") + rec.Describe() + " with " + ToString(backup) + " backup");
  }

  // A contract hit squad (Core/Heat.reds): a second ranked member, and the faction's specialists (a netrunner hangs
  // back out of sight), or an extra elite member if it has none.
  private func SpawnSquad(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, spot: Vector4, facing: Quaternion) -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    let mate: ref<NemesisRecord>;
    for r in core.Records() {
      if r.ServesIn(rec.gang) && r.id != rec.id && r.rank >= 2 && r.rank <= 4
        && r.state != RNState.Hunting() && !r.IsHostage() && (!IsDefined(mate) || r.rank > mate.rank) {
        mate = r;
      }
    }
    if IsDefined(mate) {
      let m = new DynamicEntitySpec();
      m.recordID = mate.recordID;
      if NotEquals(mate.appearance, n"") {
        m.appearanceName = mate.appearance;
      }
      let both: array<Vector4>;
      ArrayPush(both, spot);
      m.position = this.HiddenPlace(this.SpreadSpot(spot, 0.0, 4.0, both), spot, both);
      m.orientation = facing;
      m.persistState = false;
      m.persistSpawn = false;
      m.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Nemesis"];
      let id = this.NoteSpawn(des.CreateEntity(m), m.position);
      core.LinkEntity(id, mate.id);
      mate.state = RNState.Hunting();
      mate.hate = Max(mate.hate, 10);
      if mate.origin == RNOrigin.None() {
        mate.origin = RNOrigin.Contract();
      }
      ArrayPush(this.m_squadRecIds, mate.id);
    }
    let specials: array<TweakDBID>;
    for s in RNHeatRules.Specials(rec.gang) {
      if IsDefined(TweakDBInterface.GetCharacterRecord(s)) {
        ArrayPush(specials, s);
      }
    }
    if ArraySize(specials) == 0 {
      let elite = RNChrome.ForRank(rec.gang, 3, RandRange(0, 2) == 0);
      for e in elite {
        if ArraySize(specials) == 0 && IsDefined(TweakDBInterface.GetCharacterRecord(e)) {
          ArrayPush(specials, e);
        }
      }
    }
    let i = 0;
    for s in specials {
      let b = new DynamicEntitySpec();
      b.recordID = s;
      // Netrunners and snipers hang back: further from V than the spot, a little to the side.
      b.position = this.BackPlace(spot, 10.0 + 4.0 * Cast<Float>(i), 6.0);
      b.orientation = facing;
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup"];
      this.NoteSpawn(des.CreateEntity(b), b.position);
      i += 1;
    }
    RNLog("contract: hit squad for " + rec.Name() + ": " + (IsDefined(mate) ? mate.Name() + " and " : "") + ToString(ArraySize(specials)) + " specialists");
  }

  // Plain gangers of his own gang for backup, either body; his own record if the gang has none listed.
  private func BackupRecord(rec: ref<NemesisRecord>, i: Int32, used: array<TweakDBID>) -> TweakDBID {
    let list = RNChrome.Backup(rec.gang, i % 2 == 1);
    let valid: array<TweakDBID>;
    let fresh: array<TweakDBID>;
    for id in list {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(valid, id);
        if !ArrayContains(used, id) {
          ArrayPush(fresh, id);
        }
      }
    }
    if ArraySize(fresh) > 0 {
      return fresh[RandRange(0, ArraySize(fresh))];
    }
    if ArraySize(valid) == 0 {
      return rec.recordID;
    }
    return valid[RandRange(0, ArraySize(valid))];
  }

  // ---- Street groups (owner, 13:59) ----

  // A few of a local faction's ordinary gangers hanging out, with one or two named members no higher than the
  // faction's heat colour. They are the game's own street gangers: they only fight if V starts it, and they go when
  // V moves away. No head is ever among them.
  // Factions here that are at war with someone (owner 13:58: a district at war should show more of it).
  private func WarFactionsHere() -> array<CName> {
    let out: array<CName>;
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    if !IsDefined(turf) {
      return out;
    }
    for f in RNStreetSystem.Get(this.GetGameInstance()).FactionsHere() {
      let enemies = turf.Enemies(f);
      if ArraySize(enemies) > 0 {
        ArrayPush(out, f);
      }
    }
    return out;
  }

  // Street group chance per tick: raised where a gang at war has a presence (data: Street.WarBoostPercent, 160 = +60%).
  private func StreetChanceHere() -> Int32 {
    let base = RNStreetRules.StreetGroupChance();
    let night = RNLivingCity.Get(this.GetGameInstance()).NightPercent();
    let war = this.WarFactionsHere();
    if ArraySize(war) > 0 {
      return base * RNData.Int("Street.WarBoostPercent", 160) / 100 * night / 100;
    }
    return base * night / 100;
  }

  private func SpawnStreetGroup(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>) -> Void {
    this.m_nextEventAt = this.RealNow() + 180.0 * core.GapFactor();
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let here = street.FactionsHere();
    if ArraySize(here) == 0 {
      return;
    }
    // Living City (LC2a): the faction that holds the district is the one V mostly meets.
    let lcTurf = RNLivingCity.Get(this.GetGameInstance());
    let gang = lcTurf.PickGang(here, core.Now());
    // Gangs at war turn up more often than the rest here.
    let warHere = this.WarFactionsHere();
    if ArraySize(warHere) > 0 && RandRange(0, 100) < RNData.Int("Street.WarPickPercent", 65) {
      gang = warHere[RandRange(0, ArraySize(warHere))];
    }
    let stage = street.FactionStage(gang);
    let named: array<ref<NemesisRecord>>;
    let want = RNStreetRules.StreetGroupNamed(RandRange(0, 100));
    let i = 0;
    while i < want {
      let m = this.StreetMember(core, gang, RNStreetRules.StreetRank(stage, RandRange(0, 100)), named);
      if IsDefined(m) {
        ArrayPush(named, m);
      }
      i += 1;
    }
    if ArraySize(named) == 0 {
      return;
    }
    let spot: Vector4;
    if !lcTurf.GuardSpot(gang, player, spot) && !this.FindStreetSpot(player, spot) {
      return;
    }
    // Not the same corner as a group a short while ago.
    if !lcTurf.SpotFree(spot, core.Now()) {
      RNLog("street group: that corner was used lately, trying again later");
      return;
    }
    lcTurf.NoteSpot(spot, core.Now());
    let des = GameInstance.GetDynamicEntitySystem();
    if !IsDefined(this.m_looks) {
      this.m_looks = new RNLooks();
    }
    let gangers = RNStreetRules.StreetGroupGangers(RandRange(0, 100));
    // Stood around talking (owner 15:17): a loose circle, or two small knots, each facing the others, in a random
    // order so the named member isn't always in the same place.
    let total = ArraySize(named) + gangers;
    let spots: array<Vector4>;
    let looks: array<Vector4>;
    this.StreetLayout(spot, total, spots, looks);
    let order: array<Int32>;
    let n = 0;
    while n < total {
      ArrayInsert(order, RandRange(0, n + 1), n);
      n += 1;
    }
    ArrayClear(this.m_streetIds);
    ArrayClear(this.m_streetRecIds);
    ArrayClear(this.m_streetSpots);
    let k = 0;
    for m in named {
      let facing = Quaternion.BuildFromDirectionVector(Vector4.Normalize(looks[order[k]] - spots[order[k]]), new Vector4(0.0, 0.0, 1.0, 0.0));
      let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(m.recordID));
      let tier = RNChrome.ForRank(m.gang, m.rank, female);
      if m.rank >= 2 && !ArrayContains(tier, m.recordID) {
        this.Rechrome(m);
      }
      let spec = new DynamicEntitySpec();
      spec.recordID = m.recordID;
      if NotEquals(m.appearance, n"") {
        spec.appearanceName = m.appearance;
      }
      spec.position = spots[order[k]];
      spec.orientation = facing;
      spec.persistState = false;
      spec.persistSpawn = false;
      spec.tags = [n"RealNRAGE", n"RealNRAGE.Street", n"RealNRAGE.Nemesis"];
      let id = des.CreateEntity(spec);
      core.LinkEntity(id, m.id);
      m.state = RNState.Hunting();
      this.Life().Street(id, spec.recordID, spec.position, spec.orientation);
      ArrayPush(this.m_streetIds, id);
      ArrayPush(this.m_streetRecIds, m.id);
      ArrayPush(this.m_streetSpots, looks[order[k]]);
      k += 1;
    }
    // No two alike (owner 15:18: three identical gangers): different records where the gang has enough, and a
    // different look from the record's own set of appearances.
    let records = this.StreetGangerRecords(gang, named, gangers);
    let usedLooks = lcTurf.RecentLooks(gang);
    for m in named {
      ArrayPush(usedLooks, m.appearance);
    }
    let j = 0;
    while j < gangers {
      let b = new DynamicEntitySpec();
      b.recordID = records[j];
      let look = this.m_looks.Pick(b.recordID, usedLooks);
      if NotEquals(look, n"") {
        b.appearanceName = look;
        ArrayPush(usedLooks, look);
        lcTurf.RememberLook(gang, look);
      }
      b.position = spots[order[k]];
      b.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(looks[order[k]] - spots[order[k]]), new Vector4(0.0, 0.0, 1.0, 0.0));
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = [n"RealNRAGE", n"RealNRAGE.Street", n"RealNRAGE.StreetGanger"];
      let bid = des.CreateEntity(b);
      this.Life().Street(bid, b.recordID, b.position, b.orientation);
      ArrayPush(this.m_streetIds, bid);
      ArrayPush(this.m_streetSpots, looks[order[k]]);
      k += 1;
      j += 1;
    }
    this.m_streetFaction = gang;
    this.m_clashWar = false;
    ArrayClear(this.m_warDone);
    this.SpawnClash(gang, spot, player);
    this.SpawnParkedCar(core, spot, player);
    this.m_hasStreet = true;
    this.m_streetSince = this.RealNow();
    this.m_streetAt = spot;
    this.m_streetNoticed = false;
    this.m_streetHostile = false;
    this.m_credDone = false;
    this.m_callDone = false;
    this.StartStreetWatch();
    let names = "";
    for m in named {
      names += m.Name() + " (rank " + ToString(m.rank) + ") ";
    }
    RNLog("street group: " + RNRules.FactionName(gang) + " at heat stage " + ToString(stage) + ", " + names + "with "
      + ToString(gangers) + " gangers, " + FloatToStringPrec(Vector4.Distance(player.GetWorldPosition(), spot), 0) + " m from V"
      + ", " + RNSpawnSpot.SightWord(this.GetGameInstance(), player, spot));
  }

  // A named member of gang at rank (or the nearest rank below it with someone free) who is about: alive, no grudge
  // (grudges hunt instead), not V's crew, not out already.
  private func StreetMember(core: ref<RealNRAGESystem>, gang: CName, rank: Int32, taken: array<ref<NemesisRecord>>) -> ref<NemesisRecord> {
    let r = rank;
    while r >= 1 {
      let pool: array<ref<NemesisRecord>>;
      for m in core.Records() {
        if m.Active() && !m.IsSpike() && !m.crew && !m.Pending() && Equals(m.gang, gang) && m.rank == r && m.hate == 0
          && m.state == RNState.Waiting() && !m.tracked && !ArrayContains(taken, m) && !RNRules.IsBossRank(m.rank) {
          ArrayPush(pool, m);
        }
      }
      if ArraySize(pool) > 0 {
        return pool[RandRange(0, ArraySize(pool))];
      }
      r -= 1;
    }
    return null;
  }

  // A spot 45-80 m from V on the human navmesh.
  // Now and then a rival faction (an enemy at war first, else a usual rival) has two gangers nearby: the game's own
  // gang hostility does the rest, so V comes across a fight without us scripting one.
  private func SpawnClash(gang: CName, spot: Vector4, player: ref<PlayerPuppet>) -> Void {
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let foes: array<CName>;
    if IsDefined(turf) {
      foes = turf.Enemies(gang);
    }
    // Phase 5: the war state we track is what the street shows: a faction at war runs into its enemy far more often.
    if RandRange(0, 100) >= (ArraySize(foes) > 0 ? RNStreetRules.WarClashPercent() : RNStreetRules.ClashPercent()) {
      return;
    }
    if ArraySize(foes) == 0 {
      foes = RNRules.Rivals(gang);
    }
    if ArraySize(foes) == 0 {
      return;
    }
    let foe = foes[RandRange(0, ArraySize(foes))];
    if !RNRules.IsNemesisFaction(foe) {
      return;
    }
    // At war (from the world sim) and both factions have war bands: the pair fights by the data's attitudes.
    this.m_clashFoe = foe;
    let warFoes: array<CName>;
    if IsDefined(turf) {
      warFoes = turf.Enemies(gang);
    }
    this.m_clashWar = ArraySize(warFoes) > 0 && NotEquals(RNData.WarBand(gang), n"") && NotEquals(RNData.WarBand(foe), n"")
      && RandRange(0, 100) < RNStreetRules.WarBandPercent();
    let none: array<ref<NemesisRecord>>;
    let records = this.StreetGangerRecords(foe, none, 2);
    // Sometimes the rivals arrive by vehicle instead (more often at war).
    let lane: Vector4;
    let atWar = ArraySize(warFoes) > 0;
    let carPct = atWar ? RNData.Int("Street.WarClashCarPercent", 50) : RNData.Int("Street.ClashCarPercent", 20);
    // The car drives to the road point nearest the group (never off the road), stops, and the riders walk the rest.
    let stop: Vector4;
    if RealNRAGESystem.Get(this.GetGameInstance()).VehiclesOn() && RandRange(0, 100) < carPct && this.RoadNear(spot, 40.0, true, lane)
        && this.RoadNear(spot, 0.0, false, stop) && Vector4.Distance(stop, lane) > 30.0 {
      let toGroup = Vector4.Normalize(stop - lane);
      let ids: array<EntityID>;
      let k = 0;
      while k < 2 {
        let m = new DynamicEntitySpec();
        m.recordID = records[k];
        m.position = new Vector4(lane.X + toGroup.X * (5.0 + Cast<Float>(k) * 1.5), lane.Y + toGroup.Y * (5.0 + Cast<Float>(k) * 1.5), lane.Z + 0.3, 1.0);
        m.orientation = Quaternion.BuildFromDirectionVector(toGroup, new Vector4(0.0, 0.0, 1.0, 0.0));
        m.persistState = false;
        m.persistSpawn = false;
        m.tags = [n"RealNRAGE", n"RealNRAGE.Clash"];
        let eid = GameInstance.GetDynamicEntitySystem().CreateEntity(m);
        ArrayPush(this.m_clashIds, eid);
        ArrayPush(ids, eid);
        k += 1;
      }
      let carA = this.BeginArrival(ids, lane, stop, foe, n"RealNRAGE.Clash", 1);
      if IsDefined(carA) {
        carA.hasWalk = true;
        carA.walkTo = spot;
      }
      RNLog("street clash: " + RNRules.FactionName(foe) + " gangers arrive by vehicle against the " + RNRules.FactionName(gang));
      return;
    }
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let angle = RandRangeF(0.0, 6.2831);
    let c = new Vector4(spot.X + CosF(angle) * RNStreetRules.ClashDistance(), spot.Y + SinF(angle) * RNStreetRules.ClashDistance(), spot.Z, 1.0);
    let r = nav.FindPointInSphereOnlyHumanNavmesh(c, 6.0, NavGenAgentSize.Human, false);
    if NotEquals(r.status, worldNavigationRequestStatus.OK) || !RNSpawnSpot.Ok(this.GetGameInstance(), player, r.point, false)
      || !RNSpawnSpot.Reachable(this.GetGameInstance(), player, r.point) {
      return;
    }
    let des = GameInstance.GetDynamicEntitySystem();
    let i = 0;
    while i < 2 {
      let b = new DynamicEntitySpec();
      b.recordID = records[i];
      b.position = this.Snap(new Vector4(r.point.X + Cast<Float>(i) * 1.2, r.point.Y, r.point.Z, 1.0), r.point);
      b.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(spot - r.point), new Vector4(0.0, 0.0, 1.0, 0.0));
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = [n"RealNRAGE", n"RealNRAGE.Clash"];
      ArrayPush(this.m_clashIds, des.CreateEntity(b));
      i += 1;
    }
    RNLog("street clash: " + RNRules.FactionName(foe) + " gangers turn up against the " + RNRules.FactionName(gang));
  }

  // Phase 5 (experimental, Settings > Gang vehicles, off by default): now and then the group has a car parked at the
  // kerb. The road comes from RoadNear (the game's traffic lanes); the car only goes where that road point
  // is within 35 m of the group, out of V's sight, and leaves with the group. Records checked to exist in 2.5's tweakdb.
  // Where a parked street car goes (owner 13:04, 2026-12-08: it sat across the lane, pointing at the group). From a lane
  // point: the lane's direction is the axis along which the road continues 7 m and 14 m both ways (lane probes, as
  // RNSpawnSpot.OnRoad); the kerb is where the road ends going sideways toward the group; the car goes just inside
  // it, along the lane. False (no car) when no clear axis (a junction) or no pavement within 12 m.
  private func KerbPose(lane: Vector4, toward: Vector4, out park: Vector4, out along: Vector4) -> Bool {
    let game = this.GetGameInstance();
    let k = 0;
    let found = false;
    let c = 1.0;
    let s = 0.0;
    while k < 12 && !found {
      let ang = Deg2Rad(Cast<Float>(k) * 15.0);
      c = CosF(ang);
      s = SinF(ang);
      let ok = true;
      let steps = [7.0, 14.0, -7.0, -14.0];
      for d in steps {
        if !RNSpawnSpot.OnRoad(game, new Vector4(lane.X + d * c, lane.Y + d * s, lane.Z, 1.0)) {
          ok = false;
        }
      }
      found = ok;
      k += 1;
    }
    if !found {
      return false;
    }
    let nx = -s;
    let ny = c;
    let side = 1.0;
    if (toward.X - lane.X) * nx + (toward.Y - lane.Y) * ny < 0.0 {
      side = -1.0;
    }
    let d = 1.5;
    while d <= 12.0 {
      let q = new Vector4(lane.X + side * nx * d, lane.Y + side * ny * d, lane.Z, 1.0);
      if !RNSpawnSpot.OnRoad(game, q) {
        // The probe is 3 m wide, so the pavement starts about 1.5 m before this step; the car's middle stays a car
        // half-width (1 m) and a margin inside that, so it is on the road's edge and never on the pavement
        // (owner 13:05: civilians' path was blocked by a car on the pavement).
        let off = d - 2.5;
        if off < 1.0 {
          off = 1.0;
        }
        park = new Vector4(lane.X + side * nx * off, lane.Y + side * ny * off, lane.Z, 1.0);
        along = new Vector4(c, s, 0.0, 0.0);
        if RandRange(0, 2) == 0 {
          along = new Vector4(-c, -s, 0.0, 0.0);
        }
        RNLog("street car: kerb " + FloatToStringPrec(off, 1) + " m from the lane, parked along it");
        return true;
      }
      d += 1.0;
    }
    return false;
  }

  private func SpawnParkedCar(core: ref<RealNRAGESystem>, spot: Vector4, player: ref<PlayerPuppet>) -> Void {
    if !core.VehiclesOn() || RandRange(0, 100) >= RNStreetRules.CarPercent() {
      return;
    }
    let road: NearestRoadFromPlayerInfo;
    let found: Vector4;
    if !this.RoadNear(spot, 0.0, false, found) {
      RNLog("street car: no road near the group");
      return;
    }
    road.point = found;
    road.pathLength = 0.0;
    if Vector4.Distance(road.point, spot) > 35.0 || Vector4.Distance(road.point, player.GetWorldPosition()) < 25.0
      || !RNSpawnSpot.Ok(this.GetGameInstance(), player, road.point, false) {
      RNLog("street car: no good kerb (road " + FloatToStringPrec(Vector4.Distance(road.point, spot), 0) + " m from the group)");
      return;
    }
    let cars = RNData.Cars(this.m_streetFaction);
    let b = new DynamicEntitySpec();
    b.recordID = cars[RandRange(0, ArraySize(cars))];
    let park: Vector4;
    let along: Vector4;
    if !this.KerbPose(road.point, spot, park, along) {
      RNLog("street car: no kerb to park at (lane direction or pavement not found), no car");
      return;
    }
    b.position = new Vector4(park.X, park.Y, park.Z + 0.15, 1.0);
    b.orientation = Quaternion.BuildFromDirectionVector(along, new Vector4(0.0, 0.0, 1.0, 0.0));
    b.persistState = false;
    b.persistSpawn = false;
    b.tags = [n"RealNRAGE", n"RealNRAGE.Car"];
    ArrayPush(this.m_clashIds, GameInstance.GetDynamicEntitySystem().CreateEntity(b));
    RNLog("street car: parked " + FloatToStringPrec(Vector4.Distance(road.point, spot), 0) + " m from the group");
  }

  // Phase 5: members of a group at war are moved into their faction's war band (an attitude group from the data layer,
  // relations.yaml), once, as soon as their entities exist. The rival pair is hostile in the data, so the game's own AI
  // starts the fight; V is simply nearby. Not for hunters or anyone with a grudge.
  private func TickWar() -> Void {
    if !this.m_clashWar || !this.m_hasStreet {
      return;
    }
    let band = RNData.WarBand(this.m_streetFaction);
    let foeBand = RNData.WarBand(this.m_clashFoe);
    for id in this.m_streetIds {
      this.JoinBand(id, band);
    }
    for id in this.m_clashIds {
      this.JoinBand(id, foeBand);
    }
  }

  private func JoinBand(id: EntityID, band: CName) -> Void {
    if ArrayContains(this.m_warDone, id) {
      return;
    }
    let npc = GameInstance.FindEntityByID(this.GetGameInstance(), id) as ScriptedPuppet;
    if !IsDefined(npc) || !IsDefined(npc.GetAttitudeAgent()) {
      return;
    }
    npc.GetAttitudeAgent().SetAttitudeGroup(band);
    ArrayPush(this.m_warDone, id);
    RNLog("war band: " + NameToString(npc.GetAttitudeAgent().GetAttitudeGroup()));
  }

  private func Life() -> ref<RNStreetLife> {
    if !IsDefined(this.m_life) {
      this.m_life = RNStreetLife.Make(this.GetGameInstance());
    }
    return this.m_life;
  }

  private func FindStreetSpot(player: ref<PlayerPuppet>, out spot: Vector4) -> Bool {
    return RNSpawnSpot.Find(this.GetGameInstance(), player, RNStreetRules.StreetGroupMinDistance(), RNStreetRules.StreetGroupMaxDistance(), spot);
  }

  // Where each of n people stands and the point they face. Four or more split into two knots about 5 m apart half
  // the time (two pairs chatting); otherwise one loose circle. Everyone faces the middle of their own knot, give or
  // take a little, and the whole thing is turned at random.
  private func StreetLayout(centre: Vector4, n: Int32, out spots: array<Vector4>, out looks: array<Vector4>) -> Void {
    let turn = RandRangeF(0.0, 6.2831);
    let knots: array<Vector4>;
    let sizes: array<Int32>;
    if n >= 4 && RandRange(0, 100) < 50 {
      let gap = RandRangeF(2.2, 3.0);
      ArrayPush(knots, new Vector4(centre.X + CosF(turn) * gap, centre.Y + SinF(turn) * gap, centre.Z, 1.0));
      ArrayPush(knots, new Vector4(centre.X - CosF(turn) * gap, centre.Y - SinF(turn) * gap, centre.Z, 1.0));
      ArrayPush(sizes, (n + 1) / 2);
      ArrayPush(sizes, n / 2);
    } else {
      ArrayPush(knots, centre);
      ArrayPush(sizes, n);
    }
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let i = 0;
    while i < ArraySize(knots) {
      let c = knots[i];
      let size = sizes[i];
      let radius = RNStreetRules.StreetKnotRadius(size);
      let start = RandRangeF(0.0, 6.2831);
      let k = 0;
      while k < size {
        let a = start + 6.2831 * Cast<Float>(k) / Cast<Float>(size) + RandRangeF(-0.25, 0.25);
        let r = radius + RandRangeF(-0.1, 0.15);
        let p = new Vector4(c.X + CosF(a) * r, c.Y + SinF(a) * r, c.Z, 1.0);
        let snap = nav.FindPointInSphereOnlyHumanNavmesh(p, 1.0, NavGenAgentSize.Human, false);
        if Equals(snap.status, worldNavigationRequestStatus.OK) && AbsF(snap.point.Z - centre.Z) < 3.0 {
          p = snap.point;
        } else {
          // Off the walkable mesh: stand on the group's own point rather than hang in the air (owner 20:57).
          p = this.Snap(p, centre);
        }
        // Look at the middle of the knot, a little to one side or the other.
        let side = RandRangeF(-0.35, 0.35);
        let look = new Vector4(c.X + CosF(a + 1.5708) * side, c.Y + SinF(a + 1.5708) * side, p.Z, 1.0);
        ArrayPush(spots, p);
        ArrayPush(looks, look);
        k += 1;
      }
      i += 1;
    }
  }

  // Plain gangers for a street group: different records where the gang has enough of both bodies, never the named
  // members' own record first.
  private func StreetGangerRecords(gang: CName, named: array<ref<NemesisRecord>>, count: Int32) -> array<TweakDBID> {
    let pool: array<TweakDBID>;
    for id in RNChrome.Backup(gang, false) {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) && !ArrayContains(pool, id) {
        ArrayInsert(pool, RandRange(0, ArraySize(pool) + 1), id);
      }
    }
    for id in RNChrome.Backup(gang, true) {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) && !ArrayContains(pool, id) {
        ArrayInsert(pool, RandRange(0, ArraySize(pool) + 1), id);
      }
    }
    // Named members' records go to the back of the queue.
    for m in named {
      if ArrayContains(pool, m.recordID) {
        ArrayRemove(pool, m.recordID);
        ArrayPush(pool, m.recordID);
      }
    }
    if ArraySize(pool) == 0 {
      ArrayPush(pool, named[0].recordID);
    }
    let out: array<TweakDBID>;
    let i = 0;
    while i < count {
      ArrayPush(out, pool[i % ArraySize(pool)]);
      i += 1;
    }
    return out;
  }

  // ---- the street group notices V (owner 15:14) ----

  private func StartStreetWatch() -> Void {
    if this.m_streetWatching {
      return;
    }
    this.m_streetWatching = true;
    let cb = new RNStreetWatch();
    cb.director = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, RNStreetRules.StreetWatchSeconds(), false);
  }

  // Twice a second while a group is out: they turn to watch V when V comes close, and turn on V if V crowds them or
  // comes up with a weapon out. If V walks off first they go back to their talk.
  public func WatchStreet() -> Void {
    this.m_streetWatching = false;
    let player = GetPlayer(this.GetGameInstance());
    if !this.m_hasStreet || this.m_streetHostile || !IsDefined(player) {
      return;
    }
    if !RNInMenu(this.GetGameInstance()) {
      let d = Vector4.Distance2D(player.GetWorldPosition(), this.m_streetAt);
      let now = EngineTime.ToFloat(GameInstance.GetEngineTime(this.GetGameInstance()));
      if d <= RNStreetRules.StreetNoticeDistance() {
        if !this.m_streetNoticed || now >= this.m_streetTurnAt {
          this.Life().Noticed(true);
          this.TurnStreet(true, player);
          this.m_streetTurnAt = now + 4.0;
        }
        this.m_streetNoticed = true;
      } else if this.m_streetNoticed && d > RNStreetRules.StreetForgetDistance() {
        this.m_streetNoticed = false;
        this.TurnStreet(false, player);
        this.Life().Noticed(false);
      }
    }
    this.StartStreetWatch();
  }

  // Everyone still standing turns toward V (watch) or back to their own knot.
  private func TurnStreet(toV: Bool, player: ref<PlayerPuppet>) -> Void {
    let i = 0;
    while i < ArraySize(this.m_streetIds) {
      let npc = GameInstance.FindEntityByID(this.GetGameInstance(), this.m_streetIds[i]) as ScriptedPuppet;
      if IsDefined(npc) && !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
        let cmd = new AIRotateToCommand();
        if toV {
          AIPositionSpec.SetEntity(cmd.target, player);
        } else {
          let wp: WorldPosition;
          WorldPosition.SetVector4(wp, this.m_streetSpots[i]);
          AIPositionSpec.SetWorldPosition(cmd.target, wp);
        }
        cmd.angleTolerance = 10.0;
        cmd.speed = 1.0;
        npc.GetAIControllerComponent().SendCommand(cmd);
      }
      i += 1;
    }
  }

  // Every tick: the group goes once V is well away (bodies too). Named members still alive go back to waiting.
  private func TickStreet(core: ref<RealNRAGESystem>, vPos: Vector4) -> Void {
    this.TickCalls(vPos);
    this.TickCops();
    this.TickWar();
    this.TickDrive();
    this.TickTraffic(core, vPos);
    this.TickCivBikes(core, vPos);
    // Log 20:45: a group that stayed 17 minutes held every hunt back. After 8 minutes a calm group (nobody turned on V) leaves too.
    let stale = this.m_hasStreet && !this.m_streetHostile && this.RealNow() - this.m_streetSince > 480.0;
    if !this.m_hasStreet || (Vector4.Distance(vPos, this.m_streetAt) < RNStreetRules.StreetGroupLeaveDistance() && !stale) {
      return;
    }
    let des = GameInstance.GetDynamicEntitySystem();
    this.Life().End(0);
    this.Life().End(2);
    for id in this.m_streetIds {
      core.UnlinkEntity(id);
      des.DeleteEntity(id);
    }
    for id in this.m_clashIds {
      des.DeleteEntity(id);
    }
    ArrayClear(this.m_clashIds);
    for rid in this.m_streetRecIds {
      let r = core.FindRecord(rid);
      if IsDefined(r) && r.alive && r.state == RNState.Hunting() {
        r.state = RNState.Waiting();
      }
    }
    ArrayClear(this.m_streetIds);
    ArrayClear(this.m_streetRecIds);
    ArrayClear(this.m_streetSpots);
    this.m_streetHostile = false;
    this.m_streetNoticed = false;
    this.m_hasStreet = false;
    let warNow = this.WarFactionsHere();
    let coolK = ArraySize(warNow) > 0 ? Cast<Float>(RNData.Int("Street.WarCooldownPercent", 60)) / 100.0 : 1.0;
    this.m_nextStreetAt = core.Now() + RNStreetRules.StreetGroupCooldownHours() * RNRules.Hour() * core.GapFactor() * coolK;
    RNLog(stale ? "street group gone: it had been there a while" : "street group gone: V moved away");
  }

  // A named member of the street group went down: they are no longer "out" with it.
  private func ForgetStreetMember(recId: Int32) -> Void {
    ArrayRemove(this.m_streetRecIds, recId);
  }

  // About 30 m behind V, on the human navmesh, so nobody spawns inside a wall.
  // Out of sight, on V's level (Core/SpawnSpot.reds), 22-45 m away.
  private func FindSpot(player: ref<PlayerPuppet>, out spot: Vector4) -> Bool {
    // The spot is kept a few metres past the minimum, so backup on the ring round it is past it too.
    return RNSpawnSpot.Find(this.GetGameInstance(), player, RNSpawnSpot.HuntMinDistance() + 6.0, RNSpawnSpot.HuntMaxDistance(), spot);
  }

  private func EndHunt(despawnNow: Bool) -> Void {
    this.EndBossFight("hunt ended");
    this.Life().End(1);
    this.Life().End(3);
    if this.m_pin.value != 0ul {
      GameInstance.GetMappinSystem(this.GetGameInstance()).UnregisterMappin(this.m_pin);
      this.m_pin.value = 0ul;
    }
    this.m_huntIsTarget = false;
    this.m_campHideout = 0;
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    for sid in this.m_squadRecIds {
      let r = core.FindRecord(sid);
      if IsDefined(r) && r.alive && r.state == RNState.Hunting() {
        r.state = RNState.Waiting();
        r.returnAt = core.Now() + 2.0 * RNRules.Hour();
      }
    }
    ArrayClear(this.m_squadRecIds);
    if despawnNow {
      GameInstance.GetDynamicEntitySystem().DeleteTagged(n"RealNRAGE.Hunt");
      this.m_hasLeftovers = false;
      ArrayClear(this.m_leftoverIds);
      ArrayClear(this.m_gangMoveIds);
    } else {
      if !this.m_huntVChose {
        for id in this.m_huntIds {
          ArrayPush(this.m_gangMoveIds, id);
        }
      }
      for id in this.m_huntIds {
        ArrayPush(this.m_leftoverIds, id);
      }
      // Leave the bodies where they fell; clean up once V walks away.
      let player = GetPlayer(this.GetGameInstance());
      if IsDefined(player) {
        this.m_leftoverAt = player.GetWorldPosition();
        this.m_hasLeftovers = true;
      }
    }
    this.m_huntRecId = 0;
    ArrayClear(this.m_huntIds);
    ArrayClear(this.m_escapeTried);
    ArrayClear(this.m_hurtRevealed);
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
    let tags = GameInstance.GetDynamicEntitySystem();
    if tags.IsTagged(npc.GetEntityID(), n"RealNRAGE.Crew") {
      if IsDefined(player) {
        npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
        player.GetAttitudeAgent().SetAttitudeTowards(npc.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
      }
      RNLog("crew attached: " + (IsDefined(rec) ? rec.Name() : "?"));
      return;
    }
    if this.m_pinTarget && tags.IsTagged(npc.GetEntityID(), n"RealNRAGE.Target") && Equals(npc.GetEntityID(), this.m_huntNemesisId) && this.m_pin.value == 0ul
        && this.m_leadPin.value == 0ul {
      let pin: MappinData;
      pin.mappinType = t"Mappins.QuestDynamicMappinDefinition";
      pin.variant = gamedataMappinVariant.BountyHuntVariant;
      pin.active = true;
      pin.visibleThroughWalls = true;
      this.m_pin = GameInstance.GetMappinSystem(game).RegisterMappinWithObject(pin, npc, n"poi_mappin", new Vector3(0.0, 0.0, 2.0));
      RNLog("tracked lead pinned (mappin " + ToString(this.m_pin.value) + "): no hideout pin to keep, GPS tracks it once the map opens");
    }
    if IsDefined(rec) {
      let des = GameInstance.GetDynamicEntitySystem();
      let bossBody = des.IsTagged(npc.GetEntityID(), n"RealNRAGE.BossBody");
      // A borrowed boss body's look belongs to that boss's record, not his own: don't keep it.
      if Equals(rec.appearance, n"") && !bossBody {
        rec.appearance = npc.GetCurrentAppearanceName();
      }
      let isBoss = des.IsTagged(npc.GetEntityID(), n"RealNRAGE.Boss");
      // A boss (own boss record or not) gets the boss health; everyone else the health of his rank.
      let health = isBoss ? RNBossRules.HealthMultiplier() : RNRules.HealthMultiplier(rec.rank);
      let stats = GameInstance.GetStatsSystem(game);
      let id = Cast<StatsObjectID>(npc.GetEntityID());
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, health));
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.PowerLevel, gameStatModifierType.Additive, RNRules.LevelBonus(rec.rank)));
      this.ApplyAdaptations(npc, rec);
      this.ApplyTactics(npc, rec);
      if isBoss && Equals(npc.GetEntityID(), this.m_huntNemesisId) {
        this.StartBossFight(npc, rec);
      }
      RNLog((tags.IsTagged(npc.GetEntityID(), n"RealNRAGE.Street") ? "street member attached: " : "hunter attached: ") + rec.Describe());
    }
    // A street group is hostile to V in the game's own sense but unaware of V: the game's detection decides when
    // they notice, with its own awareness indicator filling and dropping (owner 16:23), instead of any timer of ours.
    // Gang traffic (anonymous gangers driving by) only when their gang has a reason (friend's test, 2026-12-06: a
    // Maelstrom car at 0 heat shot at V on sight): heat stage 2 or a contract. Otherwise the game's own attitude.
    if IsDefined(player) && tags.IsTagged(npc.GetEntityID(), n"RealNRAGE.Street") && this.TrafficMayAttack(npc) {
      npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
    }
    // A tracked lead's camp (play test 20:25: they stood passive until V fired): hostile to V in the game's own sense
    // but unaware, like a street group, so the game's detection decides when they notice V.
    if IsDefined(player) && tags.IsTagged(npc.GetEntityID(), n"RealNRAGE.Target") {
      npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
    }
    if IsDefined(player) && !tags.IsTagged(npc.GetEntityID(), n"RealNRAGE.Target") && !tags.IsTagged(npc.GetEntityID(), n"RealNRAGE.Street") {
      npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
      TargetTrackingExtension.InjectThreat(npc, player);
      // A head shows the boss health bar from the start of the fight, not only after V's first hit.
      let asNpc = npc as NPCPuppet;
      if IsDefined(asNpc) && asNpc.IsBoss() {
        BossHealthBarGameController.ReevaluateBossHealthBar(asNpc, player);
      }
    }
  }

  // A vehicle bumped another (Hooks/BumpHook.reds). V's vehicle bumping gang traffic twice within 15 s is ramming:
  // its riders turn on V, as for a hit (owner 22:04). One crash sends several events, so bumps a second apart count once.
  public func OnVehicleBump(car: ref<VehicleObject>, other: ref<GameObject>) -> Void {
    if ArraySize(this.m_arrivals) == 0 || !IsDefined(car) || !IsDefined(other) {
      return;
    }
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) || !VehicleComponent.IsMountedToVehicle(this.GetGameInstance(), player) {
      return;
    }
    let vCar = GetMountedVehicle(player);
    if !IsDefined(vCar) {
      return;
    }
    let gangCar: EntityID;
    if vCar.GetEntityID() == other.GetEntityID() {
      gangCar = car.GetEntityID();
    } else if vCar.GetEntityID() == car.GetEntityID() {
      gangCar = other.GetEntityID();
    } else {
      return;
    }
    let now = this.RealNow();
    for a in this.m_arrivals {
      if a.mode == 2 && !a.angry && a.car == gangCar {
        let n = ArraySize(a.bumps);
        if n > 0 && now - a.bumps[n - 1] < RNGangTrafficRules.BumpGap() {
          return;
        }
        ArrayPush(a.bumps, now);
        RNLog("gang traffic: V's vehicle bumped the " + RNRules.FactionName(a.gang) + (a.bike ? " bike" : " car") + " (" + ToString(ArraySize(a.bumps)) + ")");
        if RNGangTrafficRules.Rammed(a.bumps, now) {
          this.OnTrafficHit(car.GetEntityID() == gangCar ? car : other, RNCause.Unknown());
        }
        return;
      }
    }
  }

  // Any hit by V (HitHook): on a gang-traffic car or bike, or one of its riders, by any weapon (play test 22:00: a
  // sword on the car did nothing, only a gunshot made them react). Its riders turn on V at once, whatever the heat.
  public func OnTrafficHit(target: ref<GameObject>, cause: Int32) -> Void {
    if ArraySize(this.m_arrivals) == 0 || !IsDefined(target) {
      return;
    }
    let id = target.GetEntityID();
    for a in this.m_arrivals {
      if a.mode == 2 && !a.angry && (a.car == id || ArrayContains(a.riders, id)) {
        a.angry = true;
        let st = RNStreetSystem.Get(this.GetGameInstance());
        a.onSight = st.HasContract(a.gang) || st.FactionStage(a.gang) >= RNData.Int("Street.TrafficHostileStage", 2);
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        let n = 0;
        for r in a.riders {
          let p = GameInstance.FindEntityByID(game, r) as ScriptedPuppet;
          if IsDefined(p) && IsDefined(player) && !p.IsDead() {
            p.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
            TargetTrackingExtension.InjectThreat(p, player);
            n += 1;
          }
        }
        RNLog("gang traffic: V hit the " + RNRules.FactionName(a.gang) + (a.car == id ? (a.bike ? " bike" : " car") : " rider")
          + " (cause " + ToString(cause) + "), " + ToString(n) + " rider(s) hostile");
        return;
      }
    }
  }

  // Harm to this person is the gang's own move (RNHeatRules.GangsMove): the heat counts, the lay-low wait runs on.
  public func GangsMove(npc: ref<ScriptedPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let id = npc.GetEntityID();
    let rider = false;
    for a in this.m_arrivals {
      if a.mode == 2 && a.onSight && ArrayContains(a.riders, id) {
        rider = true;
      }
    }
    return RNHeatRules.GangsMove(ArrayContains(this.m_huntIds, id), this.m_huntVChose, ArrayContains(this.m_gangMoveIds, id), rider);
  }

  private func TrafficMayAttack(npc: ref<ScriptedPuppet>) -> Bool {
    let des = GameInstance.GetDynamicEntitySystem();
    if !des.IsTagged(npc.GetEntityID(), n"RealNRAGE.Traffic") {
      return true;
    }
    let gang = TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    let street = RNStreetSystem.Get(npc.GetGame());
    let ok = street.HasContract(gang) || street.FactionStage(gang) >= RNData.Int("Street.TrafficHostileStage", 2);
    RNLog("gang traffic: " + NameToString(gang) + (ok ? " riders hostile to V (heat stage " : " riders leave V alone (heat stage ")
      + ToString(street.FactionStage(gang)) + ")");
    return ok;
  }

  // Heat from an ordinary (game-spawned) ganger V killed (friend's test: heat stayed at 0 however many V killed).
  // Small and capped per real minute, so one big fight cannot jump a stage; scaled by the Heat speed setting and
  // held back like any harm nobody saw (Street.Shift). RealNRAGE.Heat.OrdinaryKill* in rules.yaml; 0 switches it off.
  private func OrdinaryKillHeat(npc: ref<ScriptedPuppet>, gang: CName) -> Void {
    let base = RNData.Int("Heat.OrdinaryKill", 1);
    if base <= 0 {
      return;
    }
    let rec = TweakDBInterface.GetCharacterRecord(npc.GetRecordID());
    let pts = base;
    if IsDefined(rec) && IsDefined(rec.Rarity()) {
      let r = rec.Rarity().Type();
      if Equals(r, gamedataNPCRarity.Rare) || Equals(r, gamedataNPCRarity.Officer) {
        pts += 1;
      } else if Equals(r, gamedataNPCRarity.Elite) || Equals(r, gamedataNPCRarity.Boss) || Equals(r, gamedataNPCRarity.MaxTac) {
        pts += 2;
      }
    }
    let cap = RNData.Int("Heat.OrdinaryKillCapPerMinute", 5);
    let now = this.RealNow();
    let i = 0;
    let at = -1;
    while i < ArraySize(this.m_okGang) {
      if Equals(this.m_okGang[i], gang) {
        at = i;
      }
      i += 1;
    }
    if at < 0 {
      ArrayPush(this.m_okGang, gang);
      ArrayPush(this.m_okAt, now);
      ArrayPush(this.m_okPts, 0);
      at = ArraySize(this.m_okGang) - 1;
    }
    if now - this.m_okAt[at] > 60.0 {
      this.m_okAt[at] = now;
      this.m_okPts[at] = 0;
    }
    pts = Min(pts, cap - this.m_okPts[at]);
    if pts <= 0 {
      RNLog("heat: " + NameToString(gang) + " ordinary kill, capped this minute");
      return;
    }
    this.m_okPts[at] += pts;
    // Shift halves gains rounding up, which made 1 and 2 points the same: doubled first, a kill gives exactly pts.
    RNStreetSystem.Get(this.GetGameInstance()).Shift(gang, 2 * pts, 0, this.GangsMove(npc));
  }

  // One line per reason a hunt could not start, when the reason changes (friend's test: no hunt for hours, no
  // word why). "" clears it.
  private func HuntWhy(why: String) -> Void {
    if NotEquals(why, this.m_huntWhy) {
      this.m_huntWhy = why;
      if NotEquals(why, "") {
        RNLog("hunt: skipped because " + why);
      }
    }
  }

  // ---- full heat: contracts, consequences and ways down (Core/Heat.reds, the owner 04:29) ----

  // Every tick: a contract goes out when a faction's heat is full, and is lifted once it has fallen back.
  private func CheckContracts(core: ref<RealNRAGESystem>) -> Void {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    for f in RNRules.NemesisFactions() {
      let city = street.CityStanding(f);
      let on = RNHeatRules.HasContract(street.Heat(f), city.contract);
      if on && !city.contract {
        city.contract = true;
        core.AddEvent(RNEventKind.Contract(), f, n"", 0, 0, 0, 1);
        street.Send(RNTextKind.Contract(), 0, 0, f);
        RNLog("contract: the " + RNRules.FactionName(f) + " put a contract on V");
      } else if !on && city.contract {
        city.contract = false;
        core.AddEvent(RNEventKind.Contract(), f, n"", 0, 0, 0, 0);
        street.Send(RNTextKind.ContractOff(), 0, 0, f);
        RNLog("contract: the " + RNRules.FactionName(f) + " lifted the contract");
      }
    }
  }

  // Every world turn: laying low cools each faction V has left alone; under a contract, someone may sell V out,
  // other factions may send bounty hunters, and V's crew may be jumped.
  private func HeatTurn(core: ref<RealNRAGESystem>) -> Void {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let here = street.CurrentDistrict();
    for f in RNRules.NemesisFactions() {
      let city = street.CityStanding(f);
      if core.Now() - city.lastHurt >= RNHeatRules.QuietHours() * RNRules.Hour() && street.Heat(f) > 0 {
        let ds = turf.Districts(f);
        street.Cool(f, RNHeatRules.CoolPerTurn(ArrayContains(ds, here)), 0, true);
      }
      if city.contract {
        this.SellOut(core, street, f);
        this.SendBountyHunter(core, f);
        this.JumpCrew(core, f);
      }
    }
  }

  // Someone V knows on the faction's turf talks: the faction's next hunter comes now, and knows where V will be.
  private func SellOut(core: ref<RealNRAGESystem>, street: ref<RNStreetSystem>, f: CName) -> Void {
    if RandRange(0, 100) >= RNHeatRules.SellOutPercent() {
      return;
    }
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let ds = turf.Districts(f);
    let who: ref<RNPerson>;
    for p in street.People() {
      if ArrayContains(ds, p.district) && (!IsDefined(who) || p.like < who.like) {
        who = p;
      }
    }
    if !IsDefined(who) {
      return;
    }
    let hunter: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && Equals(r.gang, f) && r.hate > 0 && !r.crew && r.state == RNState.Waiting() && this.MayHunt(r)
        && (!IsDefined(hunter) || r.hate > hunter.hate) {
        hunter = r;
      }
    }
    if !IsDefined(hunter) {
      return;
    }
    hunter.returnAt = core.Now();
    if who.informant {
      who.informant = false;
    }
    core.AddEvent(RNEventKind.SoldOut(), f, n"", hunter.id, who.id, hunter.rank);
    street.Send(RNTextKind.SoldOut(), hunter.id, who.id, f);
    RNLog("contract: " + who.Name() + " sold V out to the " + RNRules.FactionName(f));
  }

  // Another faction, not at war with the one that put out the contract, sends someone after the money.
  private func SendBountyHunter(core: ref<RealNRAGESystem>, f: CName) -> Void {
    if RandRange(0, 100) >= RNHeatRules.BountyPercent() {
      return;
    }
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && !r.crew && NotEquals(r.gang, f) && r.hate == 0 && r.rank >= 2 && r.rank <= 3
        && r.state == RNState.Waiting() && !r.exposed && !turf.AtWar(r.gang, f) {
        ArrayPush(pool, r);
      }
    }
    if ArraySize(pool) == 0 {
      return;
    }
    let b = pool[RandRange(0, ArraySize(pool))];
    b.hate = RNHeatRules.BountyHate();
    b.origin = RNOrigin.Bounty();
    b.returnAt = core.Now() + 2.0 * RNRules.Hour();
    core.AddEvent(RNEventKind.Bounty(), b.gang, f, b.id, 0, b.rank);
    RNStreetSystem.Get(this.GetGameInstance()).Send(RNTextKind.Bounty(), b.id, 0, f);
    RNLog("contract: bounty hunter " + b.Describe());
  }

  // The faction jumps one of V's crew and holds them at one of its hideouts until morning.
  private func JumpCrew(core: ref<RealNRAGESystem>, f: CName, opt force: Bool) -> Bool {
    if !force && RandRange(0, 100) >= RNHeatRules.JumpPercent() {
      return false;
    }
    let crew: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.alive && r.crew {
        if r.IsHostage() {
          return false; // one at a time
        }
        ArrayPush(crew, r);
      }
    }
    if ArraySize(crew) == 0 {
      return false;
    }
    let captor: ref<NemesisRecord>;
    for r in core.Records() {
      if r.ServesIn(f) && r.rank >= 2 && r.rank <= 3 && r.state == RNState.Waiting()
        && (!IsDefined(captor) || r.Temper() > captor.Temper()) {
        captor = r;
      }
    }
    if !IsDefined(captor) || !this.AssignHideout(core, captor, new Vector4(0.0, 0.0, 0.0, 1.0), false) {
      return false;
    }
    let c = crew[RandRange(0, ArraySize(crew))];
    c.hostageOf = f;
    c.captorId = captor.id;
    c.hostageUntil = core.Now() + RNHeatRules.HostageHours() * RNRules.Hour();
    captor.hate = Max(captor.hate, 10);
    if captor.origin == RNOrigin.None() {
      captor.origin = RNOrigin.Contract();
    }
    core.AddEvent(RNEventKind.Hostage(), f, n"", c.id, captor.id, captor.rank, 0);
    RNStreetSystem.Get(this.GetGameInstance()).SendVariant(RNTextKind.Hostage(), captor.id, 0, f, c.id);
    RNLog("contract: the " + RNRules.FactionName(f) + " jumped " + c.Name() + ", held by " + captor.Name());
    return true;
  }

  public func Hostage(core: ref<RealNRAGESystem>) -> ref<NemesisRecord> {
    for r in core.Records() {
      if r.alive && r.crew && r.IsHostage() {
        return r;
      }
    }
    return null;
  }

  // A hostage, once a real second: out of time, they die; whoever held them gone, they walk free; otherwise their
  // hideout is pinned, and V coming near places the captor, their people and the hostage there (same arrival rules as
  // a tracked lead's camp). True while V is near the place a rescue is due or under way (no lead camp then).
  private func HostagePoll(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>) -> Bool {
    let game = this.GetGameInstance();
    if !IsDefined(player) || !IsDefined(core) || player.IsReplacer() || !this.m_loadWaited {
      return false;
    }
    let c = this.Hostage(core);
    let mappins = GameInstance.GetMappinSystem(game);
    let captor = IsDefined(c) ? core.FindRecord(c.captorId) : null;
    if IsDefined(c) && core.Now() >= c.hostageUntil {
      this.KillHostage(core, c, captor);
      c = null;
    }
    if IsDefined(c) && (!IsDefined(captor) || !captor.alive) {
      // Whoever held them is gone: they walk free.
      RNLog("hostage: " + c.Name() + "'s captor " + (IsDefined(captor) ? captor.Name() + " is dead" : "#" + ToString(c.captorId) + " is gone")
        + ", they walk free");
      this.FreeHostagesOf(core, captor, 1);
      c = null;
    }
    let h = IsDefined(captor) && IsDefined(c) ? RNTurfSystem.Get(game).FindHideout(captor.hideout) : null;
    if IsDefined(c) && !IsDefined(h) && IsDefined(captor) {
      this.RescueWhy(c, -1.0, "the captor " + captor.Name() + " has no hideout (#" + ToString(captor.hideout) + ")");
    }
    let want = IsDefined(h);
    if this.m_rescuePin.value != 0ul && (!want || this.m_rescuePinRec != c.id || this.m_rescuePinHideout != h.id) {
      mappins.UnregisterMappin(this.m_rescuePin);
      this.m_rescuePin.value = 0ul;
    }
    if !want {
      this.m_rescueWaitSince = 0.0;
      return false;
    }
    let vPos = player.GetWorldPosition();
    let away = Vector4.Distance(vPos, h.Position());
    let rescueOn = this.m_huntRecId != 0 && this.m_huntRecId == captor.id;
    if this.m_rescuePin.value == 0ul && !rescueOn {
      let pin = RNJobs.Pin(RNJobs.Get(game).Open(RNJobKind.Hostage(), c.id));
      let pos = h.Position();
      pos.Z += 2.0;
      this.m_rescuePin = mappins.RegisterMappin(pin, pos);
      this.m_rescuePinRec = c.id;
      this.m_rescuePinHideout = h.id;
      RNLog("hostage pin: " + c.Name() + " held by " + captor.Name() + " at hideout #" + ToString(h.id) + " at "
        + FloatToStringPrec(h.x, 0) + "," + FloatToStringPrec(h.y, 0) + "," + FloatToStringPrec(h.z, 0) + ", "
        + FloatToStringPrec(away, 0) + " m from V");
    }
    if rescueOn {
      return away <= RNTurfRules.CampDespawnDistance();
    }
    if away > RNCampRules.SpawnDistance() {
      if this.m_rescueWaitSince > 0.0 {
        RNLog("hostage: V moved off from hideout #" + ToString(h.id) + " (" + FloatToStringPrec(away, 0) + " m) before the rescue was placed");
      }
      this.m_rescueWaitSince = 0.0;
      this.m_rescueWhy = "";
      return false;
    }
    // V is near where they are held.
    if RNInMenu(game) {
      return true;
    }
    if this.m_rescueWaitSince <= 0.0 {
      this.m_rescueWaitSince = this.RealNow();
      RNLog("hostage: V arrived near hideout #" + ToString(h.id) + " where " + captor.Name() + " holds " + c.Name() + ", "
        + FloatToStringPrec(away, 0) + " m off");
    }
    if this.m_huntRecId != 0 && !this.ClearForRescue(core, player, h) {
      this.RescueWhy(c, away, "another hunt or camp is on (#" + ToString(this.m_huntRecId) + ")");
      return true;
    }
    if RNSpawnSpot.Zone(game, player) == 0 {
      this.RescueWhy(c, away, "the game has not reported V's zone yet");
      return true;
    }
    if RNSpawnSpot.SafeHere(game, player) {
      this.RescueWhy(c, away, "V is somewhere safe");
      return true;
    }
    if RNSpawnSpot.Busy(game, player) || this.RealNow() < this.m_calmAt {
      this.RescueWhy(c, away, "V is in a conversation or scene");
      return true;
    }
    if RNLivingCity.Get(game).StoryBusy() {
      this.RescueWhy(c, away, "V is on a story objective");
      return true;
    }
    if captor.state == RNState.Hunting() {
      this.RescueWhy(c, away, "the captor " + captor.Name() + " is out hunting");
      return true;
    }
    if away < RNCampRules.MinDistance() {
      this.RescueWhy(c, away, "V is closer than " + FloatToStringPrec(RNCampRules.MinDistance(), 0) + " m");
      return true;
    }
    let waited = this.RealNow() - this.m_rescueWaitSince;
    let why = "";
    if RNSpawnSpot.OutOfSight(game, player, h.Position()) {
      why = "out of sight";
    } else if RNSpawnSpot.Behind(player, h.Position()) {
      why = "behind V";
    } else if away >= RNCampRules.InViewMinDistance() {
      why = "in view, far enough off";
    } else if waited >= RNCampRules.WaitSeconds() {
      why = "in view, placed after waiting " + FloatToStringPrec(waited, 0) + " s";
    }
    if Equals(why, "") {
      this.RescueWhy(c, away, "the spot is in V's view");
      return true;
    }
    this.m_rescueWaitSince = 0.0;
    this.m_rescueWhy = "";
    this.StartRescue(core, player, c, captor, h, away, why);
    return true;
  }

  // A lead's camp (not the captor's) is up while V stands at the place a hostage is held: the hostage comes first.
  // The camp goes only while its people can't be seen vanish (out of sight or past the camp distance) and V is not
  // fighting; the lead waits at their hideout as when V walks away. True if nothing is in the way now.
  private func ClearForRescue(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, h: ref<RNHideout>) -> Bool {
    if this.m_huntRecId == 0 {
      return true;
    }
    if !this.m_huntIsTarget || player.IsInCombat() {
      return false;
    }
    let camp = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(this.m_campHideout);
    if !IsDefined(camp) || camp.id == h.id {
      return false;
    }
    let vPos = player.GetWorldPosition();
    let campAway = Vector4.Distance(vPos, camp.Position());
    if campAway < Vector4.Distance(vPos, h.Position())
      || campAway < RNTurfRules.CampSpawnDistance() && !RNSpawnSpot.OutOfSight(this.GetGameInstance(), player, camp.Position()) {
      return false;
    }
    let rec = core.FindRecord(this.m_huntRecId);
    if IsDefined(rec) && rec.alive {
      rec.state = RNState.Waiting();
      RNLog("hostage: " + rec.Name() + "'s camp at hideout #" + ToString(camp.id) + " (" + FloatToStringPrec(campAway, 0)
        + " m off) makes way for the rescue at #" + ToString(h.id));
    }
    this.EndHunt(true);
    return true;
  }

  // Why the rescue is not placed yet, logged when it changes and every 10 real seconds while it holds.
  private func RescueWhy(c: ref<NemesisRecord>, away: Float, why: String) -> Void {
    if NotEquals(why, this.m_rescueWhy) || this.RealNow() - this.m_rescueLogAt > 10.0 {
      this.m_rescueWhy = why;
      this.m_rescueLogAt = this.RealNow();
      RNLog("hostage: rescue of " + c.Name() + " waits" + (away >= 0.0 ? ", V " + FloatToStringPrec(away, 0) + " m off" : "") + ": " + why);
    }
  }

  // The rescue: the captor and their people are at the hideout and ready for V; the hostage kneels with them. Like a
  // camp, the spot moves to open ground at street level so nobody stands inside a building.
  private func StartRescue(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, c: ref<NemesisRecord>, captor: ref<NemesisRecord>,
      h: ref<RNHideout>, away: Float, why: String) -> Void {
    let mappins = GameInstance.GetMappinSystem(this.GetGameInstance());
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let spot = h.Position();
    let r = nav.FindPointInSphereOnlyHumanNavmesh(spot, 10.0, NavGenAgentSize.Human, false);
    if Equals(r.status, worldNavigationRequestStatus.OK) {
      spot = r.point;
    }
    spot = this.CampSpot(player, h.Position(), spot);
    h.x = spot.X;
    h.y = spot.Y;
    h.z = spot.Z;
    RNLog("hostage: rescue started for " + c.Name() + " at hideout #" + ToString(h.id) + ", V " + FloatToStringPrec(away, 0) + " m off, "
      + why + "; spot " + FloatToStringPrec(spot.X, 0) + "," + FloatToStringPrec(spot.Y, 0) + "," + FloatToStringPrec(spot.Z, 0)
      + (RNSpawnSpot.StreetLevel(this.GetGameInstance(), player, spot, RNSpawnSpot.CampHeightDifference()) ? " (street level)" : " (no street spot found)"));
    if this.m_rescuePin.value != 0ul {
      // Kept (moved to the spot) so V's GPS tracking carries over; it goes when the hostage is free or dead.
      let rp = spot;
      rp.Z += 2.0;
      mappins.SetMappinPosition(this.m_rescuePin, rp);
    }
    this.m_huntVChose = true;
    this.SpawnHunt(core, player, captor, spot, true);
    if this.m_huntRecId != captor.id {
      RNLog("hostage: the captor " + captor.Name() + " could not be placed, the rescue tries again");
      return;
    }
    let spec = new DynamicEntitySpec();
    spec.recordID = c.recordID;
    if NotEquals(c.appearance, n"") {
      spec.appearanceName = c.appearance;
    }
    spec.position = spot;
    spec.position.Y += 3.0;
    spec.position = this.Snap(spec.position, spot);
    spec.orientation = player.GetWorldOrientation();
    spec.persistState = false;
    spec.persistSpawn = false;
    spec.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Crew"];
    let id = GameInstance.GetDynamicEntitySystem().CreateEntity(spec);
    this.Life().Hostage(id, spec.recordID, spec.position, spec.orientation);
    ArrayPush(this.m_huntIds, id);
    ArrayPush(this.m_crewRecIds, c.id);
    ArrayPush(this.m_crewEntIds, id);
    core.LinkEntity(id, c.id);
    RNLog("hostage: " + c.Name() + " placed kneeling at " + FloatToStringPrec(spec.position.X, 0) + "," + FloatToStringPrec(spec.position.Y, 0) + ","
      + FloatToStringPrec(spec.position.Z, 0) + " with " + captor.Name() + " (record " + TDBID.ToStringDEBUG(spec.recordID) + ")");
  }

  // The one holding V's crew member is down (how: 1 rescued, 2 ransomed): the hostage goes free.
  public func FreeHostagesOf(core: ref<RealNRAGESystem>, captor: ref<NemesisRecord>, how: Int32) -> Void {
    for r in core.Records() {
      if r.alive && r.crew && r.IsHostage() && (!IsDefined(captor) || r.captorId == captor.id) {
        RNLog("hostage: " + r.Name() + " free, job closes as done (" + (how == 2 ? "ransom paid" : IsDefined(captor) && captor.alive
          ? "captor " + captor.Name() + " beaten" : "captor dead or gone") + ")");
        core.AddEvent(RNEventKind.Hostage(), r.hostageOf, n"", r.id, r.captorId, IsDefined(captor) ? captor.rank : 0, how);
        if !RNJobs.Get(this.GetGameInstance()).Close(r.id, true) {
          RNNotify(this.GetGameInstance(), how == 2 ? r.Name() + " is free. The money did the talking." : "You got " + r.Name() + " out.");
        }
        r.hostageOf = n"";
        r.captorId = 0;
        r.hostageUntil = 0.0;
      }
    }
  }

  private func KillHostage(core: ref<RealNRAGESystem>, c: ref<NemesisRecord>, captor: ref<NemesisRecord>) -> Void {
    RNJobs.Get(this.GetGameInstance()).Close(c.id, false);
    core.AddEvent(RNEventKind.Hostage(), c.hostageOf, n"", c.id, c.captorId, IsDefined(captor) ? captor.rank : 0, 3);
    let street = RNStreetSystem.Get(this.GetGameInstance());
    street.SendVariant(RNTextKind.HostageDead(), c.captorId, 0, c.hostageOf, c.id);
    c.hostageOf = n"";
    c.captorId = 0;
    c.alive = false;
    c.state = RNState.Dead();
    c.fate = RNFate.KilledInFeud();
    RNLog("hostage: " + c.Name() + " killed, V ran out of time; job closes as failed");
  }

  public func RansomCost(c: ref<NemesisRecord>) -> Int32 {
    return RNHeatRules.RansomCost(c.rank);
  }

  // CONTACTS, after confirmation.
  public func PayRansom(crewId: Int32) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let c = core.FindRecord(crewId);
    if !IsDefined(c) || !c.IsHostage() {
      return false;
    }
    let cost = this.RansomCost(c);
    if !this.Pay(cost) {
      RNNotify(this.GetGameInstance(), "Not enough eddies: the " + RNRules.FactionName(c.hostageOf) + " want " + ToString(cost) + ".");
      return false;
    }
    RNLog("hostage: V paid the " + RNRules.FactionName(c.hostageOf) + " " + ToString(cost) + " eddies ransom for " + c.Name());
    this.FreeHostagesOf(core, core.FindRecord(c.captorId), 2);
    return true;
  }

  // The leads V holds: alive, known, not crew. Max RealNRAGE.Leads.Max (8); a lead nobody follows up goes cold after
  // RealNRAGE.Leads.ExpireGameHours (24) unless V is tracking them (owner 20:33: the Tyger Claws filled the menu).
  private let m_leadSentFac: array<CName>;
  private let m_leadSentAt: array<Float>;

  private func LeadSentAt(fac: CName) -> Float {
    let i = ArrayFindFirst(this.m_leadSentFac, fac);
    return i >= 0 ? this.m_leadSentAt[i] : -100000.0;
  }

  private func NoteLeadSent(fac: CName, at: Float) -> Void {
    let i = ArrayFindFirst(this.m_leadSentFac, fac);
    if i >= 0 {
      this.m_leadSentAt[i] = at;
    } else {
      ArrayPush(this.m_leadSentFac, fac);
      ArrayPush(this.m_leadSentAt, at);
    }
  }

  // Fixer jobs V holds: a lead a fixer passed on with a bounty still unpaid, alive and not yet dropped or passed.
  private func OpenFixerJobs(core: ref<RealNRAGESystem>) -> Int32 {
    let n = 0;
    for r in core.Records() {
      if r.alive && r.exposed && !r.crew && NotEquals(r.sentBy, n"") && r.bounty > 0 {
        n += 1;
      }
    }
    return n;
  }

  // Why no fixer offer may go now (RNJobRules.Block), 0 if one may.
  private func FixerBlock(core: ref<RealNRAGESystem>) -> Int32 {
    let jobs = RNJobs.Get(this.GetGameInstance());
    if !IsDefined(jobs) {
      return 0;
    }
    return jobs.Gate(RNStreetSystem.Get(this.GetGameInstance()).FixerHere(), this.OpenFixerJobs(core));
  }

  // V passed on a fixer's offer or let it lapse (Nemesis/Journal.reds): the target stays a plain lead, with no bounty.
  public func FixerOfferPassed(recId: Int32) -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = IsDefined(core) ? core.FindRecord(recId) : null;
    if IsDefined(rec) && NotEquals(rec.sentBy, n"") {
      RNLog("jobs: offer on " + rec.Name() + " passed, no bounty");
      rec.sentBy = n"";
      rec.bounty = 0;
    }
  }

  private func OpenLeads(core: ref<RealNRAGESystem>) -> Int32 {
    let n = 0;
    for r in core.Records() {
      if r.alive && r.exposed && !r.crew && !r.IsSpike() {
        n += 1;
      }
    }
    return n;
  }

  private func PruneLeads(core: ref<RealNRAGESystem>) -> Void {
    let now = core.Now();
    let life = Cast<Float>(RNData.Int("Leads.ExpireGameHours", 24)) * RNRules.Hour();
    let max = RNData.Int("Leads.Max", 8);
    let open = 0;
    let oldest: ref<NemesisRecord>;
    for r in core.Records() {
      if !r.alive || r.crew || r.IsSpike() || !r.exposed {
        r.leadAt = 0.0;
      } else {
        if r.leadAt <= 0.0 {
          r.leadAt = now;
        }
        let free = !r.tracked && r.state != RNState.Hunting();
        if free && now - r.leadAt > life {
          RNLog("lead cold: " + r.Describe());
          r.exposed = false;
          r.leadAt = 0.0;
        } else {
          open += 1;
          if free && (!IsDefined(oldest) || r.leadAt < oldest.leadAt) {
            oldest = r;
          }
        }
      }
    }
    if open > max && IsDefined(oldest) {
      RNLog("lead dropped, too many: " + oldest.Describe());
      // Not silently (friend's test): say who went and why, and where to tidy up.
      RNNotify(this.GetGameInstance(), "Lead on " + oldest.Name() + " went cold: you hold " + ToString(max)
        + " leads at most. Drop the ones you don't want in CONTACTS > LEADS.");
      RNJobs.Get(this.GetGameInstance()).Forget(oldest.id);
      oldest.exposed = false;
      oldest.leadAt = 0.0;
    }
  }

  // V downed a member of a faction: whoever is at war with that faction is grateful, and now and then sends a lead.
  private func WorkedFor(core: ref<RealNRAGESystem>, downed: CName, killed: Bool, justDowned: Int32) -> Void {
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let street = RNStreetSystem.Get(this.GetGameInstance());
    for e in turf.Enemies(downed) {
      let pts = this.EnemyCoolLeft(e, RNHeatRules.WorkFearDrop(justDowned != 0, killed));
      if pts > 0 {
        street.Cool(e, pts, pts);
      }
      let city = street.CityStanding(e);
      city.jobs += 1;
      core.AddEvent(RNEventKind.Job(), e, downed, 0, 0, 0, city.jobs);
      // Every few jobs, and a small chance each time, from any faction at war with the one V downed (owner 14:02).
      // At most one lead from a faction per game hour, and none while V already holds the maximum (owner 20:33).
      let offerGap = RNRules.Hour();
      let lastAt = this.LeadSentAt(e);
      let canOffer = core.Now() - lastAt >= offerGap && this.OpenLeads(core) < RNData.Int("Leads.Max", 8);
      let want = canOffer && (city.jobs % RNHeatRules.JobsPerLead() == 0 || RandRange(0, 100) < RNData.Int("Street.JobLeadPercent", 8));
      // Fixer offers are capped: one open at a time, a gap between offers, a few a day, a rest per fixer (owner 20:51).
      let block = want ? this.FixerBlock(core) : 0;
      if block != 0 {
        RNLog("jobs: offer skipped, " + RNJobRules.BlockWhy(block));
      }
      if want && block == 0 {
        let lead = this.InformantLead(core, downed);
        // Never the one V has just downed: the bounty would be paid on the spot and the lead would end before it began
        // (session 3: "a lead for Katana Ken, paid 600 straight away, nothing in the menu").
        if IsDefined(lead) && lead.id != justDowned {
          lead.exposed = true;
          RNSignature.LearnFromLead(lead);
          lead.sentBy = e;
          lead.bounty = 300 + 150 * lead.rank;
          this.AssignHideout(core, lead, new Vector4(0.0, 0.0, 0.0, 1.0), false);
          street.SendFixerJob(lead.id, e);
          RNJobs.Get(this.GetGameInstance()).NoteOffer();
          this.NoteLeadSent(e, core.Now());
        }
      }
    }
  }

  // How much of an enemy-cooling drop for gang may go now, counted against its per-minute cap; logs a trim.
  private func EnemyCoolLeft(gang: CName, pts: Int32) -> Int32 {
    let now = this.RealNow();
    let at = ArrayFindFirst(this.m_ecGang, gang);
    if at < 0 {
      ArrayPush(this.m_ecGang, gang);
      ArrayPush(this.m_ecAt, now);
      ArrayPush(this.m_ecPts, 0);
      at = ArraySize(this.m_ecGang) - 1;
    }
    if now - this.m_ecAt[at] > 60.0 {
      this.m_ecAt[at] = now;
      this.m_ecPts[at] = 0;
    }
    let left = RNHeatRules.TrimToCap(pts, this.m_ecPts[at], RNHeatRules.EnemyCoolCap());
    if left < pts {
      RNLog("heat: " + NameToString(gang) + " enemy cooling capped this minute (" + ToString(pts - left) + " of " + ToString(pts) + " points dropped)");
    }
    this.m_ecPts[at] += left;
    return left;
  }

  // Open jobs whose person changed outside the job (owner 20:43): done, failed with a word from the fixer, or kept
  // (RNJobRules.Outcome). Runs every tick, before the lead pin would quietly drop a job whose target is gone.
  private func WatchJobs(core: ref<RealNRAGESystem>) -> Void {
    let jobs = RNJobs.Get(this.GetGameInstance());
    if !IsDefined(jobs) {
      return;
    }
    let kind = 1;
    while kind <= RNJobKind.Count() {
      let id = jobs.OpenRec(kind);
      if id != 0 {
        let rec = core.FindRecord(id);
        let out = RNJobRules.Outcome(kind, IsDefined(rec), IsDefined(rec) && rec.alive, IsDefined(rec) && rec.crew,
          IsDefined(rec) ? rec.fate : RNFate.Alive());
        if out != 0 {
          let who = IsDefined(rec) ? rec.Name() : "#" + ToString(id);
          let why = IsDefined(rec) ? (rec.alive ? "joined V's crew" : RNFate.Label(rec.fate)) : "record gone";
          RNLog("job watch: " + RNJobKind.Name(kind) + " job on " + who + " " + (out == 1 ? "done" : "failed") + " (" + why + ")");
          if out == 1 {
            jobs.Close(id, true);
            if IsDefined(rec) {
              this.PayBounty(rec);
            }
          } else {
            let f = jobs.FixerOf(id);
            jobs.Close(id, false);
            jobs.Release(id);
            if IsDefined(rec) {
              rec.sentBy = n"";
              rec.bounty = 0;
            }
            if f > 0 {
              RNNotify(this.GetGameInstance(), "Text from " + RNFixer.Name(f) + "
" + RNJobRules.BeatenToIt(id));
            } else if kind != RNJobKind.Hostage() {
              RNNotify(this.GetGameInstance(), "Lead gone cold: " + who + " (" + why + ").");
            }
          }
        }
      }
      kind += 1;
    }
  }

  // A faction that sent V this lead pays when V takes him down (beaten or killed), once.
  private func PayBounty(rec: ref<NemesisRecord>) -> Void {
    if Equals(rec.sentBy, n"") {
      return;
    }
    let pay = rec.bounty;
    let from = rec.sentBy;
    rec.sentBy = n"";
    rec.bounty = 0;
    GameInstance.GetTransactionSystem(this.GetGameInstance()).GiveMoney(GetPlayer(this.GetGameInstance()), pay, n"money");
    RNLog("bounty: " + RNRules.FactionName(from) + " pay " + ToString(pay) + " for " + rec.Name());
    if !RNJobs.Get(this.GetGameInstance()).Paid(rec.id) {
      RNNotifyGang(this.GetGameInstance(), from, "Paid " + ToString(pay) + " eddies for " + rec.Nick() + ".");
    }
  }

  // Settings > Respec V (owner 14:21): the game's own free respec (every perk off, points back), plus every attribute
  // sold back. Unverified in game; logged.
  public func Respec() -> Bool {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return false;
    }
    // The game's own attribute reset (Perks screen): the 2.x perk trees are "new perks"; the old RemoveAllPerks only
    // touches the retired tree (session 3: perks stayed flagged as taken). The game refuses when the cyberware V wears
    // would no longer fit the capacity the perks give; looted capacity shards are not touched either way.
    let can = PlayerDevelopmentSystem.CanSellNewPerks(player);
    if !can.success {
      RNNotify(game, "Respec blocked: " + GetLocalizedText(can.message));
      RNLog("respec: blocked by the game (" + can.message + ")");
      return false;
    }
    let data = PlayerDevelopmentSystem.GetData(player);
    data.ResetNewPerks();
    data.ResetAttributes();
    player.QueueEvent(new PlayerDevUpdateDataEvent());
    RNLog("respec: new perks and attributes reset (the game's own reset)");
    RNNotify(game, "V's attributes and perks are refunded. Spend them again.");
    return true;
  }

  // Who would take a lead on rec off V's hands: an enemy at war with his faction, else his faction's worst rival.
  public func GiveUpTo(rec: ref<NemesisRecord>) -> CName {
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let enemies = turf.Enemies(rec.gang);
    if ArraySize(enemies) > 0 {
      return enemies[0];
    }
    let best = n"";
    let worst = 0;
    for f in RNRules.NemesisFactions() {
      if NotEquals(f, rec.gang) {
        let v = turf.Relation(rec.gang, f).value;
        if v < worst {
          worst = v;
          best = f;
        }
      }
    }
    return best;
  }

  // CONTACTS, after confirmation: V hands a lead to his faction's enemy. They cool toward V; his own faction finds
  // out; half the time he doesn't survive it. Heads can't be given up: they still need V's own lead (owner, 22:40).
  public func GiveUp(recId: Int32) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = core.FindRecord(recId);
    if !IsDefined(rec) || !rec.alive || !rec.exposed || rec.crew || RNRules.IsBossRank(rec.rank) || rec.state == RNState.Hunting() {
      return false;
    }
    let to = this.GiveUpTo(rec);
    if Equals(to, n"") {
      return false;
    }
    let street = RNStreetSystem.Get(this.GetGameInstance());
    street.Cool(to, RNHeatRules.GiveUpCool(), RNHeatRules.GiveUpRespect());
    let own = street.CityStanding(rec.gang);
    own.fear = RNRules.Clamp(own.fear + RNHeatRules.GiveUpBurn() * RealNRAGESystem.Get(this.GetGameInstance()).HeatMult(), 0, RNStreetRules.HeatMax());
    rec.exposed = false;
    rec.tracked = false;
    rec.hideout = 0;
    let killed = RandRange(0, 100) < RNHeatRules.GiveUpKillPercent();
    core.AddEvent(RNEventKind.GaveUp(), to, rec.gang, rec.id, 0, rec.rank, killed ? 1 : 0);
    street.Send(RNTextKind.GaveUp(), rec.id, 0, to);
    if killed {
      this.Remove(core, rec, RNFate.KilledInFeud());
      RNWorldSim.OnDeath(core, rec, to, this.GetGameInstance());
    } else {
      rec.vendetta = to;
    }
    RNLog("gave up " + rec.Name() + " to the " + RNRules.FactionName(to) + (killed ? ", who killed him" : ""));
    return true;
  }

  // CONTACTS, after confirmation: a crew member goes home to the faction they left. That faction cools a lot.
  public func SendBack(recId: Int32) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = core.FindRecord(recId);
    if !IsDefined(rec) || !rec.alive || !rec.crew || rec.IsHostage() || Equals(rec.formerGang, n"")
      || !RNRules.MayJoin(rec.formerGang, rec.female) {
      return false;
    }
    // V hands a crew member back to the gang they walked out on (owner, 12:23): betrayal, not a homecoming. The
    // gang cools; they live (the gang has its own plans for them) and hate V completely from now on.
    let home = rec.formerGang;
    rec.crew = false;
    rec.gang = home;
    rec.rank = 1;
    // No room at the bottom: they wait their turn, off the ladder (owner 19:41).
    rec.queued = core.CountAt(home, 1) >= RNRules.BaseRecruits();
    rec.hate = 100;
    rec.fear = 0;
    rec.origin = RNOrigin.Fought();
    rec.fate = RNFate.Alive();
    rec.state = RNState.Waiting();
    rec.returnAt = core.Now() + 24.0 * RNRules.Hour();
    rec.AddStory(RNStoryKind.HandedOver(), 0, RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict(), core.Now(), true, 0);
    let i = ArraySize(this.m_crewRecIds) - 1;
    while i >= 0 {
      if this.m_crewRecIds[i] == rec.id {
        ArrayErase(this.m_crewRecIds, i);
        ArrayErase(this.m_crewEntIds, i);
      }
      i -= 1;
    }
    let street = RNStreetSystem.Get(this.GetGameInstance());
    street.Cool(home, RNHeatRules.SendBackCool(), RNHeatRules.SendBackRespect());
    // Sometimes the gang just kills them. Permanent: dead, no survival roll, never back (owner 19:41).
    if RandRange(0, 100) < RNHeatRules.SendBackKillPercent() {
      rec.queued = false;
      rec.presumedDead = false;
      this.Remove(core, rec, RNFate.KilledInFeud());
      RNWorldSim.OnDeath(core, rec, home, this.GetGameInstance());
      core.AddEvent(RNEventKind.SentBack(), home, n"", rec.id, 0, 1);
      RNNotify(this.GetGameInstance(), rec.Nick() + " was killed by the " + RNRules.FactionName(home) + " the moment V handed them over.");
      RNLog("handed over " + rec.Name() + " to the " + RNRules.FactionName(home) + ", who killed them");
      return true;
    }
    core.AddEvent(RNEventKind.SentBack(), home, n"", rec.id, 0, 1);
    street.Send(RNTextKind.SentBack(), rec.id, 0, home);
    if rec.queued {
      RNNotify(this.GetGameInstance(), rec.Nick() + " has to wait for a place with the " + RNRules.FactionName(home) + ": the bottom rank is full.");
    }
    RNLog("handed over " + rec.Name() + " to the " + RNRules.FactionName(home) + (rec.queued ? " (queued)" : ""));
    return true;
  }
}

public class RNPromptPoll extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.PollPrompts();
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

public class NemesisInterrogation extends DelayCallback {
  public let director: wref<NemesisDirector>;
  public let npc: wref<NPCPuppet>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.Interrogate(this.npc);
    }
  }
}

public class NemesisMercyCheck extends DelayCallback {
  public let director: wref<NemesisDirector>;
  public let recId: Int32;
  public let scars: Int32;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.ConfirmMercy(this.recId, this.scars);
    }
  }
}

public class NemesisArmCrew extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.ArmCrew();
    }
  }
}

public class NemesisBodyCheck extends DelayCallback {
  public let director: wref<NemesisDirector>;
  public let recId: Int32;
  public let cause: Int32;
  public let body: EntityID;
  public let at: Vector4;
  public let left: Float;
  public let cap: Float;
  public let near: Int32;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.CheckBody(this);
    }
  }
}

public class NemesisEscape extends DelayCallback {
  public let director: wref<NemesisDirector>;
  public let npc: wref<ScriptedPuppet>;
  public let recId: Int32;
  public let cause: Int32;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.FinishEscape(this);
    }
  }
}

public class RNBackupCheck extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.BackupCheck();
    }
  }
}

public class RNCrewCall extends DelayCallback {
  public let director: wref<NemesisDirector>;
  public let stage: Int32;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.CrewCallStep(this.stage);
    }
  }
}

public abstract class RNCrewVoice {
  // The pool of "on my way" lines for a gang's persona.
  public static func For(gang: CName) -> Int32 {
    switch NameToString(gang) {
      case "TygerClaws": return RNLines.CrewTygerClaws();
      case "Valentinos": return RNLines.CrewValentinos();
      case "Maelstrom": return RNLines.CrewMaelstrom();
      case "Animals": return RNLines.CrewAnimals();
      case "VoodooBoys": return RNLines.CrewVoodooBoys();
      case "SixthStreet": return RNLines.CrewSixthStreet();
      case "Scavengers": return RNLines.CrewScavengers();
      case "TheMox": return RNLines.CrewTheMox();
      case "Wraiths": return RNLines.CrewWraiths();
      case "Barghest": return RNLines.CrewBarghest();
      case "Arasaka": return RNLines.CrewArasaka();
      case "Militech": return RNLines.CrewMilitech();
    }
    return RNLines.CrewNCPD();
  }
}

public class RNBackupArrive extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.BackupArrive();
    }
  }
}

// Three seconds after a scene's bodies appeared: they are killed where they stand (spike S4: the body stays, no loot).
public class RNSceneKill extends DelayCallback {
  public let game: GameInstance;
  public let ids: array<EntityID>;

  public func Call() -> Void {
    for id in this.ids {
      let npc = GameInstance.FindEntityByID(this.game, id) as NPCPuppet;
      if IsDefined(npc) && !npc.IsDead() {
        npc.Kill(null, false, false);
      }
    }
  }
}

public class RNStreetWatch extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.WatchStreet();
    }
  }
}

// A few seconds after the burnout effect was put on them: if they are somehow still standing, finish it.
public class RNBurnoutFinish extends DelayCallback {
  public let npc: wref<ScriptedPuppet>;

  public func Call() -> Void {
    if IsDefined(this.npc) && !this.npc.IsDead() {
      this.npc.Kill(GetPlayer(this.npc.GetGame()), false, false);
    }
  }
}

public class RNLootRefresh extends DelayCallback {
  public let npc: wref<ScriptedPuppet>;

  public func Call() -> Void {
    if IsDefined(this.npc) && !this.npc.IsDead() {
      let on = new InteractionSetEnableEvent();
      on.enable = true;
      on.layer = n"Loot";
      this.npc.QueueEvent(on);
    }
  }
}
