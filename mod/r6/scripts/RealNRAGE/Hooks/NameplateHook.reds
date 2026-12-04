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

@wrapMethod(NameplateVisualsLogicController)
public final func SetVisualData(puppet: ref<GameObject>, const incomingData: script_ref<NPCNextToTheCrosshair>, opt isNewNpc: Bool) -> Void {
  wrappedMethod(puppet, incomingData, isNewNpc);
  if !this.m_rnBarAlignSaved {
    this.m_rnBarAlign = inkWidgetRef.GetHAlign(this.m_healthbarWidget);
    this.m_rnBarAlignSaved = true;
  }
  let rec: ref<NemesisRecord>;
  if IsDefined(puppet) && !puppet.IsPlayer() {
    let core = RealNRAGESystem.Get(puppet.GetGame());
    if IsDefined(core) {
      rec = core.RecordForEntity(puppet.GetEntityID());
    }
  }
  if !IsDefined(rec) || rec.IsSpike() || !rec.alive {
    inkWidgetRef.SetHAlign(this.m_healthbarWidget, this.m_rnBarAlign);
    return;
  }
  inkTextRef.SetText(this.m_nameTextMain, RNNameplate.Text(rec));
  inkWidgetRef.SetVisible(this.m_nameTextMain, true);
  inkWidgetRef.SetHAlign(this.m_healthbarWidget, inkEHorizontalAlign.Center);
}
