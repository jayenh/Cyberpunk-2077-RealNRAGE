import RealNRAGE.Core.*
import RealNRAGE.UI.*
import Codeware.UI.*

// A GANGS button on the game's main menu screen (Cyberware, Inventory, Map, Character, Journal), beside Journal,
// opening the gang hierarchy screen (UI/GangScreen.reds). One hook per file: delete this file alone if it breaks.
@addField(MenuHubLogicController)
private let m_rnGangsButton: ref<HubLinkButton>;

@addField(MenuHubLogicController)
private let m_rnGangScreen: ref<RNGangScreen>;

@wrapMethod(MenuHubLogicController)
protected cb func OnInitialize() -> Bool {
  let r = wrappedMethod();
  let journal = inkWidgetRef.Get(this.m_btnJournal);
  if !IsDefined(journal) {
    RNLog("hub menu: no Journal button found");
    return r;
  }
  let row = journal.GetParentWidget() as inkCompoundWidget;
  let root = this.GetRootCompoundWidget();
  RNLog("hub menu: Journal " + NameToString(journal.GetName()) + " " + NameToString(journal.GetClassName())
    + " size " + FloatToStringPrec(journal.GetWidth(), 0) + "x" + FloatToStringPrec(journal.GetHeight(), 0)
    + (IsDefined(row) ? ", row " + NameToString(row.GetName()) + " " + NameToString(row.GetClassName())
      + " with " + ToString(row.GetNumChildren()) + " children" : ", no row"));
  let button = HubLinkButton.Create();
  button.SetName(n"rn_gangs");
  button.SetText("GANGS");
  button.SetIcon(n"ico_journal");
  button.GetRootWidget().SetSize(journal.GetSize());
  if IsDefined(row) {
    button.Reparent(row);
    // Six buttons don't fit the row at full size: scale the whole row down so they sit together like the game's own.
    row.SetScale(new Vector2(0.84, 0.84));
  } else {
    button.Reparent(root);
  }
  button.RegisterToCallback(n"OnBtnClick", this, n"OnRNGangsClick");
  this.m_rnGangsButton = button;

  let screen = new RNGangScreen();
  screen.Build(root, GetGameInstance());
  this.m_rnGangScreen = screen;
  return r;
}

@addMethod(MenuHubLogicController)
protected cb func OnRNGangsClick(widget: wref<inkWidget>) -> Bool {
  if IsDefined(this.m_rnGangScreen) {
    this.m_rnGangScreen.Open();
  }
  return true;
}

@addMethod(MenuHubLogicController)
public func RNGangScreenOpen() -> Bool {
  return IsDefined(this.m_rnGangScreen) && this.m_rnGangScreen.IsOpen();
}

@addMethod(MenuHubLogicController)
public func RNCloseGangScreen() -> Void {
  if IsDefined(this.m_rnGangScreen) {
    this.m_rnGangScreen.Close();
  }
}
