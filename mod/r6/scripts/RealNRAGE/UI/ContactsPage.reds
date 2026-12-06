module RealNRAGE.UI
import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// CONTACTS page (Phase 2): the people on V's side and the deals V can make.
//   left:   V's CREW (nemeses who defected) and the PEOPLE V KNOWS (vendors: met, like, fear; informants can be
//           paid for a lead once a game day);
//   middle: LEADS (exposed members; select one to track, again to stop) and DEALS (tribute to a faction for a
//           truce, or paying off one nemesis's grudge, prices in eddies);
//   right:  the latest MESSAGES.
// Actionable rows are selected by pointing at them or with the d-pad / arrow keys, and used by clicking the row or
// with pad A after moving to it. Every payment asks for confirmation first (Cancel selected by default). Fixed layout in the 3840x2160 menu space; every list is capped so it always fits.
public class RNContactsPage extends IScriptable {
  private let m_game: GameInstance;
  private let m_root: ref<inkCanvas>;
  private let m_left: ref<inkVerticalPanel>;
  private let m_middle: ref<inkVerticalPanel>;
  private let m_right: ref<inkVerticalPanel>;
  // The Settings tab has its own single panel; the three contact panels are hidden then.
  private let m_panels: array<ref<inkCanvas>>;
  private let m_settingsPanel: ref<inkCanvas>;
  private let m_settings: ref<inkVerticalPanel>;
  // Actionable rows: 1 track lead, 2 sit-down (tribute), 3 pay off, 4 buy a lead from an informant,
  // 5 give a lead up to their enemy, 6 hand a crew member back to their old gang, 7 pay a hostage's ransom. 2..7 ask to confirm.
  private let m_rows: array<wref<inkCanvas>>;
  private let m_kinds: array<Int32>;
  private let m_ids: array<Int32>;
  private let m_gangs: array<CName>;
  private let m_selected: Int32;
  private let m_pressedRow: Int32;
  // Rows are being moved through with the d-pad / arrow keys (not the pointer). Only then does the game's "select"
  // action use a row from the global input handler: "select" is also the left mouse button (inputUserMappings.xml),
  // so a mouse click anywhere used to pay the selected deal (James, 22:55). Mouse clicks only count on a row itself.
  private let m_padMode: Bool;
  // The payment confirmation (James, 22:55: "a confirmation before any kind of payment is made").
  private let m_confirm: ref<inkCanvas>;
  private let m_confirmText: ref<inkText>;
  private let m_confirmSub: ref<inkText>;
  private let m_confirmButtons: array<ref<RNTab>>;
  // Which button is selected (0 Pay, 1 Cancel) and which row is being paid.
  private let m_confirmChoice: Int32;
  private let m_confirmRow: Int32;

  public static func MaxCrew() -> Int32 { return 6; }
  public static func MaxPeople() -> Int32 { return 7; }
  public static func MaxLeads() -> Int32 { return 4; }
  public static func MaxTributes() -> Int32 { return 2; }
  public static func MaxPayOffs() -> Int32 { return 2; }
  public static func MaxGiveUps() -> Int32 { return 2; }
  public static func MaxTexts() -> Int32 { return 9; }

  public func Build(parent: ref<inkCanvas>, game: GameInstance) -> Void {
    this.m_game = game;
    let root = new inkCanvas();
    root.SetAnchor(inkEAnchor.Fill);
    root.SetVisible(false);
    root.Reparent(parent);
    this.m_root = root;
    let p1 = RNUi.Panel(root, "YOUR PEOPLE", 140.0, 40.0, 1150.0, 1600.0);
    let p2 = RNUi.Panel(root, "LEADS AND DEALS", 1345.0, 40.0, 1150.0, 1600.0);
    let p3 = RNUi.Panel(root, "MESSAGES", 2550.0, 40.0, 1150.0, 1600.0);
    ArrayPush(this.m_panels, p1);
    ArrayPush(this.m_panels, p2);
    ArrayPush(this.m_panels, p3);
    this.m_left = this.Column(p1);
    this.m_middle = this.Column(p2);
    this.m_right = this.Column(p3);
    this.m_settingsPanel = RNUi.Panel(root, "SETTINGS", 1295.0, 40.0, 1250.0, 1600.0);
    this.m_settingsPanel.SetVisible(false);
    this.m_settings = this.Column(this.m_settingsPanel);
    this.m_selected = -1;
    this.BuildConfirm(root);
  }

