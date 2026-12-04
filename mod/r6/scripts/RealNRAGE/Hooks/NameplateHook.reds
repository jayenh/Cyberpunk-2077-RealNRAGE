import RealNRAGE.Core.*

// A nemesis's nameplate (shown when V looks at him) carries his name and rank instead of the generic "Tyger Claw".
// One hook per file: if the signature breaks in a game update, delete this file alone.
//
// The nameplate is centred over the head and as wide as its widest line. A long nemesis name makes it wider than
// the health bar, and the bar sits at the left edge (play test 2026-12-04), so for nemeses the bar is centred too.
// The controller is reused for other NPCs, so the bar's own alignment is saved and put back for everyone else.
@addField(NameplateVisualsLogicController)
private let m_rnBarAlign: inkEHorizontalAlign;

@addField(NameplateVisualsLogicController)
private let m_rnBarAlignSaved: Bool;

// The bar shares a row with the level number; centring the bar alone left the level overlapping the name
// (play test 2026-12-04). So the bar's parent row is centred instead.
@addField(NameplateVisualsLogicController)
private let m_rnRow: wref<inkWidget>;

@addField(NameplateVisualsLogicController)
private let m_rnRowAlign: inkEHorizontalAlign;

@addField(NameplateVisualsLogicController)
private let m_rnLayoutLogged: Bool;

// Rank colour (RNRules.RankColor) on the frame around the name, put back for everyone else. If this nameplate has
// no name frame widget, the name text itself takes the colour.
@addField(NameplateVisualsLogicController)
private let m_rnFrameTint: HDRColor;

@addField(NameplateVisualsLogicController)
private let m_rnFrameVisible: Bool;

@addField(NameplateVisualsLogicController)
private let m_rnTextTint: HDRColor;

@addField(NameplateVisualsLogicController)
private let m_rnTintSaved: Bool;

@wrapMethod(NameplateVisualsLogicController)
public final func SetVisualData(puppet: ref<GameObject>, const incomingData: script_ref<NPCNextToTheCrosshair>, opt isNewNpc: Bool) -> Void {
  wrappedMethod(puppet, incomingData, isNewNpc);
  if !this.m_rnBarAlignSaved {
    this.m_rnBarAlign = inkWidgetRef.GetHAlign(this.m_healthbarWidget);
    let bar = inkWidgetRef.Get(this.m_healthbarWidget);
    if IsDefined(bar) {
      this.m_rnRow = bar.GetParentWidget();
      if IsDefined(this.m_rnRow) {
        this.m_rnRowAlign = this.m_rnRow.GetHAlign();
      }
    }
    this.m_rnBarAlignSaved = true;
  }
  let frame = inkWidgetRef.Get(this.m_nameFrame);
  if !this.m_rnTintSaved {
    if IsDefined(frame) {
      this.m_rnFrameTint = frame.GetTintColor();
      this.m_rnFrameVisible = frame.IsVisible();
    }
    this.m_rnTextTint = inkWidgetRef.GetTintColor(this.m_nameTextMain);
    this.m_rnTintSaved = true;
  }
  let rec: ref<NemesisRecord>;
  if IsDefined(puppet) && !puppet.IsPlayer() {
    let core = RealNRAGESystem.Get(puppet.GetGame());
    if IsDefined(core) {
      rec = core.RecordForEntity(puppet.GetEntityID());
    }
  }
  if !IsDefined(rec) || rec.IsSpike() || !rec.alive {
    if IsDefined(frame) {
      frame.SetTintColor(this.m_rnFrameTint);
      frame.SetVisible(this.m_rnFrameVisible);
    }
    inkWidgetRef.SetTintColor(this.m_nameTextMain, this.m_rnTextTint);
    inkWidgetRef.SetHAlign(this.m_healthbarWidget, this.m_rnBarAlign);
    if IsDefined(this.m_rnRow) {
      this.m_rnRow.SetHAlign(this.m_rnRowAlign);
    }
    return;
  }
  inkTextRef.SetText(this.m_nameTextMain, RNNameplate.Text(rec));
  inkWidgetRef.SetVisible(this.m_nameTextMain, true);
  let colour = RNRules.RankColor(rec.rank);
  if IsDefined(frame) {
    frame.SetTintColor(colour);
    frame.SetVisible(true);
  } else {
    inkWidgetRef.SetTintColor(this.m_nameTextMain, colour);
  }
  inkWidgetRef.SetHAlign(this.m_healthbarWidget, this.m_rnBarAlign);
  if IsDefined(this.m_rnRow) {
    this.m_rnRow.SetHAlign(inkEHorizontalAlign.Center);
  } else {
    inkWidgetRef.SetHAlign(this.m_healthbarWidget, inkEHorizontalAlign.Center);
  }
  if !this.m_rnLayoutLogged {
    this.m_rnLayoutLogged = true;
    RNNameplate.LogLayout(inkWidgetRef.Get(this.m_healthbarWidget));
    RNNameplate.LogFrame(frame);
  }
}
