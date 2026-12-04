module RealNRAGE.Core

public func RNLog(msg: String) -> Void {
  // With CET installed this goes to bin\x64\plugins\cyber_engine_tweaks\gamelog.log (seen in play test 1), not the redscript log.
  ModLog(n"RealNRAGE", msg);
}

// The mod's one save-scoped system. It owns the world state; persistent fields are written into each game save,
// so loading an older save rolls the nemeses back with it.
public class RealNRAGESystem extends ScriptableSystem {
  private persistent let m_records: array<ref<NemesisRecord>>;
  private persistent let m_nextId: Int32;

  // Live links between spawned entities and records. Not saved: rebuilt as nemeses are spawned.
  private let m_liveEntities: array<Uint32>;
  private let m_liveRecordIds: array<Int32>;

  // Entities V hit recently, newest last, so a death or defeat can be put down to V.
  private let m_hitByV: array<Uint32>;

  public static func Get(game: GameInstance) -> ref<RealNRAGESystem> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Core.RealNRAGESystem") as RealNRAGESystem;
  }

  public func OnAttach() -> Void {
    RNLog("system attached, " + ToString(ArraySize(this.m_records)) + " records");
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    RNLog("restored from save (saveVersion " + ToString(saveVersion) + ", gameVersion " + ToString(gameVersion)
      + "): " + ToString(ArraySize(this.m_records)) + " records, next id " + ToString(this.m_nextId));
    this.DumpRecords();
  }

  // ---- records ----

  public func NewRecord(handle: CName, gang: CName, recordID: TweakDBID) -> ref<NemesisRecord> {
    this.m_nextId += 1;
    let rec = new NemesisRecord();
    rec.id = this.m_nextId;
    rec.handle = handle;
    rec.gang = gang;
    rec.recordID = recordID;
    rec.rank = 1;
    rec.hate = 0;
    rec.alive = true;
    rec.createdAt = GameInstance.GetTimeSystem(this.GetGameInstance()).GetGameTimeStamp();
    ArrayPush(this.m_records, rec);
    RNLog("new record " + rec.Describe());
    return rec;
  }

  public func FindRecord(id: Int32) -> ref<NemesisRecord> {
    for rec in this.m_records {
      if rec.id == id {
        return rec;
      }
    }
    return null;
  }

  public func Records() -> array<ref<NemesisRecord>> {
    return this.m_records;
  }

  public func DumpRecords() -> Void {
    RNLog(ToString(ArraySize(this.m_records)) + " records:");
    for rec in this.m_records {
      RNLog("  " + rec.Describe());
    }
  }

  public func ClearRecords() -> Void {
    ArrayClear(this.m_records);
    ArrayClear(this.m_liveEntities);
    ArrayClear(this.m_liveRecordIds);
    RNLog("records cleared");
  }

  // ---- live entities ----

  public func LinkEntity(entityId: EntityID, recordId: Int32) -> Void {
    ArrayPush(this.m_liveEntities, EntityID.GetHash(entityId));
    ArrayPush(this.m_liveRecordIds, recordId);
  }

  public func RecordForEntity(entityId: EntityID) -> ref<NemesisRecord> {
    let hash = EntityID.GetHash(entityId);
    let i = 0;
    while i < ArraySize(this.m_liveEntities) {
      if this.m_liveEntities[i] == hash {
        return this.FindRecord(this.m_liveRecordIds[i]);
      }
      i += 1;
    }
    return null;
  }

  // ---- what V did ----

  public func NoteHitByV(target: EntityID) -> Void {
    let hash = EntityID.GetHash(target);
    if ArrayContains(this.m_hitByV, hash) {
      return;
    }
    ArrayPush(this.m_hitByV, hash);
    if ArraySize(this.m_hitByV) > 64 {
      ArrayErase(this.m_hitByV, 0);
    }
  }

  public func WasHitByV(target: EntityID) -> Bool {
    return ArrayContains(this.m_hitByV, EntityID.GetHash(target));
  }
}
