import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// The tracked lead's pin is the game's yellow gig circle with the exclamation mark, drawn cyan so it stands out from
// the game's own gigs and matches the lead's colour on CONTACTS (James, 13:25). The icon's colour comes from a style
// binding; ours drops that binding and sets cyan. World map, minimap and the in-world marker each have their own
// controller. One file: delete it alone if a signature is wrong (the pin then stays yellow).
@addMethod(BaseMappinBaseController)
public func RNTintLeadPin() -> Void {
  let m = this.GetMappin();
  if !IsDefined(m) {
    return;
  }
  let director = NemesisDirector.Get(GetGameInstance());
  if !IsDefined(director) || !director.IsLeadPin(m.GetNewMappinID()) {
    return;
  }
  director.NotePinDrawn(this.GetClassName());
  let mapCtrl = this as BaseWorldMapMappinController;
  if IsDefined(mapCtrl) {
    director.NotePinCtrl(mapCtrl);
  }
  let icon = inkWidgetRef.Get(this.iconWidget);
  if IsDefined(icon) {
    icon.UnbindProperty(n"tintColor");
    icon.SetTintColor(RNPinColor.Cyan());
  }
}

public abstract class RNPinColor {
  public static func Cyan() -> Color { return new Color(Cast<Uint8>(94), Cast<Uint8>(246), Cast<Uint8>(255), Cast<Uint8>(255)); }
}

@wrapMethod(BaseWorldMapMappinController)
protected func UpdateIcon() -> Void {
  wrappedMethod();
  this.RNTintLeadPin();
}

@wrapMethod(BaseMinimapMappinController)
protected func Update() -> Void {
  wrappedMethod();
  this.RNTintLeadPin();
}

@wrapMethod(QuestMappinController)
protected func UpdateIcon() -> Void {
  wrappedMethod();
  this.RNTintLeadPin();
}
