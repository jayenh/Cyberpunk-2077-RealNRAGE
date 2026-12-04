module RealNRAGE.UI
import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// CONTACTS page (Phase 2): the people on V's side and the deals V can make.
//   left:   V's CREW (nemeses who defected) and the PEOPLE V KNOWS (vendors: met, like, fear, informants);
//   middle: LEADS (exposed members; select one to track, again to stop) and DEALS (tribute to a faction for a
//           truce, or paying off one nemesis's grudge, prices in eddies);
//   right:  the latest MESSAGES.
// Actionable rows are selected by pointing at them or with the d-pad / arrow keys and used with click or select
// (MenuScreen.HandleInput). Fixed layout in the 3840x2160 menu space; every list is capped so it always fits.
public class RNContactsPage extends IScriptable {
  private let m_game: GameInstance;
  private let m_root: ref<inkCanvas>;
  private let m_left: ref<inkVerticalPanel>;
  private let m_middle: ref<inkVerticalPanel>;
  private let m_right: ref<inkVerticalPanel>;
  // Actionable rows: 1 track lead, 2 tribute, 3 pay off.
  private let m_rows: array<wref<inkCanvas>>;
  private let m_kinds: array<Int32>;
  private let m_ids: array<Int32>;
  private let m_gangs: array<CName>;
  private let m_selected: Int32;
  private let m_hovering: Bool;

  public static func MaxCrew() -> Int32 { return 6; }
  public static func MaxPeople() -> Int32 { return 8; }
  public static func MaxLeads() -> Int32 { return 8; }
  public static func MaxTributes() -> Int32 { return 4; }
  public static func MaxPayOffs() -> Int32 { return 4; }
  public static func MaxTexts() -> Int32 { return 9; }

