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

  // Phase 2. Fear of V (0..100), next to hate: beatings, interrogation and V's reputation raise it.
  public persistent let fear: Int32;
  // V has a lead on him (from an interrogation or an informant): his dossier says where he is, and V can track him.
  public persistent let exposed: Bool;
  // V chose to track him: he waits at a pinned spot for V to come and get him.
  public persistent let tracked: Bool;
  // Times V left him alive when he was down and helpless.
  public persistent let spared: Int32;
  // He left his faction to work for V (fate JoinedV). Crew members back V up when a hunter comes.
  public persistent let crew: Bool;
  // The district V last met him in (a District record), for reputation and dossiers. Empty if never met.
  public persistent let district: TweakDBID;
  // His faction before he joined V's crew (gang is then RNRules.CrewGang()). Names come from this faction's lists.
  public persistent let formerGang: CName;

  // The faction whose name lists and titles he uses: his old one once he is in V's crew.
  public func NameGang() -> CName {
    return this.crew && NotEquals(this.formerGang, n"") ? this.formerGang : this.gang;
  }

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
    return RNNames.Format(this.NameGang(), this.female, this.nameStyle, this.givenIdx, this.nickIdx, this.familyIdx);
  }

  public func Nick() -> String {
    if this.IsSpike() {
      return NameToString(this.handle);
    }
    if this.nameVersion == 0 {
      return RNNames.LegacyNick(this.nickIdx);
    }
    return RNNames.Pick(RNNames.Nicks(this.NameGang()), this.nickIdx);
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
      + " appearance=" + NameToString(this.appearance)
      + " fear=" + ToString(this.fear)
      + (this.exposed ? " exposed" : "") + (this.tracked ? " tracked" : "") + (this.crew ? " crew" : "");
  }
}

// How a member left his faction's hierarchy. Int32 constants, like RNState.
public abstract class RNFate {
  public static func Alive() -> Int32 { return 0; }
  public static func KilledByV() -> Int32 { return 1; }
  public static func KilledInFeud() -> Int32 { return 2; }
  public static func Arrested() -> Int32 { return 3; }
  public static func DiedOffscreen() -> Int32 { return 4; }
  public static func JoinedV() -> Int32 { return 5; }

  public static func Label(f: Int32) -> String {
    switch f {
      case 1: return "killed by V";
      case 2: return "killed in a feud";
      case 3: return "arrested by NCPD";
      case 4: return "died off-screen";
      case 5: return "joined V's crew";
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
  // Extra detail for some kinds (see RNEventKind). 0 in saves from before it existed.
  public persistent let detail: Int32;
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
  // Phase 2. recId (gang) talked under interrogation and gave up otherRecId.
  public static func Interrogated() -> Int32 { return 9; }
  // recId left gang to work for V.
  public static func JoinedCrew() -> Int32 { return 10; }
  // V paid gang tribute; a truce holds for a while.
  public static func Truce() -> Int32 { return 11; }
  // V paid off recId's grudge.
  public static func PaidOff() -> Int32 { return 12; }
  // An informant warned V about recId (gang) or gave up a lead on him.
  public static func Tip() -> Int32 { return 13; }
  // V's crew member recId fought beside V against otherRecId.
  public static func CrewFought() -> Int32 { return 14; }
  // Every on-screen message goes into the WORLD feed too (James, 00:08). Hidden survivals stay hidden.
  // recId (gang) survived V's first fight and holds a grudge.
  public static func Swore() -> Int32 { return 15; }
  // V beat recId (gang) and left him alive; detail 1 if he climbed a rank since.
  public static func BeatenByV() -> Int32 { return 16; }
  // V tracks recId, who comes out at heat stage rank.
  public static func Tracked() -> Int32 { return 17; }
  // A tracked lead, recId, surfaced near V and is on the map.
  public static func LeadSurfaced() -> Int32 { return 18; }
  // recId (gang) was seen out in the world.
  public static func Sighting() -> Int32 { return 19; }
  // Interrogation that gave nothing: otherRecId the one questioned (0 for a plain ganger), rank the rank they
  // protected; detail 1 won't talk, 2 knows nothing new, 3 won't give up the head.
  public static func NoTalk() -> Int32 { return 20; }
  // A text message to V: recId about whom, otherRecId the person who sent it, rank the text's variant,
  // detail its RNTextKind.
  public static func Message() -> Int32 { return 21; }
  // recId (gang) came hunting V; detail 1 if it was the reveal of a hidden survival.
  public static func Hunting() -> Int32 { return 22; }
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
