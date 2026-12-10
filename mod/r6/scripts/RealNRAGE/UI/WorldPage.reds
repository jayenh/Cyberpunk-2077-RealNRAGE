module RealNRAGE.UI
import RealNRAGE.Core.*
import RealNRAGE.Nemesis.*

// WORLD page: the feed of what happened in Night City's factions while V wasn't looking (feuds, arrests, deaths,
// step-ups, V's own kills), newest first, a page at a time, filtered by the faction tabs (ALL, or one faction).
// On the right, every faction's standing; clicking one filters the feed to it.
public class RNWorldPage extends IScriptable {
  private let m_game: GameInstance;
  private let m_screen: wref<RNMenuScreen>;
  private let m_root: ref<inkCanvas>;
  private let m_feed: ref<inkVerticalPanel>;
  private let m_standings: ref<inkVerticalPanel>;
  private let m_pageText: ref<inkText>;
  private let m_newer: ref<RNTab>;
  private let m_older: ref<RNTab>;
  private let m_gang: CName;
  private let m_pageIndex: Int32;
  private let m_pageCount: Int32;
  private let m_rows: array<wref<inkWidget>>;
  private let m_gangs: array<CName>;
  // The FALLEN tab: V's dead (or presumed dead) enemies and their stories, instead of the feed.
  private let m_fallen: Bool;

  public static func PerPage() -> Int32 { return 15; }

  public func Build(parent: ref<inkCanvas>, game: GameInstance, screen: ref<RNMenuScreen>) -> Void {
    this.m_game = game;
    this.m_screen = screen;
    this.m_gangs = RNRules.NemesisFactions();
    let root = new inkCanvas();
    root.SetAnchor(inkEAnchor.Fill);
    root.SetVisible(false);
    root.Reparent(parent);
    this.m_root = root;

    let feedPanel = RNUi.Panel(root, "ON THE STREETS", 140.0, 40.0, 2600.0, 1600.0);
    let feed = new inkVerticalPanel();
    feed.SetAnchor(inkEAnchor.TopLeft);
    feed.SetMargin(new inkMargin(50.0, 40.0, 0.0, 0.0));
    feed.SetChildMargin(new inkMargin(0.0, 4.0, 0.0, 4.0));
    feed.Reparent(feedPanel);
    this.m_feed = feed;

    let pager = new inkHorizontalPanel();
    pager.SetAnchor(inkEAnchor.BottomCenter);
    pager.SetAnchorPoint(new Vector2(0.5, 1.0));
    pager.SetMargin(new inkMargin(0.0, 0.0, 0.0, 30.0));
    pager.SetChildMargin(new inkMargin(20.0, 0.0, 20.0, 0.0));
    pager.Reparent(feedPanel);
    this.m_newer = this.Listen(RNTab.Create(pager, n"rn_newer", "< Newer", 34, 260.0));
    let pageText = RNUi.Text("", 32, n"Medium", RNUi.Grey());
    pageText.SetVAlign(inkEVerticalAlign.Center);
    pageText.Reparent(pager);
    this.m_pageText = pageText;
    this.m_older = this.Listen(RNTab.Create(pager, n"rn_older", "Older >", 34, 260.0));

    let standPanel = RNUi.Panel(root, "STANDINGS", 2820.0, 40.0, 880.0, 1600.0);
    let stand = new inkVerticalPanel();
    stand.SetAnchor(inkEAnchor.TopLeft);
    stand.SetMargin(new inkMargin(30.0, 30.0, 0.0, 0.0));
    stand.Reparent(standPanel);
    this.m_standings = stand;
  }

  private func Listen(t: ref<RNTab>) -> ref<RNTab> {
    t.root.RegisterToCallback(n"OnRelease", this, n"OnPagerRelease");
    t.root.RegisterToCallback(n"OnHoverOver", this, n"OnPagerHover");
    t.root.RegisterToCallback(n"OnHoverOut", this, n"OnPagerOut");
    return t;
  }

  public func SetVisible(on: Bool) -> Void {
    this.m_root.SetVisible(on);
  }

  // gang n"" = every faction.
  public func Fill(gang: CName) -> Void {
    if NotEquals(gang, this.m_gang) || this.m_fallen {
      this.m_pageIndex = 0;
    }
    this.m_fallen = false;
    this.m_gang = gang;
    this.FillFeed();
    this.FillStandings();
  }

  // The FALLEN tab (owner, 05:01): everyone V has put down for good, or thinks so, with how it went.
  public func FillFallen() -> Void {
    if !this.m_fallen {
      this.m_pageIndex = 0;
    }
    this.m_fallen = true;
    this.m_gang = n"";
    this.FillFeed();
    this.FillStandings();
  }

  public static func FallenPerPage() -> Int32 { return 8; }