  // A dark overlay with a framed box: the price, who gets it, V's eddies, and PAY / CANCEL. Hidden until needed.
  private func BuildConfirm(root: ref<inkCanvas>) -> Void {
    let c = new inkCanvas();
    c.SetAnchor(inkEAnchor.Fill);
    c.SetInteractive(true);
    c.SetVisible(false);
    c.Reparent(root);
    this.m_confirm = c;
    // Nearly opaque, with a solid box: see-through, the page behind made it hard to read (James 13:01).
    RNUi.Rect(c, RNUi.Dark(), 0.92);
    let solid = new inkCanvas();
    solid.SetAnchor(inkEAnchor.TopLeft);
    solid.SetMargin(new inkMargin(920.0, 520.0, 0.0, 0.0));
    solid.SetSize(new Vector2(2000.0, 560.0));
    solid.Reparent(c);
    RNUi.Shape(solid, n"button_big2_bg", RNUi.Dark(), 1.0);
    let box = RNUi.Panel(c, "CONFIRM", 920.0, 520.0, 2000.0, 560.0);
    let lines = new inkVerticalPanel();
    lines.SetAnchor(inkEAnchor.TopCenter);
    lines.SetAnchorPoint(new Vector2(0.5, 0.0));
    lines.SetMargin(new inkMargin(0.0, 60.0, 0.0, 0.0));
    lines.SetChildMargin(new inkMargin(0.0, 10.0, 0.0, 10.0));
    lines.Reparent(box);
    let t = RNUi.Text("", 46, n"Semi-Bold", RNUi.White());
    t.SetHorizontalAlignment(textHorizontalAlignment.Center);
    t.SetWrapping(true, 1800.0);
    t.Reparent(lines);
    this.m_confirmText = t;
    let sub = RNUi.Text("", 32, n"Regular", RNUi.Grey());
    sub.SetHorizontalAlignment(textHorizontalAlignment.Center);
    sub.SetWrapping(true, 1800.0);
    sub.Reparent(lines);
    this.m_confirmSub = sub;
    let buttons = new inkHorizontalPanel();
    buttons.SetAnchor(inkEAnchor.BottomCenter);
    buttons.SetAnchorPoint(new Vector2(0.5, 1.0));
    buttons.SetMargin(new inkMargin(0.0, 0.0, 0.0, 60.0));
    buttons.SetChildMargin(new inkMargin(40.0, 0.0, 40.0, 0.0));
    buttons.Reparent(box);
    let pay = RNTab.Create(buttons, n"rn_confirm_0", "Pay", 44, 420.0);
    let cancel = RNTab.Create(buttons, n"rn_confirm_1", "Cancel", 44, 420.0);
    for b in [pay, cancel] {
      b.root.RegisterToCallback(n"OnRelease", this, n"OnConfirmRelease");
      b.root.RegisterToCallback(n"OnHoverOver", this, n"OnConfirmHover");
      ArrayPush(this.m_confirmButtons, b);
    }
  }

  // The SETTINGS tab shows this page with only the settings rows.
  private let m_settingsMode: Bool;

  public func SetSettingsMode(on: Bool) -> Void {
    this.m_settingsMode = on;
    for p in this.m_panels {
      p.SetVisible(!on);
    }
    this.m_settingsPanel.SetVisible(on);
  }

  public func IsConfirming() -> Bool {
    return IsDefined(this.m_confirm) && this.m_confirm.IsVisible();
  }

