module RealNRAGE.Core

// A remembered gang member. Phase 0 keeps only what the persistence spike needs to prove:
// numbers, enums, CNames and TweakDBIDs survive a save and reload inside the game save.
//
// Rules for anything saved (see docs/decisions/D-001-stack-and-persistence.md):
// - every field the save must keep is marked `persistent`, including fields of nested classes;
// - no String fields: persistent String is not supported, so names are CNames or indices into content tables.
public class NemesisRecord {
  // Our own id, never reused within a save.
  public persistent let id: Int32;

  // Handle shown to the player, e.g. n"Chrome-Jaw". Phase 1 replaces this with name-bank indices.
  public persistent let handle: CName;

  // The character record and appearance he was spawned with, so he looks the same every time.
  public persistent let recordID: TweakDBID;
  public persistent let appearance: CName;

  // The gang, as the game's affiliation name (e.g. n"TygerClaws").
  public persistent let gang: CName;

  public persistent let rank: Int32;
  public persistent let hate: Int32;
  public persistent let timesBeatenByV: Int32;
  public persistent let alive: Bool;

  // Game time (seconds) when the record was made, to check that time survives a reload too.
  public persistent let createdAt: Float;

  public func Describe() -> String {
    return "#" + ToString(this.id) + " " + NameToString(this.handle)
      + " gang=" + NameToString(this.gang)
      + " rank=" + ToString(this.rank)
      + " hate=" + ToString(this.hate)
      + " beaten=" + ToString(this.timesBeatenByV)
      + " alive=" + ToString(this.alive)
      + " record=" + TDBID.ToStringDEBUG(this.recordID)
      + " appearance=" + NameToString(this.appearance)
      + " createdAt=" + FloatToString(this.createdAt);
  }
}
