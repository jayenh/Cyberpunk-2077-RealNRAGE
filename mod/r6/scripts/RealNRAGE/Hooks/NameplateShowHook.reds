import RealNRAGE.Core.*

// Gang members' nameplates only show the name after a scan (their UiNameplate record is "AfterScan").
// A nemesis's name always shows, the moment V looks at him. One hook per file: delete alone if it breaks.
@wrapMethod(NpcNameplateGameController)
protected cb func OnScreenProjectionUpdate(projections: ref<gameuiScreenProjectionsData>) -> Bool {
  let r = wrappedMethod(projections);
  let target = this.m_bufferedGameObject;
  if !IsDefined(target) || target.IsPlayer() {
    return r;
  }
  let core = RealNRAGESystem.Get(target.GetGame());
  if !IsDefined(core) {
    return r;
  }
  let rec = core.RecordForEntity(target.GetEntityID());
  if IsDefined(rec) && !rec.IsSpike() && rec.alive {
    inkWidgetRef.SetVisible(this.m_displayName, true);
    if core.FirstTime(EntityID.GetHash(target.GetEntityID())) {
      RNLog("nameplate shown for " + rec.Name());
    }
  }
  return r;
}
