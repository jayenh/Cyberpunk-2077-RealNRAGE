module RealNRAGE.Spikes
import RealNRAGE.Core.*

// Spike A (spawning) and spike B (persistence). See docs/spikes/PHASE0.md.
//
// A: spawn a gang member in front of V with Codeware's DynamicEntitySystem, make him hostile, record his appearance.
// B: the record lives in RealNRAGESystem's persistent fields; save, reload, and RespawnLast() brings back the same man.
//
// Called from the developer CET hotkeys (mod/bin/x64/plugins/cyber_engine_tweaks/mods/RealNRAGE-dev/init.lua).
public class SpawnSpike extends ScriptableSystem {
  // A combat-ready Tyger Claws record. Seen on a game-spawned Tyger Claw in play test 1 (2026-12-04), so it exists in 2.5.
  // SetRecord() below swaps it from the CET console without recompiling.
  private let m_recordID: TweakDBID;
  private let m_gang: CName;
  // What this session spawned, for the one-at-a-time check (not saved: spawns don't persist).
  private let m_spawnedIds: array<EntityID>;
  private let m_spawnedRecs: array<Int32>;

  public static func Get(game: GameInstance) -> ref<SpawnSpike> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Spikes.SpawnSpike") as SpawnSpike;
  }

  public func OnAttach() -> Void {
    this.m_recordID = t"Character.lch_tyger_claws_biker1_melee1_baseball_ma";
    this.m_gang = n"TygerClaws";

    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnSpawnAttached")
      .AddTarget(DynamicEntityTarget.Tag(n"RealNRAGE.Spike"));
  }

  // CET console: try another character record without recompiling, e.g.
  //   Game.GetScriptableSystemsContainer():Get("RealNRAGE.Spikes.SpawnSpike"):SetRecord("Character.xyz", "TygerClaws")
  public func SetRecord(recordName: String, gang: String) -> Void {
    this.m_recordID = TDBID.Create(recordName);
    this.m_gang = StringToName(gang);
    RNLog("spawn record set to " + recordName + " (" + gang + ")");
  }

  // Hotkey: spawn a new named ganger about 8 m in front of V, and make a record for him.
  public func SpawnNew() -> Void {
    let handles: array<CName> = [n"Paper Tiger", n"Katana Ken", n"Neon Fang", n"Static", n"Glitch", n"Overclock"];
    let handle = handles[RandRange(0, ArraySize(handles))];
    let rec = RealNRAGESystem.Get(this.GetGameInstance()).NewRecord(handle, this.m_gang, this.m_recordID);
    this.Spawn(rec);
  }

  // A tag per record, so we can tell whether that man is already spawned.
  private static func RecordTag(rec: ref<NemesisRecord>) -> CName {
    return StringToName("RealNRAGE.Record." + IntToString(rec.id));
  }

  // Hotkey: spawn the newest record again, with the same record and appearance. Run it after a save and reload.
  public func RespawnLast() -> Void {
    let records = RealNRAGESystem.Get(this.GetGameInstance()).Records();
    if ArraySize(records) == 0 {
      RNLog("respawn: no records in this save");
      return;
    }
    let rec = records[ArraySize(records) - 1];
    if !rec.alive {
      RNLog("respawn: " + NameToString(rec.handle) + " is dead in this save");
      return;
    }
    // One of him at a time: if he is still in the world, don't make a second copy.
    if this.IsInWorld(rec) {
      RNLog("respawn: " + NameToString(rec.handle) + " is already in the world");
      return;
    }
    this.Spawn(rec);
  }

  // Two checks, because neither is proven in game yet: the per-record tag, and the entity ids we spawned.
  private func IsInWorld(rec: ref<NemesisRecord>) -> Bool {
    let des = GameInstance.GetDynamicEntitySystem();
    let byTag = des.IsPopulated(SpawnSpike.RecordTag(rec));
    let byId = false;
    let i = 0;
    while i < ArraySize(this.m_spawnedIds) {
      if this.m_spawnedRecs[i] == rec.id {
        let id = this.m_spawnedIds[i];
        if des.IsSpawned(id) || des.IsSpawning(id) {
          byId = true;
        }
      }
      i += 1;
    }
    RNLog("in-world check for #" + IntToString(rec.id) + ": byTag=" + ToString(byTag) + " byId=" + ToString(byId));
    return byTag || byId;
  }

  // Hotkey: remove every entity this mod spawned.
  public func DespawnAll() -> Void {
    GameInstance.GetDynamicEntitySystem().DeleteTagged(n"RealNRAGE");
    ArrayClear(this.m_spawnedIds);
    ArrayClear(this.m_spawnedRecs);
    RNLog("despawned all RealNRAGE entities");
  }

  private func Spawn(rec: ref<NemesisRecord>) -> Void {
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) {
      return;
    }
    let pos = player.GetWorldPosition();
    let fwd = player.GetWorldForward();
    pos.X += fwd.X * 8.0;
    pos.Y += fwd.Y * 8.0;

    let spec = new DynamicEntitySpec();
    spec.recordID = rec.recordID;
    if NotEquals(rec.appearance, n"") {
      spec.appearanceName = rec.appearance;
    }
    spec.position = pos;
    spec.orientation = player.GetWorldOrientation();
    // The engine must not keep him: our record is the source of truth, and we spawn him when we want him.
    spec.persistState = false;
    spec.persistSpawn = false;
    spec.tags = [n"RealNRAGE", n"RealNRAGE.Spike", SpawnSpike.RecordTag(rec)];

    let entityId = GameInstance.GetDynamicEntitySystem().CreateEntity(spec);
    ArrayPush(this.m_spawnedIds, entityId);
    ArrayPush(this.m_spawnedRecs, rec.id);
    RealNRAGESystem.Get(this.GetGameInstance()).LinkEntity(entityId, rec.id);
    RNLog("spawn requested for " + rec.Describe());
  }

  private cb func OnSpawnAttached(event: ref<EntityLifecycleEvent>) {
    let npc = event.GetEntity() as ScriptedPuppet;
    if !IsDefined(npc) {
      return;
    }
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rec = core.RecordForEntity(npc.GetEntityID());
    if !IsDefined(rec) {
      RNLog("attached: a tagged entity with no record");
      return;
    }

    // Remember the appearance the game picked the first time, so a respawn looks the same.
    if Equals(rec.appearance, n"") {
      rec.appearance = npc.GetCurrentAppearanceName();
    }

    let player = GetPlayer(this.GetGameInstance());
    npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);

    RNLog("attached and hostile: " + rec.Describe());
  }
}