  private func FillFallenList(core: ref<RealNRAGESystem>) -> Void {
    let fallen: array<ref<NemesisRecord>>;
    let records = core.Records();
    let i = ArraySize(records) - 1;
    while i >= 0 {
      if RNStoryText.IsFallenEnemy(records[i]) {
        ArrayPush(fallen, records[i]);
      }
      i -= 1;
    }
    let total = ArraySize(fallen);
    let per = RNWorldPage.FallenPerPage();
    this.m_pageCount = Max(1, (total + per - 1) / per);
    this.m_pageIndex = Clamp(this.m_pageIndex, 0, this.m_pageCount - 1);
    this.m_pageText.SetText("PAGE " + ToString(this.m_pageIndex + 1) + " / " + ToString(this.m_pageCount));
    this.m_newer.root.SetVisible(this.m_pageIndex > 0);
    this.m_older.root.SetVisible(this.m_pageIndex < this.m_pageCount - 1);
    if total == 0 {
      RNUi.Text("No fallen enemies yet. Everyone V has a story with is still out there.", 34, n"Regular", RNUi.Grey()).Reparent(this.m_feed);
      return;
    }
    let n = this.m_pageIndex * per;
    let last = Min(total, n + per);
    while n < last {
      let r = fallen[n];
      let row = new inkHorizontalPanel();
      row.SetSize(new Vector2(2500.0, 160.0));
      row.Reparent(this.m_feed);
      let label = r.presumedDead ? "PRESUMED DEAD" : (r.fate == RNFate.KilledByV() ? "KILLED BY V" : StrUpper(RNFate.Label(r.fate)));
      RNWorldPage.Cell(row, RNUi.Text(label, 28, n"Semi-Bold", r.presumedDead ? RNUi.Rgb(190, 90, 255) : RNUi.Cyan()), 470.0);
      let lines = new inkVerticalPanel();
      lines.SetVAlign(inkEVerticalAlign.Center);
      lines.Reparent(row);
      RNUi.Text(r.Known() + "  ·  " + RNRules.Title(r.gang, r.rank) + RNWorldPage.Of(r.gang), 32, n"Medium", RNUi.White()).Reparent(lines);
      let t = RNUi.Text(RNStoryText.Summary(core, r, 4), 26, n"Regular", RNUi.Grey());
      t.SetWrapping(true, 1980.0);
      t.Reparent(lines);
      n += 1;
    }
  }

  private func Matches(e: ref<RNEvent>) -> Bool {
    return Equals(this.m_gang, n"") || Equals(e.gang, this.m_gang) || Equals(e.other, this.m_gang);
  }

  private func FillFeed() -> Void {
    this.m_feed.RemoveAllChildren();
    let core = RealNRAGESystem.Get(this.m_game);
    if !IsDefined(core) {
      return;
    }
    if this.m_fallen {
      this.FillFallenList(core);
      return;
    }
    let lines: array<ref<RNEvent>>;
    let events = core.Events();
    let i = ArraySize(events) - 1;
    while i >= 0 {
      if this.Matches(events[i]) && NotEquals(RNWorldPage.EventText(core, events[i]), "") {
        ArrayPush(lines, events[i]);
      }
      i -= 1;
    }
    let total = ArraySize(lines);
    this.m_pageCount = Max(1, (total + RNWorldPage.PerPage() - 1) / RNWorldPage.PerPage());
    this.m_pageIndex = Clamp(this.m_pageIndex, 0, this.m_pageCount - 1);
    this.m_pageText.SetText("PAGE " + ToString(this.m_pageIndex + 1) + " / " + ToString(this.m_pageCount));
    this.m_newer.root.SetVisible(this.m_pageIndex > 0);
    this.m_older.root.SetVisible(this.m_pageIndex < this.m_pageCount - 1);
    if total == 0 {
      let quiet = RNUi.Text(Equals(this.m_gang, n"") ? "Quiet on the streets, for now." : "Nothing heard" + RNWorldPage.Of(this.m_gang) + " yet.", 34, n"Regular", RNUi.Grey());
      quiet.Reparent(this.m_feed);
      return;
    }
    let now = core.Now();
    let n = this.m_pageIndex * RNWorldPage.PerPage();
    let last = Min(total, n + RNWorldPage.PerPage());
    while n < last {
      this.Row(core, lines[n], now);
      n += 1;
    }
  }