  private func OpenConfirm(row: Int32) -> Void {
    let director = NemesisDirector.Get(this.m_game);
    let core = RealNRAGESystem.Get(this.m_game);
    let cost = 0;
    let what = "";
    let effect = "";
    let kind = this.m_kinds[row];
    if kind == 5 {
      let rec = core.FindRecord(this.m_ids[row]);
      if !IsDefined(rec) {
        return;
      }
      let to = director.GiveUpTo(rec);
      what = "Give " + rec.Name() + " up to the " + RNRules.FactionName(to) + "?";
      effect = "The " + RNRules.FactionName(to) + " cool toward you; the " + RNRules.FactionName(rec.gang)
        + " find out and hate you more. Half the time " + rec.Nick() + " doesn't survive it. You lose the lead.";
    } else if kind == 6 {
      let rec = core.FindRecord(this.m_ids[row]);
      if !IsDefined(rec) {
        return;
      }
      what = "Hand " + rec.Name() + " over to the " + RNRules.FactionName(rec.formerGang) + "?";
      effect = "Betray them to the gang they left: a big drop in the " + RNRules.FactionName(rec.formerGang)
        + "'s heat. They leave your crew and will hate you for the rest of their life. The gang may simply kill them (about one in four, for good), and if its bottom rank is full they wait in a queue for a place.";
    } else if kind == 7 {
      let rec = core.FindRecord(this.m_ids[row]);
      if !IsDefined(rec) {
        return;
      }
      cost = director.RansomCost(rec);
      what = "Pay the " + RNRules.FactionName(rec.hostageOf) + " " + ToString(cost) + " eddies for " + rec.Name() + "?";
      effect = "They let " + rec.Nick() + " go. Or go and get them yourself: the place is marked on your map.";
    } else if kind == 4 {
      let p = RNStreetSystem.Get(this.m_game).FindPerson(this.m_ids[row]);
      if !IsDefined(p) {
        return;
      }
      cost = RNStreetRules.InformantLeadCost();
      what = "Pay " + p.Name() + " " + ToString(cost) + " eddies for a lead?";
      let wait = director.InformantWaitHours(p);
      effect = wait > 0.0 ? "They have nothing new yet: ask again in about " + FloatToStringPrec(wait, 0) + " h (nothing is paid)."
        : "A ranked member (rank 2 to 4) of the faction that hates you most.";
    } else if this.m_kinds[row] == 2 {
      let gang = this.m_gangs[row];
      cost = director.TributeCost(gang);
      let heat = RNStreetSystem.Get(this.m_game).Heat(gang);
      what = "Pay " + ToString(cost) + " eddies for a sit-down with the " + RNRules.FactionName(gang) + "?";
      effect = "A fixer sets it up: a truce for a day, every grudge cools, and the heat drops to " + ToString(RNHeatRules.SitDownTarget(heat)) + ".";
    } else {
      let rec = core.FindRecord(this.m_ids[row]);
      if !IsDefined(rec) {
        return;
      }
      cost = director.PayOffCost(rec);
      what = "Pay " + rec.Name() + " " + ToString(cost) + " eddies to drop the grudge?";
      effect = RNRules.Title(rec.gang, rec.rank) + RNRules.FactionOf(rec.gang) + ", hatred " + ToString(rec.hate) + ".";
    }
    let player = GetPlayer(this.m_game);
    let have = IsDefined(player) ? GameInstance.GetTransactionSystem(this.m_game).GetItemQuantity(player, MarketSystem.Money()) : 0;
    this.m_confirmText.SetText(what);
    let paid = cost > 0 || kind == 2 || kind == 3 || kind == 4 || kind == 7;
    this.m_confirmSub.SetText(paid ? effect + "  You have " + ToString(have) + " eddies." + (have < cost ? " Not enough." : "") : effect);
    this.m_confirmButtons[0].label.SetText(paid ? "PAY" : "DO IT");
    this.m_confirmRow = row;
    // Cancel is selected to start with, so a stray press never pays.
    this.SelectConfirm(1);
    this.m_confirm.SetVisible(true);
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_onpress");
  }

  private func CloseConfirm() -> Void {
    this.m_confirm.SetVisible(false);
    this.m_confirmRow = -1;
  }

  private func SelectConfirm(i: Int32) -> Void {
    this.m_confirmChoice = i;
    let k = 0;
    while k < ArraySize(this.m_confirmButtons) {
      this.m_confirmButtons[k].Select(k == i);
      k += 1;
    }
  }

