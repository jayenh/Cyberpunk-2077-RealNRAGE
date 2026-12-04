module RealNRAGE.Core

// A remembered gang member.
//
// Rules for anything saved (see docs/decisions/D-001-stack-and-persistence.md):
// - every field the save must keep is marked `persistent`, including fields of nested classes;
// - no String fields, and no CNames made at runtime from strings (they may not resolve after a reload):
//   names are indices into the tables in Core/Names.reds.
public class NemesisRecord {
  // Our own id, never reused within a save.
  public persistent let id: Int32;

  // Phase 0 spike records only (a CName literal). Phase 1 records leave it empty and use the name indices.
  public persistent let handle: CName;

  // Indices into the RNNames lists for his gang. nameVersion 0 = the first Phase 1 records ("Nick" Family from the
  // original Tyger Claws lists); 1 = per-faction lists with a given name and a style (RNNames.Format).
  public persistent let nameVersion: Int32;
  public persistent let nickIdx: Int32;
  public persistent let familyIdx: Int32;
  public persistent let givenIdx: Int32;
  public persistent let nameStyle: Int32;
  public persistent let female: Bool;

  // The character record and appearance he was first seen with, so he looks the same every time.
  public persistent let recordID: TweakDBID;
  public persistent let appearance: CName;

  // The gang, as the game's affiliation name (e.g. n"TygerClaws").
  public persistent let gang: CName;

  public persistent let rank: Int32;
  public persistent let hate: Int32;
  public persistent let timesBeatenByV: Int32;
  // Times he "died" at V's hands and came back.
  public persistent let scars: Int32;
  public persistent let alive: Bool;

  // RNState values.
  public persistent let state: Int32;
  // Game time (seconds) when he may come after V again.
  public persistent let returnAt: Float;
  public persistent let createdAt: Float;

  // Phase 0 spike records carry a handle; Phase 1 records leave it empty (old saves load new fields as 0).
  public func IsSpike() -> Bool {
    return NotEquals(this.handle, n"");
  }

  public func Name() -> String {
    if this.IsSpike() {
      return NameToString(this.handle);
    }
    if this.nameVersion == 0 {
      return RNNames.LegacyFull(this.nickIdx, this.familyIdx);
    }
    return RNNames.Format(this.gang, this.female, this.nameStyle, this.givenIdx, this.nickIdx, this.familyIdx);
  }

  public func Nick() -> String {
    if this.IsSpike() {
      return NameToString(this.handle);
    }
    if this.nameVersion == 0 {
      return RNNames.LegacyNick(this.nickIdx);
    }
    return RNNames.Pick(RNNames.Nicks(this.gang), this.nickIdx);
  }

  public func Describe() -> String {
    return "#" + ToString(this.id) + " " + this.Name()
      + " gang=" + NameToString(this.gang)
      + " rank=" + ToString(this.rank) + " (" + RNRules.Title(this.gang, this.rank) + ")"
      + " hate=" + ToString(this.hate)
      + " beaten=" + ToString(this.timesBeatenByV)
      + " scars=" + ToString(this.scars)
      + " state=" + RNState.Label(this.state)
      + " alive=" + ToString(this.alive)
      + " returnAt=" + FloatToString(this.returnAt)
      + " record=" + TDBID.ToStringDEBUG(this.recordID)
      + " appearance=" + NameToString(this.appearance);
  }
}

// Where a nemesis is in the loop. Int32 constants rather than an enum, so saves stay readable if values are added.
public abstract class RNState {
  // Licking his wounds; comes back after returnAt.
  public static func Waiting() -> Int32 { return 0; }
  // Spawned and hunting V right now.
  public static func Hunting() -> Int32 { return 1; }
  // Gone for good.
  public static func Dead() -> Int32 { return 2; }

  public static func Label(s: Int32) -> String {
    switch s {
      case 0: return "waiting";
      case 1: return "hunting";
      case 2: return "dead";
    }
    return "unknown(" + ToString(s) + ")";
  }
}

public abstract class RNNameplate {
  // e.g. "Razorwire" Mori | Enforcer | scarred x1 (the game shows it in capitals)
  public static func Text(rec: ref<NemesisRecord>) -> String {
    let s = rec.Name() + "  |  " + RNRules.Title(rec.gang, rec.rank);
    if rec.scars > 0 {
      s += "  |  scarred x" + ToString(rec.scars);
    }
    return s;
  }

  // Once per session: what the name frame widget is, so the rank colour can be aimed from the log.
  public static func LogFrame(frame: wref<inkWidget>) -> Void {
    if !IsDefined(frame) {
      RNLog("nameplate frame: none (the name text takes the rank colour instead)");
      return;
    }
    let size = frame.GetSize();
    let up = frame.GetParentWidget();
    RNLog("nameplate frame: " + NameToString(frame.GetName()) + " " + NameToString(frame.GetClassName())
      + " size " + FloatToStringPrec(size.X, 0) + "x" + FloatToStringPrec(size.Y, 0)
      + " visible=" + ToString(frame.IsVisible()) + " opacity=" + FloatToStringPrec(frame.GetOpacity(), 2)
      + (IsDefined(up) ? " parent=" + NameToString(up.GetName()) : ""));
  }

  // Once per session: the nameplate widgets around the health bar, so a layout fix can be aimed from the log.
  public static func LogLayout(bar: wref<inkWidget>) -> Void {
    if !IsDefined(bar) {
      RNLog("nameplate layout: no bar widget");
      return;
    }
    let row = bar.GetParentWidget() as inkCompoundWidget;
    let line = "nameplate layout: bar=" + NameToString(bar.GetName());
    if IsDefined(row) {
      line += " row=" + NameToString(row.GetName()) + " [";
      let i = 0;
      while i < row.GetNumChildren() {
        let c = row.GetWidgetByIndex(i);
        line += NameToString(c.GetName()) + (c.IsVisible() ? "" : "(hidden)") + " ";
        i += 1;
      }
      line += "]";
      let up = row.GetParentWidget();
      if IsDefined(up) {
        line += " rowParent=" + NameToString(up.GetName());
      }
    }
    RNLog(line);
  }
}