  private func Row(core: ref<RealNRAGESystem>, e: ref<RNEvent>, now: Float) -> Void {
    let row = new inkHorizontalPanel();
    row.SetSize(new Vector2(2500.0, 88.0));
    row.Reparent(this.m_feed);
    RNWorldPage.Cell(row, RNUi.Text(RNWorldPage.KindLabel(e.kind), 28, n"Semi-Bold", RNWorldPage.KindColor(e.kind)), 250.0);
    let hours = Cast<Int32>((now - e.time) / RNRules.Hour());
    let when = hours < 1 ? "Just now" : (hours < 48 ? ToString(hours) + " h ago" : ToString(hours / 24) + " days ago");
    RNWorldPage.Cell(row, RNUi.Text(when, 28, n"Regular", RNUi.Grey()), 220.0);
    let t = RNUi.Text(RNWorldPage.EventText(core, e), 32, n"Regular", RNUi.White());
    t.SetWrapping(true, 1980.0);
    t.SetVAlign(inkEVerticalAlign.Center);
    t.Reparent(row);
  }

  // A fixed-width column, so the feed's columns line up.
  private static func Cell(row: ref<inkHorizontalPanel>, t: ref<inkText>, width: Float) -> Void {
    let c = new inkCanvas();
    c.SetSize(new Vector2(width, 80.0));
    c.Reparent(row);
    t.SetAnchor(inkEAnchor.CenterLeft);
    t.SetAnchorPoint(new Vector2(0.0, 0.5));
    t.Reparent(c);
  }

  private func FillStandings() -> Void {
    this.m_standings.RemoveAllChildren();
    ArrayClear(this.m_rows);
    let core = RealNRAGESystem.Get(this.m_game);
    if !IsDefined(core) {
      return;
    }
    // Living City (LC1b): what the district V is in thinks of V.
    let lc = RNLivingCity.Get(this.m_game);
    if IsDefined(lc) && lc.On(RNLC.Reputation()) {
      RNUi.Text(lc.RepLine(RNStreetSystem.Get(this.m_game).CurrentDistrict()), 28, n"Regular", RNUi.Grey()).Reparent(this.m_standings);
    }
    let i = 0;
    while i < ArraySize(this.m_gangs) {
      let gang = this.m_gangs[i];
      let living = 0;
      let enemies = 0;
      for r in core.Records() {
        if r.Active() && !r.IsSpike() && Equals(r.gang, gang) {
          living += 1;
          if r.hate > 0 { enemies += 1; }
        }
      }
      let open = 0;
      let rank = 2;
      while rank <= RNRules.MaxRank() {
        open += Max(0, RNRules.Seats(rank) - core.CountAt(gang, rank));
        rank += 1;
      }
      let selected = Equals(gang, this.m_gang);
      let row = new inkCanvas();
      row.SetName(StringToName("rn_stand_" + ToString(i)));
      row.SetSize(new Vector2(820.0, 116.0));
      row.SetInteractive(true);
      row.Reparent(this.m_standings);
      row.RegisterToCallback(n"OnRelease", this, n"OnStandRelease");
      row.RegisterToCallback(n"OnHoverOver", this, n"OnStandHover");
      row.RegisterToCallback(n"OnHoverOut", this, n"OnStandOut");
      ArrayPush(this.m_rows, row);
      RNUi.Rect(row, RNUi.PanelRed(), selected ? 0.5 : 0.0);
      let lines = new inkVerticalPanel();
      lines.SetAnchor(inkEAnchor.CenterLeft);
      lines.SetAnchorPoint(new Vector2(0.0, 0.5));
      lines.SetMargin(new inkMargin(20.0, 0.0, 0.0, 0.0));
      lines.Reparent(row);
      RNUi.Text(StrUpper(RNRules.FactionName(gang)), 34, n"Semi-Bold", selected ? RNUi.Cyan() : RNUi.Red()).Reparent(lines);
      let sub = ToString(living) + " members   ·   " + ToString(open) + (open == 1 ? " open seat" : " open seats");
      if enemies > 0 {
        sub += "   ·   " + ToString(enemies) + " after V";
      }
      let turf = RNTurfSystem.Get(this.m_game);
      if IsDefined(turf) {
        let wars = turf.Enemies(gang);
        if ArraySize(wars) > 0 {
          sub += "   ·   at war";
        }
      }
      let streetNow = RNStreetSystem.Get(this.m_game);
      if IsDefined(streetNow) && streetNow.HasContract(gang) {
        sub += "   ·   CONTRACT ON V";
      }
      RNUi.Text(sub, 26, n"Regular", enemies > 0 ? RNUi.Rgb(230, 140, 130) : RNUi.Grey()).Reparent(lines);
      let street = RNStreetSystem.Get(this.m_game);
      if IsDefined(street) {
        let city = street.CityStanding(gang);
        let heat = RNStreetRules.Notoriety(city.fear, city.respect);
        let m = RNMeter.Create(lines, heat, 560.0, 10.0);
        m.SetMargin(new inkMargin(0.0, 2.0, 0.0, 0.0));
      }
      i += 1;
    }
  }

