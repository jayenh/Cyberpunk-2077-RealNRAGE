import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// The lead pin borrows the game's bounty-hunt pin, whose tooltip says "Gun for hire / Neutralize the target". On the
// world map ours reads "Lead: <name>" and the rank and faction instead (owner 16:42).
// One hook per file: if the signature breaks in a game update, delete this file alone (the tooltip reverts).
@wrapMethod(WorldMapTooltipController)
public func SetData(const data: script_ref<WorldMapTooltipData>, menu: ref<WorldMapMenuGameController>) -> Void {
  wrappedMethod(data, menu);
  let m = Deref(data).mappin;
  if !IsDefined(m) {
    return;
  }
  let director = NemesisDirector.Get(GetGameInstance());
  if IsDefined(director) && director.IsLeadPin(m.GetNewMappinID()) {
    inkTextRef.SetText(this.m_titleText, director.LeadPinTitle());
    inkTextRef.SetText(this.m_descText, director.LeadPinDetail());
    inkWidgetRef.SetVisible(this.m_descText, true);
  }
}
