import RealNRAGE.Core.*

// A nemesis's nameplate (shown when V looks at him) carries his name and rank instead of the generic "Tyger Claw".
// One hook per file: if the signature breaks in a game update, delete this file alone.
@wrapMethod(NameplateVisualsLogicController)
public final func SetVisualData(puppet: ref<GameObject>, const incomingData: script_ref<NPCNextToTheCrosshair>, opt isNewNpc: Bool) -> Void {
  wrappedMethod(puppet, incomingData, isNewNpc);
  if !IsDefined(puppet) || puppet.IsPlayer() {
    return;
  }
  let core = RealNRAGESystem.Get(puppet.GetGame());
  if !IsDefined(core) {
    return;
  }
  let rec = core.RecordForEntity(puppet.GetEntityID());
  if !IsDefined(rec) || rec.IsSpike() || !rec.alive {
    return;
  }
  inkTextRef.SetText(this.m_nameTextMain, RNNameplate.Text(rec));
  inkWidgetRef.SetVisible(this.m_nameTextMain, true);
}