  // 0 pays, anything else cancels.
  private func Choose(i: Int32) -> Void {
    if !this.IsConfirming() {
      return;
    }
    let row = this.m_confirmRow;
    this.CloseConfirm();
    if i != 0 || row < 0 || row >= ArraySize(this.m_kinds) {
      GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_close");
      return;
    }
    let director = NemesisDirector.Get(this.m_game);
    let ok = false;
    switch this.m_kinds[row] {
      case 2: ok = director.PayTribute(this.m_gangs[row]); break;
      case 3: ok = director.PayOff(this.m_ids[row]); break;
      case 4: ok = director.BuyLead(this.m_ids[row]); break;
      case 5: ok = director.GiveUp(this.m_ids[row]); break;
      case 6: ok = director.SendBack(this.m_ids[row]); break;
      case 7: ok = director.PayRansom(this.m_ids[row]); break;
    }
    GameInstance.GetAudioSystem(this.m_game).Play(ok ? n"ui_menu_onpress" : n"ui_menu_error");
    this.Fill();
  }

  // Pad / keyboard while the confirmation is open (everything is swallowed): back cancels, left / right picks,
  // select (pad A) uses the picked button. A mouse click only counts on the buttons themselves.
  public func ConfirmInput(evt: ref<inkPointerEvent>) -> Void {
    if evt.IsAction(n"back") {
      this.Choose(1);
      return;
    }
    if evt.IsAction(n"left_button") || evt.IsAction(n"right_button") || evt.IsAction(n"option_switch_prev") || evt.IsAction(n"option_switch_next") {
      this.m_padMode = true;
      this.SelectConfirm(1 - this.m_confirmChoice);
      GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
      return;
    }
    if evt.IsAction(n"select") && this.m_padMode {
      this.Choose(this.m_confirmChoice);
    }
  }

  protected cb func OnConfirmRelease(evt: ref<inkPointerEvent>) -> Bool {
    if !evt.IsAction(n"click") && !evt.IsAction(n"select") {
      return false;
    }
    this.Choose(StringToInt(StrAfterFirst(NameToString(evt.GetCurrentTarget().GetName()), "rn_confirm_")));
    return true;
  }

  protected cb func OnConfirmHover(evt: ref<inkPointerEvent>) -> Bool {
    this.m_padMode = false;
    this.SelectConfirm(StringToInt(StrAfterFirst(NameToString(evt.GetCurrentTarget().GetName()), "rn_confirm_")));
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
    return false;
  }

  private func Column(panel: ref<inkCanvas>) -> ref<inkVerticalPanel> {
    let c = new inkVerticalPanel();
    c.SetAnchor(inkEAnchor.TopLeft);
    c.SetMargin(new inkMargin(40.0, 36.0, 0.0, 0.0));
    c.SetChildMargin(new inkMargin(0.0, 4.0, 0.0, 4.0));
    c.Reparent(panel);
    return c;
  }

  public func SetVisible(on: Bool) -> Void {
    this.m_root.SetVisible(on);
  }

  public func Fill() -> Void {
    this.m_pressedRow = -1;
    this.m_left.RemoveAllChildren();
    this.m_middle.RemoveAllChildren();
    this.m_right.RemoveAllChildren();
    this.m_settings.RemoveAllChildren();
    ArrayClear(this.m_rows);
    ArrayClear(this.m_kinds);
    ArrayClear(this.m_ids);
    ArrayClear(this.m_gangs);
    let core = RealNRAGESystem.Get(this.m_game);
    let street = RNStreetSystem.Get(this.m_game);
    let director = NemesisDirector.Get(this.m_game);
    if !IsDefined(core) || !IsDefined(street) || !IsDefined(director) {
      return;
    }
    if this.m_settingsMode {
      this.FillSettings(core);
    } else {
      this.FillCrew(core);
      this.FillPeople(street);
      this.FillLeads(core);
      this.FillDeals(core, director);
      this.FillTexts(street, core);
    }
    if ArraySize(this.m_rows) == 0 {
      this.m_selected = -1;
    } else {
      this.m_selected = Clamp(this.m_selected, 0, ArraySize(this.m_rows) - 1);
    }
    this.Highlight();
  }

  private func Header(col: ref<inkVerticalPanel>, s: String) -> Void {
    let t = RNUi.Text(s, 34, n"Semi-Bold", RNUi.Red());
    t.SetMargin(new inkMargin(0.0, 18.0, 0.0, 6.0));
    t.Reparent(col);
  }

