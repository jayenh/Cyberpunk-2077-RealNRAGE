module RealNRAGE.Spikes
import RealNRAGE.Core.*

// Spike A (spawning) and spike B (persistence). See docs/spikes/PHASE0.md.
//
// A: spawn a gang member in front of V with Codeware's DynamicEntitySystem, make him hostile, record his appearance.
// B: the record lives in RealNRAGESystem's persistent fields; save, reload, and RespawnLast() brings back the same man.
//
// Called from the developer CET hotkeys (mod/bin/x64/plugins/cyber_engine_tweaks/mods/RealNRAGE-dev/init.lua).
public class SpawnSpike extends ScriptableSystem {
  // A combat-ready gang record. The default is from Codeware's own example and is known to exist.
  // Phase 0 task: find a Tyger Claws record in CET's Tweak Browser or WolvenKit (search "tyger"),
  // try it with SetRecord() from the CET console, then make it the default here and note it in docs/spikes/PHASE0.md.
  private let m_recordID: TweakDBID;
  private let m_gang: CName;

  public static func Get(game: GameInstance) -> ref<SpawnSpike> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Spikes.SpawnSpike") as SpawnSpike;
  }

  public func OnAttach() -> Void {
    this.m_recordID = t"Character.spr_animals_bouncer1_ranged1_omaha_mb";
    this.m_gang = n"Animals";

    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnSpawnAttached")
      .AddTarget(DynamicEntityTarget.Tag(n"RealNRAGE"));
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
    // One of him at a time: if he is still in the world, don't make a second copy.
    if GameInstance.GetDynamicEntitySystem().IsPopulated(SpawnSpike.RecordTag(rec)) {
      RNLog("respawn: " + NameToString(rec.handle) + " is already in the world");
      return;
    }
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
    this.Spawn(rec);
  }

  // Hotkey: remove every entity this mod spawned.
  public func DespawnAll() -> Void {
    GameInstance.GetDynamicEntitySystem().DeleteTagged(n"RealNRAGE");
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