  protected cb func OnStandRelease(evt: ref<inkPointerEvent>) -> Bool {
    if !evt.IsAction(n"click") {
      return false;
    }
    let i = StringToInt(StrAfterFirst(NameToString(evt.GetCurrentTarget().GetName()), "rn_stand_"));
    // Clicking the selected faction again goes back to ALL.
    if IsDefined(this.m_screen) {
      this.m_screen.PickWorldGang(Equals(this.m_gangs[i], this.m_gang) ? -1 : i);
    }
    return true;
  }

  protected cb func OnStandHover(evt: ref<inkPointerEvent>) -> Bool {
    let row = evt.GetCurrentTarget() as inkCompoundWidget;
    let i = StringToInt(StrAfterFirst(NameToString(row.GetName()), "rn_stand_"));
    if !Equals(this.m_gangs[i], this.m_gang) {
      row.GetWidgetByIndex(0).SetOpacity(0.3);
    }
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
    return false;
  }

  protected cb func OnStandOut(evt: ref<inkPointerEvent>) -> Bool {
    let row = evt.GetCurrentTarget() as inkCompoundWidget;
    let i = StringToInt(StrAfterFirst(NameToString(row.GetName()), "rn_stand_"));
    row.GetWidgetByIndex(0).SetOpacity(Equals(this.m_gangs[i], this.m_gang) ? 0.5 : 0.0);
    return false;
  }

  // Pad / keyboard paging: +1 older, -1 newer.
  public func Page(step: Int32) -> Void {
    let next = Clamp(this.m_pageIndex + step, 0, this.m_pageCount - 1);
    if next != this.m_pageIndex {
      this.m_pageIndex = next;
      this.FillFeed();
      GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
    }
  }

  protected cb func OnPagerRelease(evt: ref<inkPointerEvent>) -> Bool {
    if !evt.IsAction(n"click") {
      return false;
    }
    let name = NameToString(evt.GetCurrentTarget().GetName());
    this.m_pageIndex += Equals(name, "rn_older") ? 1 : -1;
    this.FillFeed();
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_onpress");
    return true;
  }

  protected cb func OnPagerHover(evt: ref<inkPointerEvent>) -> Bool {
    let t = Equals(NameToString(evt.GetCurrentTarget().GetName()), "rn_older") ? this.m_older : this.m_newer;
    t.Hover(true);
    GameInstance.GetAudioSystem(this.m_game).Play(n"ui_menu_hover");
    return false;
  }

  protected cb func OnPagerOut(evt: ref<inkPointerEvent>) -> Bool {
    let t = Equals(NameToString(evt.GetCurrentTarget().GetName()), "rn_older") ? this.m_older : this.m_newer;
    t.Hover(false);
    return false;
  }

  public static func KindLabel(kind: Int32) -> String {
    switch kind {
      case RNEventKind.FeudKill(): return "KILLED";
      case RNEventKind.FeudWon(): return "STREET FIGHT";
      case RNEventKind.Arrest(): return "ARRESTED";
      case RNEventKind.StepUp(): return "STEPPED UP";
      case RNEventKind.Died(): return "DIED";
      case RNEventKind.Recruit(): return "JOINED";
      case RNEventKind.KilledByV(): return "V STRUCK";
      case RNEventKind.CheatedDeath(): return "SURVIVED V";
      case RNEventKind.Interrogated(): return "TALKED";
      case RNEventKind.JoinedCrew(): return "DEFECTED";
      case RNEventKind.Truce(): return "TRUCE";
      case RNEventKind.PaidOff(): return "PAID OFF";
      case RNEventKind.Tip(): return "TIP-OFF";
      case RNEventKind.CrewFought(): return "CREW LOST";
      case RNEventKind.Swore(): return "NEW GRUDGE";
      case RNEventKind.BeatenByV(): return "V WON";
      case RNEventKind.Tracked(): return "TRACKING";
      case RNEventKind.LeadSurfaced(): return "LEAD FOUND";
      case RNEventKind.Sighting(): return "SIGHTING";
      case RNEventKind.NoTalk(): return "KEPT QUIET";
      case RNEventKind.Message(): return "MESSAGE";
      case RNEventKind.Headline(): return "N54 NEWS";
      case RNEventKind.Hunting(): return "HUNTING V";
      case RNEventKind.WarDeclared(): return "WAR";
      case RNEventKind.Peace(): return "PEACE";
      case RNEventKind.HideoutTaken(): return "TURF TAKEN";
      case RNEventKind.HideoutCleared(): return "V CLEARED";
      case RNEventKind.Betrayal(): return "BETRAYAL";
      case RNEventKind.Infight(): return "INFIGHTING";
      case RNEventKind.Defection(): return "TURNCOAT";
      case RNEventKind.Revenge(): return "REVENGE";
      case RNEventKind.HideoutSettled(): return "MOVED IN";
      case RNEventKind.Contract(): return "CONTRACT";
      case RNEventKind.SoldOut(): return "SOLD OUT";
      case RNEventKind.Bounty(): return "BOUNTY";
      case RNEventKind.Hostage(): return "HOSTAGE";
      case RNEventKind.Job(): return "JOB";
      case RNEventKind.GaveUp(): return "GAVE UP";
      case RNEventKind.SentBack(): return "HANDED OVER";
      case RNEventKind.SitDown(): return "SIT-DOWN";
      case RNEventKind.LeftForDead(): return "LEFT FOR DEAD";
      case RNEventKind.Inherited(): return "HEIR";
      case RNEventKind.Escaped(): return "GOT AWAY";
      case RNEventKind.Resurfaced(): return "ALIVE";
      case RNEventKind.Buried(): return "BURIED";
      case RNEventKind.Brawl(): return "BRAWL";
      case RNEventKind.Wake(): return "WAKE";
      case RNEventKind.Raid(): return "RAID";
      case RNEventKind.CopsBreakUp(): return "PATROL";
      case RNEventKind.Crackdown(): return "CRACKDOWN";
      case RNEventKind.TipOff(): return "TIP-OFF";
      case RNEventKind.PrivateContract(): return "PRIVATE JOB";
      case RNEventKind.BackupCalled(): return "BACKUP";
    }
    return "";
  }