  private func Plain(col: ref<inkVerticalPanel>, main: String, sub: String, colour: Color) -> Void {
    let box = new inkVerticalPanel();
    box.SetMargin(new inkMargin(20.0, 0.0, 0.0, 6.0));
    box.Reparent(col);
    let a = RNUi.Text(main, 32, n"Medium", colour);
    a.SetWrapping(true, 1040.0);
    a.Reparent(box);
    if NotEquals(sub, "") {
      let b = RNUi.Text(sub, 26, n"Regular", RNUi.Grey());
      b.SetWrapping(true, 1040.0);
      b.Reparent(box);
    }
  }

  // A selectable row (pointer hover selects it; click / select uses it).
  private func Action(col: ref<inkVerticalPanel>, main: String, sub: String, kind: Int32, id: Int32, gang: CName, opt on: Bool) -> Void {
    let i = ArraySize(this.m_rows);
    let row = new inkCanvas();
    row.SetName(StringToName("rn_act_" + ToString(i)));
    row.SetSize(new Vector2(1070.0, 110.0));
    row.SetInteractive(true);
    row.Reparent(col);
    RNUi.Rect(row, RNUi.PanelRed(), 0.0);
    let box = new inkVerticalPanel();
    box.SetAnchor(inkEAnchor.CenterLeft);
    box.SetAnchorPoint(new Vector2(0.0, 0.5));
    box.SetMargin(new inkMargin(20.0, 0.0, 0.0, 0.0));
    box.Reparent(row);
    // A row that is switched on (a tracked lead) shows in the game's highlight colour.
    RNUi.Text(main, 32, n"Medium", on ? RNUi.Cyan() : RNUi.White()).Reparent(box);
    let st = RNUi.Text(sub, 26, n"Regular", on ? RNUi.Cyan() : RNUi.Grey());
    st.SetWrapping(true, 1030.0);
    st.Reparent(box);
    row.RegisterToCallback(n"OnHoverOver", this, n"OnRowHover");
    row.RegisterToCallback(n"OnRelease", this, n"OnRowRelease");
    row.RegisterToCallback(n"OnPress", this, n"OnRowPress");
    ArrayPush(this.m_rows, row);
    ArrayPush(this.m_kinds, kind);
    ArrayPush(this.m_ids, id);
    ArrayPush(this.m_gangs, gang);
  }

  private func FillCrew(core: ref<RealNRAGESystem>) -> Void {
    this.Header(this.m_left, "CREW");
    let n = 0;
    for r in core.Records() {
      if r.Active() && r.crew && n < RNContactsPage.MaxCrew() {
        if r.IsHostage() {
          let core2 = RealNRAGESystem.Get(this.m_game);
          let left = (r.hostageUntil - core2.Now()) / RNRules.Hour();
          this.Plain(this.m_left, r.Name() + ": HELD BY THE " + StrUpper(RNRules.FactionName(r.hostageOf)),
            "Marked on your map. About " + FloatToStringPrec(MaxF(0.0, left), 0) + " h left. Get them out, or pay (see DEALS).", RNUi.Red());
        } else if NotEquals(r.formerGang, n"") {
          this.Action(this.m_left, r.Name(), "Once " + RNRules.Title(r.formerGang, r.rank) + RNWorldPage.Of(r.formerGang)
            + ". Backs V up when a hunter comes. Select to hand them over to the " + RNRules.FactionName(r.formerGang) + " (cools them; betrays " + r.Nick() + ").", 6, r.id, r.formerGang);
        } else {
          this.Plain(this.m_left, r.Name(), "Backs V up when a hunter comes.", RNUi.Rgb(120, 230, 140));
        }
        n += 1;
      }
    }
    if n == 0 {
      this.Plain(this.m_left, "Nobody yet.", "Beat a nemesis and leave them alive: one who fears you more than they hate you may switch sides.", RNUi.Grey());
    }
  }