  public func Build(parent: ref<inkCanvas>, game: GameInstance) -> Void {
    this.m_game = game;
    let root = new inkCanvas();
    root.SetAnchor(inkEAnchor.Fill);
    root.SetVisible(false);
    root.Reparent(parent);
    this.m_root = root;
    this.m_left = this.Column(RNUi.Panel(root, "YOUR PEOPLE", 140.0, 40.0, 1150.0, 1600.0));
    this.m_middle = this.Column(RNUi.Panel(root, "LEADS AND DEALS", 1345.0, 40.0, 1150.0, 1600.0));
    this.m_right = this.Column(RNUi.Panel(root, "MESSAGES", 2550.0, 40.0, 1150.0, 1600.0));
    this.m_selected = -1;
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
    this.m_left.RemoveAllChildren();
    this.m_middle.RemoveAllChildren();
    this.m_right.RemoveAllChildren();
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
    this.FillCrew(core);
    this.FillPeople(street);
    this.FillLeads(core);
    this.FillDeals(core, director);
    this.FillTexts(street, core);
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
  private func Action(col: ref<inkVerticalPanel>, main: String, sub: String, kind: Int32, id: Int32, gang: CName) -> Void {
    let i = ArraySize(this.m_rows);
    let row = new inkCanvas();
    row.SetName(StringToName("rn_act_" + ToString(i)));
    row.SetSize(new Vector2(1070.0, 84.0));
    row.SetInteractive(true);
    row.Reparent(col);
    RNUi.Rect(row, RNUi.PanelRed(), 0.0);
    let box = new inkVerticalPanel();
    box.SetAnchor(inkEAnchor.CenterLeft);
    box.SetAnchorPoint(new Vector2(0.0, 0.5));
    box.SetMargin(new inkMargin(20.0, 0.0, 0.0, 0.0));
    box.Reparent(row);
    RNUi.Text(main, 32, n"Medium", RNUi.White()).Reparent(box);
    RNUi.Text(sub, 26, n"Regular", RNUi.Grey()).Reparent(box);
    row.RegisterToCallback(n"OnHoverOver", this, n"OnRowHover");
    row.RegisterToCallback(n"OnHoverOut", this, n"OnRowOut");
    ArrayPush(this.m_rows, row);
    ArrayPush(this.m_kinds, kind);
    ArrayPush(this.m_ids, id);
    ArrayPush(this.m_gangs, gang);
  }

  private func FillCrew(core: ref<RealNRAGESystem>) -> Void {
    this.Header(this.m_left, "CREW");
    let n = 0;
    for r in core.Records() {
      if r.alive && r.crew && n < RNContactsPage.MaxCrew() {
        this.Plain(this.m_left, r.Name(), "Once " + RNRules.Title(r.formerGang, r.rank) + RNWorldPage.Of(r.formerGang)
          + ". Backs V up when a hunter comes.", RNUi.Rgb(120, 230, 140));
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
      this.Plain(this.m_left, p.Name() + (p.informant ? "  (informant)" : ""), sub, p.informant ? RNUi.Rgb(255, 220, 90) : RNUi.White());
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
      if r.alive && r.exposed && !r.crew && n < RNContactsPage.MaxLeads() {
        let where = TDBID.IsValid(r.district) ? "Around " + RNStreetSystem.DistrictName(r.district) + ". " : "";
        let sub = r.tracked ? where + "TRACKING: they turn up near you, marked on the map. Select to stop." : where + "Select to track them down.";
        this.Action(this.m_middle, RNRules.Title(r.gang, r.rank) + " " + r.Name() + RNWorldPage.Of(r.gang), sub, 1, r.id, r.gang);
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
        let h = director.FactionHate(core, f);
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
      this.Action(this.m_middle, "Pay tribute to the " + RNRules.FactionName(best) + ": " + ToString(director.TributeCost(best)) + " eddies",
        truce ? "A truce already holds. Paying again extends it and cools every grudge further." : "A truce for a day, and every grudge in the faction cools.", 2, 0, best);
      t += 1;
    }
    // Pay-offs: the angriest waiting nemeses.
    let picked: array<Int32>;
    let p = 0;
    while p < RNContactsPage.MaxPayOffs() {
      let best: ref<NemesisRecord>;
      for r in core.Records() {
        if r.alive && !r.crew && !r.IsSpike() && r.hate > 0 && r.state != RNState.Hunting() && !ArrayContains(picked, r.id)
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
    if t == 0 && p == 0 {
      this.Plain(this.m_middle, "Nothing to settle.", "Nobody holds a grudge against V right now.", RNUi.Grey());
    }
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
    this.m_hovering = false;
    this.Highlight();
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
  }

  // Click (only while pointing at a row) or select: use the selected row. True if something was used.
  public func Use(byClick: Bool) -> Bool {
    if byClick && !this.m_hovering {
      return false;
    }
    if this.m_selected < 0 || this.m_selected >= ArraySize(this.m_rows) {
      return false;
    }
    let director = NemesisDirector.Get(this.m_game);
    let ok = false;
    switch this.m_kinds[this.m_selected] {
      case 1:
        ok = director.Track(this.m_ids[this.m_selected]);
        break;
      case 2:
        ok = director.PayTribute(this.m_gangs[this.m_selected]);
        break;
      case 3:
        ok = director.PayOff(this.m_ids[this.m_selected]);
        break;
    }
    GameInstance.GetAudioSystem(this.m_game).Play(ok ? n"ui_menu_onpress" : n"ui_menu_error");
    this.Fill();
    return true;
  }

  protected cb func OnRowHover(evt: ref<inkPointerEvent>) -> Bool {
    let i = StringToInt(StrAfterFirst(NameToString(evt.GetCurrentTarget().GetName()), "rn_act_"));
    this.m_selected = i;
    this.m_hovering = true;
    this.Highlight();
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
    return false;
  }

  protected cb func OnRowOut(evt: ref<inkPointerEvent>) -> Bool {
    this.m_hovering = false;
    return false;
  }
}
