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

// Rank colour (RNRules.RankColor): a thin frame we add inside the name's wrapper (name_wrapper, an inkFlex, so the
// frame fills the area around the name). Tinting the wrapper itself did nothing (play test 2026-12-04). The frame is
// hidden for everyone who isn't a nemesis.
@addField(NameplateVisualsLogicController)
private let m_rnFrame: wref<inkCanvas>;

@addField(NameplateVisualsLogicController)
private let m_rnFrameTried: Bool;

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
  if !this.m_rnFrameTried {
    this.m_rnFrameTried = true;
    this.m_rnFrame = RNNameplate.MakeFrame(inkWidgetRef.Get(this.m_nameFrame) as inkCompoundWidget);
  }
  let rec: ref<NemesisRecord>;
  if IsDefined(puppet) && !puppet.IsPlayer() {
    let core = RealNRAGESystem.Get(puppet.GetGame());
    if IsDefined(core) {
      rec = core.RecordForEntity(puppet.GetEntityID());
    }
  }
  if !IsDefined(rec) || rec.IsSpike() || !rec.alive {
    if IsDefined(this.m_rnFrame) {
      this.m_rnFrame.SetVisible(false);
    }
    inkWidgetRef.SetHAlign(this.m_healthbarWidget, this.m_rnBarAlign);
    if IsDefined(this.m_rnRow) {
      this.m_rnRow.SetHAlign(this.m_rnRowAlign);
    }
    return;
  }
  inkTextRef.SetText(this.m_nameTextMain, RNNameplate.Text(rec));
  inkWidgetRef.SetVisible(this.m_nameTextMain, true);
  RNNameplate.ShowFrame(this.m_rnFrame, RNRules.RankColor(rec.rank));
  inkWidgetRef.SetHAlign(this.m_healthbarWidget, this.m_rnBarAlign);
  if IsDefined(this.m_rnRow) {
    this.m_rnRow.SetHAlign(inkEHorizontalAlign.Center);
  } else {
    inkWidgetRef.SetHAlign(this.m_healthbarWidget, inkEHorizontalAlign.Center);
  }
  if !this.m_rnLayoutLogged {
    this.m_rnLayoutLogged = true;
    RNNameplate.LogLayout(inkWidgetRef.Get(this.m_healthbarWidget));
    RNNameplate.LogFrame(this.m_rnFrame);
  }
}