  private func FillPeople(street: ref<RNStreetSystem>) -> Void {
    this.Header(this.m_left, "PEOPLE YOU KNOW");
    // Informants first, then the best liked.
    let people = street.People();
    let shown: array<Int32>;
    let n = 0;
    while n < RNContactsPage.MaxPeople() {
      let best = -1;
      let i = 0;
      while i < ArraySize(people) {
        if !ArrayContains(shown, i) && (best < 0 || RNContactsPage.Ahead(people[i], people[best])) {
          best = i;
        }
        i += 1;
      }
      if best < 0 {
        break;
      }
      ArrayPush(shown, best);
      let p = people[best];
      let sub = RNStreetSystem.DistrictName(p.district) + "  ·  met " + ToString(p.met) + "x  ·  like " + ToString(p.like)
        + (p.fear > 0 ? "  ·  fear " + ToString(p.fear) : "");
      if p.informant {
        // Leads are bought face to face now (Nemesis/Talk.reds, James 12:35), so this row is just who they are.
        this.Plain(this.m_left, "Informant " + p.Label(), sub, RNUi.Rgb(255, 220, 90));
      } else {
        this.Plain(this.m_left, p.Label(), sub, RNUi.White());
      }
      n += 1;
    }
    if n == 0 {
      this.Plain(this.m_left, "Nobody yet.", "Vendors get to know V. Keep going back and they start passing on what they hear.", RNUi.Grey());
    }
  }

  private static func Ahead(a: ref<RNPerson>, b: ref<RNPerson>) -> Bool {
    if NotEquals(a.informant, b.informant) {
      return a.informant;
    }
    return a.like > b.like;
  }

  private func FillLeads(core: ref<RealNRAGESystem>) -> Void {
    this.Header(this.m_middle, "LEADS");
    let n = 0;
    for r in core.Records() {
      if r.Active() && r.exposed && !r.crew && (NotEquals(r.sentBy, n"") || n < RNContactsPage.MaxLeads()) {
        let director = NemesisDirector.Get(this.m_game);
        let place = director.HideoutText(r);
        // Say plainly where they are and what selecting does (James 14:38: "a hideout in Night City" confused).
        let sub: String;
        if r.tracked && NotEquals(place, "") {
          sub = "At " + place + ". Cyan marker on your map; open the map and the route starts. Select here to stop tracking.";
        } else if r.tracked {
          sub = "Where they hole up isn't known yet, so there's no marker. Select to stop tracking.";
        } else if NotEquals(place, "") {
          sub = "Holes up at " + place + ". Select to mark it on your map.";
        } else {
          sub = (TDBID.IsValid(r.district) ? "Last seen around " + RNStreetSystem.DistrictName(r.district) + ". " : "")
            + "Select to track them and mark where they hole up.";
        }
        if NotEquals(r.sentBy, n"") {
          sub = "The " + RNRules.FactionName(r.sentBy) + " sent you this. They pay " + ToString(r.bounty) + " eddies when you take " + r.Nick() + " down. " + sub;
        }
        this.Action(this.m_middle, (r.tracked ? "TRACKING  " : "") + RNRules.Title(r.gang, r.rank) + " " + r.Name() + RNWorldPage.Of(r.gang), sub, 1, r.id, r.gang, r.tracked);
        n += 1;
      }
    }
    if n == 0 {
      this.Plain(this.m_middle, "No leads.", "Grab a ganger and hold them: some talk. Informants pass on leads too.", RNUi.Grey());
    }
  }

