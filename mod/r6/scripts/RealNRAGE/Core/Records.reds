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

  // Standing inside his faction, earned off-screen (feuds won). With hate, decides who steps into an empty seat.
  public persistent let renown: Int32;
  // How he left the hierarchy (RNFate); Alive while he's in it.
  public persistent let fate: Int32;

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

// How a member left his faction's hierarchy. Int32 constants, like RNState.
public abstract class RNFate {
  public static func Alive() -> Int32 { return 0; }
  public static func KilledByV() -> Int32 { return 1; }
  public static func KilledInFeud() -> Int32 { return 2; }
  public static func Arrested() -> Int32 { return 3; }
  public static func DiedOffscreen() -> Int32 { return 4; }

  public static func Label(f: Int32) -> String {
    switch f {
      case 1: return "killed by V";
      case 2: return "killed in a feud";
      case 3: return "arrested by NCPD";
      case 4: return "died off-screen";
    }
    return "alive";
  }
}

// Something that happened off-screen, for the gang screen's news. Saved; no Strings (text is built when shown).
public class RNEvent {
  public persistent let kind: Int32;
  public persistent let time: Float;
  public persistent let gang: CName;
  public persistent let other: CName;
  public persistent let recId: Int32;
  public persistent let otherRecId: Int32;
  public persistent let rank: Int32;
}

// Kinds of RNEvent.
public abstract class RNEventKind {
  // recId (gang) beat otherRecId (other) in a street fight; otherRecId got away.
  public static func FeudWon() -> Int32 { return 1; }
  // recId (gang) killed otherRecId (other).
  public static func FeudKill() -> Int32 { return 2; }
  // NCPD took recId (gang) off the street.
  public static func Arrest() -> Int32 { return 3; }
  // recId stepped up to rank.
  public static func StepUp() -> Int32 { return 4; }
  // recId died, cause unknown.
  public static func Died() -> Int32 { return 5; }
  // recId joined at rank 1 as a new recruit.
  public static func Recruit() -> Int32 { return 6; }
  // V killed recId (gang).
  public static func KilledByV() -> Int32 { return 7; }
  // recId (gang) survived a fight with V and swore revenge (cheated death).
  public static func CheatedDeath() -> Int32 { return 8; }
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

  // A frame of four thin edges, filling the name's wrapper with a little room around the text. Hidden until shown.
  public static func MakeFrame(wrapper: ref<inkCompoundWidget>) -> ref<inkCanvas> {
    if !IsDefined(wrapper) {
      RNLog("nameplate frame: no name wrapper");
      return null;
    }
    let frame = new inkCanvas();
    frame.SetName(n"rn_rank_frame");
    frame.SetMargin(new inkMargin(-14.0, -4.0, -14.0, -4.0));
    frame.SetVisible(false);
    RNNameplate.Edge(frame, inkEAnchor.TopFillHorizontaly);
    RNNameplate.Edge(frame, inkEAnchor.BottomFillHorizontaly);
    RNNameplate.Edge(frame, inkEAnchor.LeftFillVerticaly);
    RNNameplate.Edge(frame, inkEAnchor.RightFillVerticaly);
    frame.Reparent(wrapper);
    return frame;
  }

  private static func Edge(frame: ref<inkCanvas>, anchor: inkEAnchor) -> Void {
    let e = new inkRectangle();
    e.SetAnchor(anchor);
    e.SetSize(new Vector2(3.0, 3.0));
    e.Reparent(frame);
  }

  public static func ShowFrame(frame: wref<inkCanvas>, colour: Color) -> Void {
    if !IsDefined(frame) {
      return;
    }
    let i = 0;
    while i < frame.GetNumChildren() {
      frame.GetWidgetByIndex(i).SetTintColor(colour);
      i += 1;
    }
    frame.SetVisible(true);
  }

  public static func LogFrame(frame: wref<inkCanvas>) -> Void {
    if !IsDefined(frame) {
      RNLog("nameplate frame: not made");
      return;
    }
    let size = frame.GetSize();
    RNLog("nameplate frame: made, size " + FloatToStringPrec(size.X, 0) + "x" + FloatToStringPrec(size.Y, 0)
      + " visible=" + ToString(frame.IsVisible()));
  }

  private static func Describe(w: wref<inkWidget>) -> String {
    let m = w.GetMargin();
    let size = w.GetSize();
    return NameToString(w.GetName()) + "(" + NameToString(w.GetClassName()) + " " + FloatToStringPrec(size.X, 0) + "x"
      + FloatToStringPrec(size.Y, 0) + " margin " + FloatToStringPrec(m.left, 0) + "," + FloatToStringPrec(m.top, 0) + ","
      + FloatToStringPrec(m.right, 0) + "," + FloatToStringPrec(m.bottom, 0) + " h=" + ToString(EnumInt(w.GetHAlign()))
      + " v=" + ToString(EnumInt(w.GetVAlign())) + " anchor=" + ToString(EnumInt(w.GetAnchor()))
      + (w.IsVisible() ? "" : " hidden") + ")";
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
        line += RNNameplate.Describe(c) + " ";
        i += 1;
      }
      line += "]";
      let up = row.GetParentWidget();
      line += " row is " + RNNameplate.Describe(row);
      if IsDefined(up) {
        line += " rowParent=" + RNNameplate.Describe(up);
      }
      let barBox = bar as inkCompoundWidget;
      if IsDefined(barBox) {
        line += " bar children [";
        let j = 0;
        while j < barBox.GetNumChildren() {
          line += RNNameplate.Describe(barBox.GetWidgetByIndex(j)) + " ";
          j += 1;
        }
        line += "]";
      }
    }
    RNLog(line);
  }
}