  public static func KindColor(kind: Int32) -> Color {
    switch kind {
      case RNEventKind.FeudKill(): return RNUi.Red();
      case RNEventKind.FeudWon(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.Arrest(): return RNUi.Rgb(70, 160, 255);
      case RNEventKind.StepUp(): return RNRules.RankColor(5);
      case RNEventKind.Recruit(): return RNRules.RankColor(2);
      case RNEventKind.KilledByV(): return RNUi.Cyan();
      case RNEventKind.CheatedDeath(): return RNUi.Rgb(190, 90, 255);
      case RNEventKind.Interrogated(): return RNUi.Rgb(255, 220, 90);
      case RNEventKind.Tip(): return RNUi.Rgb(255, 220, 90);
      case RNEventKind.JoinedCrew(): return RNUi.Rgb(120, 230, 140);
      case RNEventKind.Truce(): return RNUi.Rgb(120, 230, 140);
      case RNEventKind.PaidOff(): return RNUi.Rgb(120, 230, 140);
      case RNEventKind.CrewFought(): return RNUi.Red();
      case RNEventKind.Swore(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.BeatenByV(): return RNUi.Cyan();
      case RNEventKind.Tracked(): return RNUi.Rgb(255, 220, 90);
      case RNEventKind.LeadSurfaced(): return RNUi.Rgb(255, 220, 90);
      case RNEventKind.Sighting(): return RNUi.Rgb(255, 220, 90);
      case RNEventKind.Message(): return RNUi.Rgb(120, 200, 255);
      case RNEventKind.Headline(): return RNUi.Rgb(255, 220, 90);
      case RNEventKind.Hunting(): return RNUi.Red();
      case RNEventKind.WarDeclared(): return RNUi.Red();
      case RNEventKind.Peace(): return RNUi.Rgb(120, 230, 140);
      case RNEventKind.HideoutTaken(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.HideoutCleared(): return RNUi.Cyan();
      case RNEventKind.Betrayal(): return RNRules.RankColor(4);
      case RNEventKind.Infight(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.Defection(): return RNRules.RankColor(4);
      case RNEventKind.Revenge(): return RNUi.Red();
      case RNEventKind.Contract(): return RNUi.Red();
      case RNEventKind.SoldOut(): return RNUi.Red();
      case RNEventKind.Bounty(): return RNUi.Red();
      case RNEventKind.Hostage(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.Job(): return RNUi.Rgb(120, 230, 140);
      case RNEventKind.GaveUp(): return RNRules.RankColor(4);
      case RNEventKind.SentBack(): return RNUi.Rgb(120, 230, 140);
      case RNEventKind.SitDown(): return RNUi.Rgb(120, 230, 140);
      case RNEventKind.LeftForDead(): return RNUi.Cyan();
      case RNEventKind.Inherited(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.Escaped(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.Resurfaced(): return RNUi.Rgb(190, 90, 255);
      case RNEventKind.Buried(): return RNUi.Grey();
      case RNEventKind.Brawl(): return RNUi.Rgb(255, 160, 70);
      case RNEventKind.Wake(): return RNUi.Grey();
      case RNEventKind.Raid(): return RNUi.Rgb(70, 160, 255);
      case RNEventKind.CopsBreakUp(): return RNUi.Rgb(70, 160, 255);
      case RNEventKind.Crackdown(): return RNUi.Rgb(70, 160, 255);
      case RNEventKind.TipOff(): return RNUi.Rgb(70, 160, 255);
      case RNEventKind.PrivateContract(): return RNUi.Rgb(255, 220, 90);
      case RNEventKind.BackupCalled(): return RNUi.Rgb(255, 160, 70);
    }
    return RNUi.Grey();
  }

  // " in Kabuki" for a hideout id, or "" if it is not known.
  public static func HideoutIn(id: Int32) -> String {
    if id == 0 {
      return "";
    }
    let turf = RNTurfSystem.Get(GetGameInstance());
    let h = IsDefined(turf) ? turf.FindHideout(id) : null;
    return IsDefined(h) && TDBID.IsValid(h.district) ? " in " + RNStreetSystem.DistrictName(h.district) : "";
  }

  // " of the Tyger Claws", " of Arasaka".
  public static func Of(gang: CName) -> String {
    if Equals(gang, n"Arasaka") || Equals(gang, n"Militech") {
      return " of " + RNRules.FactionName(gang);
    }
    return " of the " + RNRules.FactionName(gang);
  }

  public static func EventText(core: ref<RealNRAGESystem>, e: ref<RNEvent>) -> String {
    let a = core.FindRecord(e.recId);
    let b = core.FindRecord(e.otherRecId);
    let title = RNRules.Title(e.gang, e.rank);
    // Kinds that may have no record behind them.
    switch e.kind {
      case RNEventKind.Wake():
        return e.detail == 1
          ? "V broke up the " + RNRules.FactionName(e.gang) + " wake" + (IsDefined(a) ? " for " + a.Name() : "") + "."
          : "The " + RNRules.FactionName(e.gang) + " mourned " + (IsDefined(a) ? a.Name() : "one of their own") + " together.";
      case RNEventKind.Raid():
        return "NCPD raided a " + RNRules.FactionName(e.gang) + " hideout" + RNWorldPage.HideoutIn(e.detail) + (IsDefined(a) ? " and took " + a.Name() + " in." : ".");
      case RNEventKind.CopsBreakUp():
        return "NCPD turned up at the " + RNRules.FactionName(e.gang) + " and " + RNRules.FactionName(e.other) + " brawl V saw" + (e.detail == 2 ? " and arrested the killer." : (e.detail == 1 ? " and went in against the survivors." : "."));
      case RNEventKind.Crackdown():
        return e.detail == 1
          ? "Corp security left the " + RNRules.FactionName(e.other) + " streets, for now."
          : "The " + RNRules.FactionName(e.gang) + " sent security after the " + RNRules.FactionName(e.other) + ".";
      case RNEventKind.TipOff():
        return "V tipped NCPD off about a " + RNRules.FactionName(e.gang) + " hideout" + RNWorldPage.HideoutIn(e.detail) + ".";
      case RNEventKind.BackupCalled():
        return "The " + RNRules.FactionName(e.gang) + " called backup against V.";
      case RNEventKind.PrivateContract():
        if !IsDefined(a) {
          return "";
        }
        let target = IsDefined(b) ? b.Name() : "the seat above";
        if e.detail == 0 { return a.Name() + RNWorldPage.Of(e.gang) + " offered V a private job on " + target + "."; }
        if e.detail == 1 { return "V took " + a.Name() + "'s private job on " + target + "."; }
        if e.detail == 2 { return target + " is out of the way. " + a.Name() + RNWorldPage.Of(e.gang) + " moved up and owes V."; }
        if e.detail == 3 { return "V was seen on " + a.Name() + "'s job. The " + RNRules.FactionName(e.gang) + " know V's face and " + a.Name() + " denies everything."; }
        return a.Name() + "'s private job on " + target + " ran out of time.";
      case RNEventKind.WarDeclared():
        return "War broke out between the " + RNRules.FactionName(e.gang) + " and the " + RNRules.FactionName(e.other) + ".";
      case RNEventKind.Brawl():
        return "V watched the " + RNRules.FactionName(e.gang) + " beat the " + RNRules.FactionName(e.other) + " in the street"
          + (IsDefined(a) ? ". " + a.Name() + " led their side" + (e.detail == 1 ? ": a lead for V." : ".") : ".");
      case RNEventKind.Peace():
        return "The " + RNRules.FactionName(e.gang) + " and the " + RNRules.FactionName(e.other) + " stopped fighting, for now.";
      case RNEventKind.HideoutTaken():
        return (IsDefined(a) ? a.Name() + " led the " : "The ") + RNRules.FactionName(e.gang) + " in taking a "
          + RNRules.FactionName(e.other) + " hideout" + RNWorldPage.HideoutIn(e.detail) + ".";
      case RNEventKind.Contract():
        return e.detail == 1 ? "The " + RNRules.FactionName(e.gang) + " put a contract on V. Every one of them wants to collect."
          : "The " + RNRules.FactionName(e.gang) + " lifted their contract on V.";
      case RNEventKind.Job():
        return "V hurt the " + RNRules.FactionName(e.other) + ", and the " + RNRules.FactionName(e.gang) + " noticed (" + ToString(e.detail) + (e.detail == 1 ? " job)." : " jobs).");
      case RNEventKind.SitDown():
        return "V sat down with the " + RNRules.FactionName(e.gang) + " through a fixer. The heat is down to stage " + ToString(e.rank) + ".";
      case RNEventKind.SoldOut():
        let street = RNStreetSystem.Get(GetGameInstance());
        let p = IsDefined(street) ? street.FindPerson(e.otherRecId) : null;
        return (IsDefined(p) ? p.Name() : "Someone V knows") + " sold V out to the " + RNRules.FactionName(e.gang) + (IsDefined(a) ? ": " + a.Name() + " knows where V will be." : ".");
      case RNEventKind.HideoutSettled():
        return "The " + RNRules.FactionName(e.gang) + " moved into an empty hideout" + RNWorldPage.HideoutIn(e.detail) + ".";
      case RNEventKind.CheatedDeath():
        // Hidden survival: V finds out when they come hunting (the HUNTING V entry says so).
        return "";
      case RNEventKind.NoTalk():
        let who = IsDefined(b) ? b.Name() : "A ganger";
        if e.detail == 2 {
          return who + RNWorldPage.Of(e.gang) + " talked, but told V nothing new.";
        }
        if e.detail == 3 {
          return who + RNWorldPage.Of(e.gang) + " would not give up the " + title + ". Not yet.";
        }
        if e.detail == 4 {
          return "V jacked into " + who + RNWorldPage.Of(e.gang) + " and found nothing useful.";
        }
        return who + RNWorldPage.Of(e.gang) + " would not talk.";
      case RNEventKind.Headline():
        return RNNews.Render(core, e);
      case RNEventKind.Message():
        let street = RNStreetSystem.Get(GetGameInstance());
        if !IsDefined(street) {
          return "";
        }
        let t = new RNText();
        t.kind = e.detail;
        t.recId = e.recId;
        t.personId = e.otherRecId;
        t.gang = e.gang;
        t.variant = e.rank;
        let line = street.TextLine(t);
        return Equals(line, "") ? "" : street.Sender(t) + ": \"" + line + "\"";
    }
    if !IsDefined(a) {
      return "";
    }
    switch e.kind {
      case RNEventKind.FeudKill():
        return IsDefined(b) ? a.Name() + " (" + RNRules.FactionName(a.gang) + ") killed " + b.Name() + ", " + RNRules.Title(b.gang, e.rank) + RNWorldPage.Of(b.gang) + "." : "";
      case RNEventKind.FeudWon():
        return IsDefined(b) ? a.Name() + " (" + RNRules.FactionName(a.gang) + ") beat " + b.Name() + RNWorldPage.Of(b.gang) + " in a street fight." : "";
      case RNEventKind.Arrest():
        return "NCPD arrested " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ".";
      case RNEventKind.StepUp():
        return a.Name() + " stepped up to " + title + RNWorldPage.Of(e.gang) + ".";
      case RNEventKind.Died():
        return a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", turned up dead.";
      case RNEventKind.Recruit():
        return a.Name() + " joined the " + RNRules.FactionName(e.gang) + ".";
      case RNEventKind.KilledByV():
        return e.detail == 1 ? "V made sure " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", was dead."
          : "V killed " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ".";
      case RNEventKind.LeftForDead():
        return "V " + RNCause.Verb(e.detail) + " " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", and left them for dead.";
      case RNEventKind.Inherited():
        return IsDefined(b) ? a.Name() + ", kin of " + b.Name() + ", joined the " + RNRules.FactionName(e.gang) + " to finish what they started with V"
          + (e.detail > 0 ? ", with " + RNCause.Adaptation(e.detail) + "." : ".") : "";
      case RNEventKind.Buried():
        return a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", never came back. The gang buried them and moved on.";
      case RNEventKind.Resurfaced():
        return a.Known() + RNWorldPage.Of(e.gang) + " is alive after all, and took their place as " + title + " back"
          + (IsDefined(b) ? " from " + b.Name() + "." : ".");
      case RNEventKind.Escaped():
        return a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", ran from V badly hurt, and got away.";
      case RNEventKind.CheatedDeath():
        return a.Name() + " (" + RNRules.FactionName(e.gang) + ") lived through V's attack, and wants revenge.";
      case RNEventKind.Interrogated():
        return (IsDefined(b) ? b.Name() : "A ganger") + RNWorldPage.Of(e.gang) + " talked: V learned about " + a.Name() + ", " + title + ".";
      case RNEventKind.JoinedCrew():
        return a.Name() + " left the " + RNRules.FactionName(e.gang) + " to run with V.";
      case RNEventKind.Truce():
        return "V paid tribute to the " + RNRules.FactionName(e.gang) + ". " + a.Name() + " called a truce for a day.";
      case RNEventKind.PaidOff():
        return "V paid off " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ". The grudge is over.";
      case RNEventKind.Tip():
        if e.detail == 1 {
          return "V bought a lead on " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", from a vendor.";
        }
        return "An informant tipped V off about " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ".";
      case RNEventKind.CrewFought():
        return a.Name() + ", once" + RNWorldPage.Of(e.gang) + ", died fighting for V.";
      case RNEventKind.Swore():
        return a.Name() + RNWorldPage.Of(e.gang) + " walked away from V, and will remember.";
      case RNEventKind.BeatenByV():
        return "V beat " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ". Down, not out" + (e.detail == 1 ? ": stepped up since, with new chrome." : ".");
      case RNEventKind.Tracked():
        return "V is tracking " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ".";
      case RNEventKind.LeadSurfaced():
        return a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", is holed up at a hideout" + RNWorldPage.HideoutIn(e.detail) + ". Marked on the map.";
      case RNEventKind.Sighting():
        return "Word on the street: " + a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", uses a hideout" + RNWorldPage.HideoutIn(e.detail) + ".";
      case RNEventKind.HideoutCleared():
        return "V cleared the " + RNRules.FactionName(e.gang) + " hideout" + RNWorldPage.HideoutIn(e.detail) + ", held by " + a.Name() + ".";
      case RNEventKind.Betrayal():
        if !IsDefined(b) {
          return "";
        }
        return e.detail == 1
          ? a.Name() + RNWorldPage.Of(e.gang) + " turned on " + b.Name() + ", " + title + ", and did not live to brag."
          : a.Name() + RNWorldPage.Of(e.gang) + " betrayed " + b.Name() + " and took their seat as " + title + ".";
      case RNEventKind.Infight():
        if !IsDefined(b) {
          return "";
        }
        return a.Name() + RNWorldPage.Of(e.gang) + " beat " + b.Name() + " in a fight over standing" + (e.detail == 1 ? ". " + b.Name() + " drops to " + RNRules.Title(e.gang, e.rank - 1) + " and someone from below takes the seat." : ".");
      case RNEventKind.Defection():
        return a.Name() + " walked out on the " + RNRules.FactionName(e.gang) + " and went over to the " + RNRules.FactionName(e.other) + ".";
      case RNEventKind.Revenge():
        if !IsDefined(b) {
          return "";
        }
        return Equals(e.other, n"")
          ? a.Name() + RNWorldPage.Of(e.gang) + " swore revenge on V for " + b.Name() + ", their " + RNTie.Label(e.detail) + "."
          : a.Name() + RNWorldPage.Of(e.gang) + " blames the " + RNRules.FactionName(e.other) + " for " + b.Name() + ", their " + RNTie.Label(e.detail) + ".";
      case RNEventKind.Bounty():
        return a.Name() + RNWorldPage.Of(e.gang) + " went after the price the " + RNRules.FactionName(e.other) + " put on V.";
      case RNEventKind.Hostage():
        let captor = IsDefined(b) ? b.Name() : "someone";
        if e.detail == 1 { return "V got " + a.Name() + " out of the " + RNRules.FactionName(e.gang) + "'s hands."; }
        if e.detail == 2 { return "V paid the " + RNRules.FactionName(e.gang) + " a ransom for " + a.Name() + "."; }
        if e.detail == 3 { return "The " + RNRules.FactionName(e.gang) + " killed " + a.Name() + ", V's crew. V ran out of time."; }
        return "The " + RNRules.FactionName(e.gang) + " jumped " + a.Name() + ", V's crew. " + captor + " is holding them.";
      case RNEventKind.GaveUp():
        return "V gave " + a.Name() + RNWorldPage.Of(e.other) + " up to the " + RNRules.FactionName(e.gang) + (e.detail == 1 ? ". They killed him." : ".");
      case RNEventKind.SentBack():
        return "V handed " + a.Name() + ", V's own crew, back to the " + RNRules.FactionName(e.gang) + ". They will never forgive it.";
      case RNEventKind.Hunting():
        return e.detail == 1
          ? a.Known() + RNWorldPage.Of(e.gang) + " survived V, and came hunting."
          : a.Name() + ", " + title + RNWorldPage.Of(e.gang) + ", came hunting V.";
    }
    return "";
  }
}