  private func FillDeals(core: ref<RealNRAGESystem>, director: ref<NemesisDirector>) -> Void {
    this.Header(this.m_middle, "DEALS");
    let street = RNStreetSystem.Get(this.m_game);
    // Tribute: the factions that hate V most.
    let used: array<CName>;
    let t = 0;
    while t < RNContactsPage.MaxTributes() {
      let best = n"";
      let bestHate = 0;
      for f in RNRules.NemesisFactions() {
        let h = director.FactionHate(core, f) + street.Heat(f);
        if h > bestHate && !ArrayContains(used, f) {
          best = f;
          bestHate = h;
        }
      }
      if Equals(best, n"") {
        break;
      }
      ArrayPush(used, best);
      let truce = street.HasTruce(best);
      let heat = street.Heat(best);
      this.Action(this.m_middle, "Sit down with the " + RNRules.FactionName(best) + ": " + ToString(director.TributeCost(best)) + " eddies",
        (truce ? "A truce already holds; this extends it. " : "Through a fixer: a day's truce, ") + "grudges cool, heat " + ToString(heat)
        + " drops to " + ToString(RNHeatRules.SitDownTarget(heat)) + (street.HasContract(best) ? ". There is a contract on you." : "."), 2, 0, best);
      t += 1;
    }
    // Pay-offs: the angriest waiting nemeses.
    let picked: array<Int32>;
    let p = 0;
    while p < RNContactsPage.MaxPayOffs() {
      let best: ref<NemesisRecord>;
      for r in core.Records() {
        if r.Active() && !r.crew && !r.IsSpike() && r.hate > 0 && r.state != RNState.Hunting() && !ArrayContains(picked, r.id)
          && (!IsDefined(best) || r.hate > best.hate) {
          best = r;
        }
      }
      if !IsDefined(best) {
        break;
      }
      ArrayPush(picked, best.id);
      this.Action(this.m_middle, "Pay off " + best.Name() + ": " + ToString(director.PayOffCost(best)) + " eddies",
        RNRules.Title(best.gang, best.rank) + RNWorldPage.Of(best.gang) + ", hatred " + ToString(best.hate) + ". Ends the grudge.", 3, best.id, best.gang);
      p += 1;
    }
    // A hostage's ransom.
    let hostage = director.Hostage(core);
    let ransom = 0;
    if IsDefined(hostage) {
      this.Action(this.m_middle, "Ransom " + hostage.Name() + ": " + ToString(director.RansomCost(hostage)) + " eddies",
        "The " + RNRules.FactionName(hostage.hostageOf) + " hold them. Pay, or get them out yourself.", 7, hostage.id, hostage.hostageOf);
      ransom = 1;
    }
    // Leads V could give up to their faction's enemy (never a head).
    let g = 0;
    for r in core.Records() {
      if g < RNContactsPage.MaxGiveUps() && r.Active() && r.exposed && !r.crew && !RNRules.IsBossRank(r.rank) && r.state != RNState.Hunting() {
        let to = director.GiveUpTo(r);
        if NotEquals(to, n"") {
          this.Action(this.m_middle, "Give " + r.Name() + " up to the " + RNRules.FactionName(to),
            "The " + RNRules.FactionName(to) + " cool toward you; the " + RNRules.FactionName(r.gang) + " hate you more.", 5, r.id, r.gang);
          g += 1;
        }
      }
    }
    if t == 0 && p == 0 && ransom == 0 && g == 0 {
      this.Plain(this.m_middle, "Nothing to settle.", "Nobody holds a grudge against V right now.", RNUi.Grey());
    }
  }

  // Settings (Phase 4b): two rows under the messages. A click changes them at once.
  private func FillSettings(core: ref<RealNRAGESystem>) -> Void {
    this.Action(this.m_settings, "Event density: " + core.DensityName(), "How often hunts, street groups and world events turn up. Click to change: normal, low, high.", 8, 0, n"");
    this.Action(this.m_settings, "Fondness: " + (core.RomanceOff() ? "OFF" : "ON"), "Whether people V gets close to can grow fond of V: warm texts and greetings, nothing more. Click to switch.", 10, 0, n"");
    this.Action(this.m_settings, "Gang vehicles: " + (core.VehiclesOn() ? "ON" : "OFF"), "Experimental. Street groups sometimes have a car parked at the kerb. Click to switch.", 11, 0, n"");
    this.Action(this.m_settings, "Text pop-ups: " + (core.PopupsOff() ? "OFF" : "ON"), "Texts always stay in CONTACTS. Click to show or hide the pop-up.", 9, 0, n"");
  }

  private func FillTexts(street: ref<RNStreetSystem>, core: ref<RealNRAGESystem>) -> Void {
    let texts = street.Texts();
    let now = core.Now();
    let i = ArraySize(texts) - 1;
    let n = 0;
    while i >= 0 && n < RNContactsPage.MaxTexts() {
      let t = texts[i];
      let hours = Cast<Int32>((now - t.time) / RNRules.Hour());
      let when = hours < 1 ? "just now" : (hours < 48 ? ToString(hours) + " h ago" : ToString(hours / 24) + " days ago");
      let box = new inkVerticalPanel();
      box.SetMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
      box.Reparent(this.m_right);
      RNUi.Text(StrUpper(street.Sender(t)) + "  ·  " + when, 28, n"Semi-Bold", RNUi.Cyan()).Reparent(box);
      let line = RNUi.Text(street.TextLine(t), 30, n"Regular", RNUi.White());
      line.SetWrapping(true, 1060.0);
      line.Reparent(box);
      n += 1;
      i -= 1;
    }
    if n == 0 {
      this.Plain(this.m_right, "No messages.", "Nemeses, crew and informants get in touch here.", RNUi.Grey());
    }
  }

  private func Highlight() -> Void {
    let i = 0;
    while i < ArraySize(this.m_rows) {
      if IsDefined(this.m_rows[i]) {
        this.m_rows[i].GetWidgetByIndex(0).SetOpacity(i == this.m_selected ? 0.5 : 0.0);
      }
      i += 1;
    }
  }

  // Pad / keyboard: up and down through the selectable rows.
  public func Move(dy: Int32) -> Void {
    if ArraySize(this.m_rows) == 0 {
      return;
    }
    this.m_selected = Clamp(this.m_selected + dy, 0, ArraySize(this.m_rows) - 1);
    this.m_padMode = true;
    this.Highlight();
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
  }

  // The game's "select" from the global input handler: only while moving with the pad / keys (see m_padMode).
  public func PadSelect() -> Bool {
    if !this.m_padMode {
      return false;
    }
    this.UseRow(this.m_selected);
    return true;
  }

  // Tracking toggles at once; payments ask first.
  private func UseRow(i: Int32) -> Void {
    if i < 0 || i >= ArraySize(this.m_rows) {
      return;
    }
    if this.m_kinds[i] >= 2 && this.m_kinds[i] <= 7 {
      this.OpenConfirm(i);
      return;
    }
    if this.m_kinds[i] == 8 || this.m_kinds[i] == 9 || this.m_kinds[i] == 10 || this.m_kinds[i] == 11 {
      let sys = RealNRAGESystem.Get(this.m_game);
      if this.m_kinds[i] == 8 {
        sys.CycleDensity();
      } else if this.m_kinds[i] == 10 {
        sys.ToggleRomance();
      } else if this.m_kinds[i] == 11 {
        sys.ToggleVehicles();
      } else {
        sys.TogglePopups();
      }
      GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_onpress");
      this.Fill();
      return;
    }
    let ok = NemesisDirector.Get(this.m_game).Track(this.m_ids[i]);
    GameInstance.GetAudioSystem(this.m_game).Play(ok ? n"ui_menu_onpress" : n"ui_menu_error");
    this.Fill();
  }

  protected cb func OnRowRelease(evt: ref<inkPointerEvent>) -> Bool {
    // Mouse clicks only: one release arrives as both "click" and "select", and taking both undid a toggle at once
    // (tracking a lead went on and straight off, log 13:01 / 13:02). Pad A comes through PadSelect.
    // Also only on the row the press began on: a row rebuilt under the cursor mid-click never got the press.
    let i = StringToInt(StrAfterFirst(NameToString(evt.GetCurrentTarget().GetName()), "rn_act_"));
    if this.IsConfirming() || !evt.IsAction(n"click") || i != this.m_pressedRow {
      return false;
    }
    this.m_pressedRow = -1;
    this.UseRow(i);
    return true;
  }

  protected cb func OnRowPress(evt: ref<inkPointerEvent>) -> Bool {
    if evt.IsAction(n"click") {
      this.m_pressedRow = StringToInt(StrAfterFirst(NameToString(evt.GetCurrentTarget().GetName()), "rn_act_"));
    }
    return false;
  }

  protected cb func OnRowHover(evt: ref<inkPointerEvent>) -> Bool {
    if this.IsConfirming() {
      return false;
    }
    let i = StringToInt(StrAfterFirst(NameToString(evt.GetCurrentTarget().GetName()), "rn_act_"));
    this.m_selected = i;
    this.m_padMode = false;
    this.Highlight();
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
    return false;
  }
}
