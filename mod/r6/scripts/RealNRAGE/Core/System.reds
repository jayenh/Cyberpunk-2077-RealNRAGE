module RealNRAGE.Core

public func RNLog(msg: String) -> Void {
  // With CET installed this goes to bin\x64\plugins\cyber_engine_tweaks\gamelog.log (seen in play test 1), not the redscript log.
  ModLog(n"RealNRAGE", msg);
}

// The mod's one save-scoped system. It owns the world state; persistent fields are written into each game save,
// so loading an older save rolls the nemeses back with it.
// One gang's boss-hunt cooldown (saved).
public class RNBossCooldown {
  public persistent let gang: CName;
  public persistent let until: Float;
}

public class RealNRAGESystem extends ScriptableSystem {
  private persistent let m_records: array<ref<NemesisRecord>>;
  private persistent let m_nextId: Int32;
  // Game time of the last daily off-screen loss roll (RNRules.DailyLossPercent).
  private persistent let m_lastLossRoll: Float;
  // Settings (Phase 4b, CONTACTS page): density 0 normal, 1 low, 2 high; popups off hides text popups (texts stay in CONTACTS).
  private persistent let m_density: Int32;
  // Hunt frequency (owner 17:09, 2026-12-06): 0 normal (10 min), 1 frequent (5), 2 infrequent (20).
  private persistent let m_huntFreq: Int32;
  // Heat speed (owner 20:52): 0 normal (bar of 500 points), 1 fast (100), 2 slow (1000).
  private persistent let m_heatPace: Int32;
  private persistent let m_popupsOff: Bool;
  private persistent let m_romanceOff: Bool;
  private persistent let m_vehiclesOn: Bool;
  // Off-screen news, newest last, the latest RNRules.MaxEvents() kept.
  private persistent let m_events: array<ref<RNEvent>>;
  // Boss hunts (Core/BossHunt.reds): per gang, the game time before which its head may not set out again.
  private persistent let m_bossCooldowns: array<ref<RNBossCooldown>>;

  // Live links between spawned entities and records. Not saved: rebuilt as nemeses are spawned.
  private let m_liveEntities: array<Uint32>;
  private let m_liveRecordIds: array<Int32>;

  // Entities something has already happened to once (logging, buffs), so it isn't repeated when they re-attach.
  private let m_seenOnce: array<Uint32>;

  // Entities V hit recently, newest last, so a death or defeat can be put down to V.
  private let m_hitByV: array<Uint32>;
  // How V last hit each of them (RNCause, +100 when the hit leaves no doubt), beside m_hitByV.
  private let m_hitCause: array<Int32>;

  // Events added since the last PruneDead (not saved). The feed is capped at MaxEvents (150), so its size can't be
  // used to time the prune: 150 is not a multiple of 20, and pruning stopped for good once the feed was full.
  private let m_eventsSincePrune: Int32;

  // GANGS / WORLD / CONTACTS screen state for the back key (Hooks/InGameMenuBackHook.reds). Not saved.
  private let m_menuScreenOpen: Bool;
  private let m_lastMenuBack: wref<inkPointerEvent>;
  private let m_lastMenuBackTime: Float;

  public func SetMenuScreenOpen(open: Bool) -> Void {
    this.m_menuScreenOpen = open;
  }

  // The screen used this back press to close itself.
  public func MarkMenuBack(evt: ref<inkPointerEvent>) -> Void {
    this.m_lastMenuBack = evt;
    this.m_lastMenuBackTime = EngineTime.ToFloat(GameInstance.GetEngineTime(this.GetGameInstance()));
  }

  // True if a back press belongs to the screen: it is open, or this very press just closed it. The game's own
  // handlers then leave it alone, so Esc / B steps back to the main menu instead of closing the whole menu.
  public func MenuScreenOwnsBack(evt: ref<inkPointerEvent>) -> Bool {
    if this.m_menuScreenOpen {
      return true;
    }
    // Same press only: the game may re-use one event object for every press, so the match also has to be fresh.
    let now = EngineTime.ToFloat(GameInstance.GetEngineTime(this.GetGameInstance()));
    return IsDefined(this.m_lastMenuBack) && this.m_lastMenuBack == evt && now - this.m_lastMenuBackTime < 0.2;
  }

  // Messages waiting for V to leave the menus (RNNotify). Not saved.
  private let m_notices: array<String>;
  private let m_noticePending: Bool;
  // Sim time (s) until the notice on screen has had its full time (owner 2026-12-10: a new notice used to replace the
  // one showing at once, so they never stayed up long enough). Sim time stops in menus, so the rest waits too.
  private let m_noticeUntil: Float;

  public func NoticeBusy() -> Bool {
    return this.NoticeLeft() > 0.0;
  }

  public func NoticeLeft() -> Float {
    return this.m_noticeUntil - EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance()));
  }

  public func NoticeShown(seconds: Float, text: String, raw: String, urgent: Bool) -> Void {
    this.m_noticeUntil = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance())) + seconds;
    this.m_noticeText = text;
    this.m_noticeRaw = raw;
    this.m_noticeUrgent = urgent;
    this.m_noticeSeq += 1;
    let cb = new RNNoticeFade();
    cb.core = this;
    cb.seq = this.m_noticeSeq;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, seconds, false);
    this.KeepNotice();
  }

  // While our notice has time left, the widget's own fade (on the title canvases, a few seconds in) is undone every
  // RNNoticeKeep.Seconds() (Hooks/NoticeHoldHook.reds RNHold).
  private let m_keepPending: Bool;

  public func KeepNotice() -> Void {
    if this.m_keepPending {
      return;
    }
    this.m_keepPending = true;
    let k = new RNNoticeKeep();
    k.core = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(k, RNNoticeKeep.Seconds(), false);
  }

  public func KeepTick() -> Void {
    this.m_keepPending = false;
    let held = this.HeldNotice();
    if StrLen(held) == 0 || this.NoticeLeft() < 0.4 {
      return;
    }
    let c = this.m_noticeCtrl;
    if IsDefined(c) && !RNInMenu(this.GetGameInstance()) {
      c.RNHold(held);
    }
    this.KeepNotice();
  }

  // The game's own message widget fades out on its own short timer and ignores the time a message asks for (owner
  // 2026-12-10: notices still vanished quickly). Hooks/NoticeHoldHook.reds keeps ours up; this is what it holds to.
  private let m_noticeText: String;
  private let m_noticeSeq: Int32;
  private let m_noticeCtrl: wref<OnscreenMessageGameController>;

  public func SetNoticeController(c: ref<OnscreenMessageGameController>) -> Void {
    this.m_noticeCtrl = c;
  }

  public func NoticeController() -> ref<OnscreenMessageGameController> {
    return this.m_noticeCtrl;
  }

  // Our notice is on screen and still has time left: the text it shows.
  public func HeldNotice() -> String {
    return this.NoticeBusy() ? this.m_noticeText : "";
  }

  public func NoticeText() -> String {
    return this.m_noticeText;
  }

  public func NoticeSeq() -> Int32 {
    return this.m_noticeSeq;
  }

  public func HasQueuedNotices() -> Bool {
    return ArraySize(this.m_notices) > 0 || ArraySize(this.m_urgent) > 0;
  }

  // Interrogation results and backup calls (owner 2026-12-15: testers never saw "talks" / "won't talk"; the same for
  // backup). They are about the fight V is in, so none of the anti-spam applies: they never wait behind ordinary notices,
  // never count towards the queue limit and are never dropped. One on screen is only ever followed by the next urgent one (several can come from one ask).
  // The ordinary notice they cut off comes back first once they are done. Not saved.
  private let m_urgent: array<String>;
  private let m_noticeRaw: String;
  private let m_noticeUrgent: Bool;
  private let m_resumeText: String;

  public func ShowUrgent(msg: String) -> Void {
    ArrayPush(this.m_urgent, msg);
    if RNInMenu(this.GetGameInstance()) || (this.NoticeBusy() && this.m_noticeUrgent) || ArraySize(this.m_urgent) > 1 {
      this.ScheduleNotices(RNNoticeQueue.PollSeconds());
      return;
    }
    this.ShowNextUrgent();
  }

  // Shows the oldest waiting urgent notice now, cutting off an ordinary notice if one is up.
  private func ShowNextUrgent() -> Void {
    if this.NoticeBusy() && !this.m_noticeUrgent && this.NoticeLeft() > 3.0 && StrLen(this.m_noticeRaw) > 0 {
      ArrayInsert(this.m_notices, 0, this.m_noticeRaw);
      this.m_resumeText = this.m_noticeRaw;
    }
    let msg = this.m_urgent[0];
    ArrayErase(this.m_urgent, 0);
    RNShowNotice(this.GetGameInstance(), msg, true);
    if this.HasQueuedNotices() {
      this.ScheduleNotices(RNNoticeQueue.SecondsFor(msg) + 0.5);
    }
  }

  public func QueueNotice(msg: String) -> Void {
    ArrayPush(this.m_notices, msg);
    while ArraySize(this.m_notices) > RNNoticeQueue.MaxQueued() {
      ArrayErase(this.m_notices, 0);
    }
    this.ScheduleNotices(RNNoticeQueue.PollSeconds());
  }

  private func ScheduleNotices(delay: Float) -> Void {
    if this.m_noticePending {
      return;
    }
    this.m_noticePending = true;
    let cb = new RNNoticeQueue();
    cb.core = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, delay, false);
  }

  public func FlushNotices() -> Void {
    this.m_noticePending = false;
    if !this.HasQueuedNotices() {
      return;
    }
    if RNInMenu(this.GetGameInstance()) {
      this.ScheduleNotices(RNNoticeQueue.PollSeconds());
      return;
    }
    // Urgent notices first, straight over an ordinary notice; after another urgent one only.
    if ArraySize(this.m_urgent) > 0 {
      if this.NoticeBusy() && this.m_noticeUrgent {
        this.ScheduleNotices(this.NoticeLeft() + 0.5);
        return;
      }
      this.ShowNextUrgent();
      return;
    }
    // The one on screen gets its full time first.
    if this.NoticeBusy() {
      this.ScheduleNotices(this.NoticeLeft() + 0.5);
      return;
    }
    let next = this.m_notices[0];
    let shown = RNNoticeQueue.SecondsFor(next);
    // A notice coming back after an urgent one cut it off: no second phone sound.
    let resumed = StrLen(this.m_resumeText) > 0 && Equals(next, this.m_resumeText);
    if resumed {
      this.m_resumeText = "";
    }
    RNShowNotice(this.GetGameInstance(), next, false, resumed);
    ArrayErase(this.m_notices, 0);
    if ArraySize(this.m_notices) > 0 {
      this.ScheduleNotices(shown + 0.5);
    }
  }

  public static func Get(game: GameInstance) -> ref<RealNRAGESystem> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Core.RealNRAGESystem") as RealNRAGESystem;
  }

  public func OnAttach() -> Void {
    RNLog("system attached, " + ToString(ArraySize(this.m_records)) + " records");
    let failed = RNRules.SelfTest();
    RNLog("rules self-test: " + (failed == 0 ? "all passed" : ToString(failed) + " FAILED"));
    RNLog("heat: " + RNHeatRules.SpeedLine(1, "fast") + "; " + RNHeatRules.SpeedLine(0, "normal") + "; " + RNHeatRules.SpeedLine(2, "slow"));
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    RNLog("restored from save (saveVersion " + ToString(saveVersion) + ", gameVersion " + ToString(gameVersion)
      + "): " + ToString(ArraySize(this.m_records)) + " records, next id " + ToString(this.m_nextId));
    // Spawns never survive a reload, so a hunt in progress at save time starts again a little later.
    let now = this.Now();
    for rec in this.m_records {
      if rec.state == RNState.Hunting() {
        rec.state = RNState.Waiting();
        rec.returnAt = now + RNRules.Hour();
      }
    }
    this.RetireBarredMembers();
    // Saves made while pruning was stuck (see m_eventsSincePrune) are cleaned up on load.
    this.PruneDead();
    this.DumpRecords();
  }

  // The game time before which this gang's head may not come for V again (0: never came).
  public func BossHuntAfter(gang: CName) -> Float {
    for c in this.m_bossCooldowns {
      if Equals(c.gang, gang) {
        return c.until;
      }
    }
    return 0.0;
  }

  public func SetBossHuntAfter(gang: CName, until: Float) -> Void {
    for c in this.m_bossCooldowns {
      if Equals(c.gang, gang) {
        c.until = until;
        return;
      }
    }
    let n = new RNBossCooldown();
    n.gang = gang;
    n.until = until;
    ArrayPush(this.m_bossCooldowns, n);
  }

  public func Now() -> Float {
    return GameInstance.GetTimeSystem(this.GetGameInstance()).GetGameTimeStamp();
  }

  // ---- records ----

  // A Phase 1 nemesis, made from a real gang member V met.
  public func NewNemesis(gang: CName, recordID: TweakDBID, appearance: CName, female: Bool) -> ref<NemesisRecord> {
    this.m_nextId += 1;
    let rec = new NemesisRecord();
    rec.id = this.m_nextId;
    rec.gang = gang;
    rec.female = female;
    this.PickName(rec);
    rec.recordID = recordID;
    rec.appearance = appearance;
    rec.rank = 1;
    rec.hate = 0;
    rec.alive = true;
    rec.state = RNState.Waiting();
    rec.createdAt = this.Now();
    ArrayPush(this.m_records, rec);
    return rec;
  }

  // A name combination for his faction that avoids repetition: never the same full name as any record in this
  // save, never a nickname a living nemesis of his faction has, and if possible a nickname nobody has had yet.
  private func PickName(rec: ref<NemesisRecord>) -> Void {
    let given = rec.female ? RNNames.Female(rec.gang) : RNNames.Male(rec.gang);
    let nicks = RNNames.Nicks(rec.gang);
    let fams = RNNames.Family(rec.gang);
    rec.nameVersion = 1;
    let fallbackSet = false;
    let fbNick = 0;
    let fbGiven = 0;
    let fbFam = 0;
    let fbStyle = 0;
    let tries = 0;
    while tries < 60 {
      rec.nickIdx = RandRange(0, ArraySize(nicks));
      rec.givenIdx = RandRange(0, ArraySize(given));
      rec.familyIdx = RandRange(0, ArraySize(fams));
      let roll = RandRange(0, 100);
      rec.nameStyle = roll < 50 ? 0 : (roll < 80 ? 1 : 2);
      // Built from the lists fetched above (RNNames.Format would rebuild them); the same layout as RNNames.Format.
      let nick = RNNames.Pick(nicks, rec.nickIdx);
      let name = RealNRAGESystem.FormatName(RNNames.Pick(given, rec.givenIdx), nick, RNNames.Pick(fams, rec.familyIdx), rec.nameStyle);
      let clash = false;
      let nickEverUsed = false;
      for other in this.m_records {
        if !other.IsSpike() && Equals(other.gang, rec.gang) {
          if Equals(other.Name(), name) {
            clash = true;
          }
          if Equals(other.Nick(), nick) {
            nickEverUsed = true;
            if other.alive {
              clash = true;
            }
          }
        }
      }
      if !clash {
        if !nickEverUsed {
          rec.ClearNameCache();
          return;
        }
        if !fallbackSet {
          fallbackSet = true;
          fbNick = rec.nickIdx;
          fbGiven = rec.givenIdx;
          fbFam = rec.familyIdx;
          fbStyle = rec.nameStyle;
        }
      }
      tries += 1;
    }
    if fallbackSet {
      rec.nickIdx = fbNick;
      rec.givenIdx = fbGiven;
      rec.familyIdx = fbFam;
      rec.nameStyle = fbStyle;
    }
    rec.ClearNameCache();
  }

  // Styles: 0 = Given "Nick" Family, 1 = "Nick" Family, 2 = Given "Nick" (as RNNames.Format).
  public static func FormatName(g: String, nick: String, f: String, style: Int32) -> String {
    let n = "\"" + nick + "\"";
    switch style {
      case 1: return n + " " + f;
      case 2: return g + " " + n;
    }
    return g + " " + n + " " + f;
  }

  // A title for a survivor (RNEpithets, index + 1). Mostly one about how he nearly died, sometimes (and after more
  // than one survival, usually) a general one. Never a title anyone alive holds; if possible one nobody in this save
  // has ever had; failing that one no dead member of his own faction had.
  public func PickEpithet(rec: ref<NemesisRecord>, cause: Int32) -> Int32 {
    let causes = RNEpithets.Causes();
    let general = cause <= 0 || RandRange(0, 100) < (rec.Survivals() >= 2 ? 70 : 20);
    let want = general ? 0 : cause;
    let held: array<Int32>;
    let used: array<Int32>;
    let usedHere: array<Int32>;
    for r in this.m_records {
      if r.epithet > 0 {
        ArrayPush(used, r.epithet);
        if r.alive {
          ArrayPush(held, r.epithet);
        }
        if Equals(r.gang, rec.gang) {
          ArrayPush(usedHere, r.epithet);
        }
      }
    }
    let fresh: array<Int32>;
    let free: array<Int32>;
    let any: array<Int32>;
    let i = 0;
    while i < ArraySize(causes) {
      let e = i + 1;
      if causes[i] == want && !ArrayContains(held, e) {
        if !ArrayContains(used, e) {
          ArrayPush(fresh, e);
        } else if !ArrayContains(usedHere, e) {
          ArrayPush(free, e);
        } else {
          ArrayPush(any, e);
        }
      }
      i += 1;
    }
    if ArraySize(fresh) > 0 {
      return fresh[RandRange(0, ArraySize(fresh))];
    }
    if ArraySize(free) > 0 {
      return free[RandRange(0, ArraySize(free))];
    }
    if ArraySize(any) > 0 {
      return any[RandRange(0, ArraySize(any))];
    }
    return want == 0 ? 0 : this.PickEpithet(rec, 0);
  }

  // Living members with a grudge against V (hate > 0): the ones who hunt V. The rest of each gang's hierarchy
  // (generated up front) has never met V.
  public func LivingNemeses() -> Int32 {
    let n = 0;
    for rec in this.m_records {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 {
        n += 1;
      }
    }
    return n;
  }

  // CountAt for every rank of a gang in one pass over the records: index = rank (0..MaxRank).
  public func SeatCounts(gang: CName) -> array<Int32> {
    let counts: array<Int32>;
    ArrayResize(counts, RNRules.MaxRank() + 1);
    let now = this.Now();
    for rec in this.m_records {
      if rec.rank >= 0 && rec.rank <= RNRules.MaxRank() && rec.HoldsSeat(now) && !rec.IsSpike() && Equals(rec.gang, gang) {
        counts[rec.rank] += 1;
      }
    }
    return counts;
  }

  // Living members of a gang at a rank.
  public func CountAt(gang: CName, rank: Int32) -> Int32 {
    let n = 0;
    let now = this.Now();
    for rec in this.m_records {
      if rec.HoldsSeat(now) && !rec.IsSpike() && Equals(rec.gang, gang) && rec.rank == rank {
        n += 1;
      }
    }
    return n;
  }

  // A generated member of a gang's hierarchy: a name, a body and a character record for his rank. He has never met
  // V (hate 0), so he doesn't hunt V until V crosses him.
  public func NewMember(gang: CName, rank: Int32) -> ref<NemesisRecord> {
    let female = RandRange(0, 100) < RNRules.FemalePercent(gang);
    let id: TweakDBID;
    if !RNChrome.PickRecord(gang, rank, female, id) {
      female = !female;
      if !RNRules.MayJoin(gang, female) || !RNChrome.PickRecord(gang, rank, female, id) {
        RNLog("roster: no character record for " + NameToString(gang) + " rank " + ToString(rank));
        return null;
      }
    }
    let rec = this.NewNemesis(gang, id, n"", female);
    rec.rank = rank;
    return rec;
  }

  public func AddEvent(kind: Int32, gang: CName, other: CName, recId: Int32, otherRecId: Int32, rank: Int32, opt detail: Int32) -> Void {
    let e = new RNEvent();
    e.kind = kind;
    e.time = this.Now();
    e.gang = gang;
    e.other = other;
    e.recId = recId;
    e.otherRecId = otherRecId;
    e.rank = rank;
    e.detail = detail;
    ArrayPush(this.m_events, e);
    while ArraySize(this.m_events) > RNRules.MaxEvents() {
      ArrayErase(this.m_events, 0);
    }
    let lc = RNLivingCity.Get(this.GetGameInstance());
    if IsDefined(lc) {
      lc.OnEvent(e);
    }
    this.m_eventsSincePrune += 1;
    if this.m_eventsSincePrune >= 20 {
      this.PruneDead();
    }
  }

  // Off-screen deaths pile up. The dead are forgotten once nothing points at them: kept if V knew them (hate > 0)
  // or the news still mentions them.
  // Saves from before the Mox became women only: any man still holding a Mox place leaves the hierarchy quietly
  // (died off-screen, no news). His seat opens like any other and a woman steps up. V's own crew are not the gang's.
  private func RetireBarredMembers() -> Void {
    let now = this.Now();
    for r in this.m_records {
      if r.alive && !r.IsSpike() && !r.crew && !RNRules.MayJoin(r.gang, r.female) {
        r.alive = false;
        r.state = RNState.Dead();
        r.fate = RNFate.DiedOffscreen();
        r.seatHeldUntil = now + RNStoryRules.VacancyHours() * RNRules.Hour();
        RNLog("hierarchy: " + r.Name() + " leaves the " + RNRules.FactionName(r.gang) + " (women only)");
      }
    }
  }

  public func PruneDead() -> Void {
    this.m_eventsSincePrune = 0;
    // Everyone the news mentions, gathered once (a native ArrayContains per record instead of a scan of the feed).
    let inNews: array<Int32>;
    for e in this.m_events {
      ArrayPush(inNews, e.recId);
      ArrayPush(inNews, e.otherRecId);
    }
    let i = ArraySize(this.m_records) - 1;
    let removed = 0;
    while i >= 0 {
      let r = this.m_records[i];
      // A story with V (the FALLEN list, heirs) keeps them too.
      if !r.alive && !r.IsSpike() && r.hate == 0 && ArraySize(r.story) == 0 && !ArrayContains(inNews, r.id) {
        ArrayErase(this.m_records, i);
        removed += 1;
      }
      i -= 1;
    }
    if removed > 0 {
      RNLog("pruned " + ToString(removed) + " forgotten dead");
    }
  }

  // The newest event, or null.
  public func LastEvent() -> ref<RNEvent> {
    let n = ArraySize(this.m_events);
    return n > 0 ? this.m_events[n - 1] : null;
  }

  public func Events() -> array<ref<RNEvent>> {
    return this.m_events;
  }

  public func Density() -> Int32 { return this.m_density; }
  public func CycleDensity() -> Void { this.m_density = (this.m_density + 1) % 3; }
  // How long the gaps between hunts, events and street groups are, compared with normal.
  public func GapFactor() -> Float {
    if this.m_density == 1 { return RNData.Float("Density.LowGap", 2.0); }
    if this.m_density == 2 { return RNData.Float("Density.HighGap", 0.6); }
    return 1.0;
  }
  public func DensityName() -> String {
    if this.m_density == 1 { return "LOW"; }
    if this.m_density == 2 { return "HIGH"; }
    return "NORMAL";
  }
  public func HeatPaceName() -> String {
    if this.m_heatPace == 1 { return "FAST"; }
    if this.m_heatPace == 2 { return "SLOW"; }
    return "NORMAL";
  }
  // How many heat units (a thousandth of the bar) one point of gain or cooling is worth: 1000 / the setting's bar size
  // (fast 100 -> 10, normal 500 -> 2, slow 1000 -> 1).
  public func HeatMult() -> Int32 {
    return RNHeatRules.UnitsPerPoint(RNHeatRules.BarSize(this.m_heatPace));
  }
  // Bar units per old-scale point of cooling at the current Heat speed (RNHeatRules.CoolUnits).
  public func HeatCoolMult() -> Int32 {
    return RNHeatRules.CoolUnits(this.m_heatPace);
  }
  public func CycleHeatPace() -> Void {
    this.m_heatPace = (this.m_heatPace + 1) % 3;
  }
  public func CycleHuntFreq() -> Void { this.m_huntFreq = (this.m_huntFreq + 1) % 3; }
  public func HuntFreqName() -> String {
    if this.m_huntFreq == 1 { return "FREQUENT"; }
    if this.m_huntFreq == 2 { return "INFREQUENT"; }
    return "NORMAL";
  }
  // The one number behind hunt timing: the cooldown in game minutes and the random window in real minutes.
  public func HuntMinutes() -> Int32 {
    if this.m_huntFreq == 1 { return RNData.Int("Hunts.MinutesFrequent", 5); }
    if this.m_huntFreq == 2 { return RNData.Int("Hunts.MinutesInfrequent", 20); }
    return RNData.Int("Hunts.MinutesNormal", 10);
  }
  // Height of the last outdoor spot V stood on (not saved): a tower's interior is far above it (RNSpawnSpot.InTower).
  private let m_outdoorZ: Float;
  private let m_haveOutdoorZ: Bool;
  public func NoteOutdoorZ(z: Float) -> Void { this.m_outdoorZ = z; this.m_haveOutdoorZ = true; }
  public func OutdoorZ() -> Float { return this.m_outdoorZ; }
  public func HaveOutdoorZ() -> Bool { return this.m_haveOutdoorZ; }
  public func VehiclesOn() -> Bool { return this.m_vehiclesOn; }
  public func ToggleVehicles() -> Void { this.m_vehiclesOn = !this.m_vehiclesOn; }
  public func RomanceOff() -> Bool { return this.m_romanceOff; }
  public func ToggleRomance() -> Void { this.m_romanceOff = !this.m_romanceOff; }
  public func PopupsOff() -> Bool { return this.m_popupsOff; }
  public func TogglePopups() -> Void { this.m_popupsOff = !this.m_popupsOff; }
  public func LastLossRoll() -> Float { return this.m_lastLossRoll; }
  public func SetLastLossRoll(t: Float) -> Void { this.m_lastLossRoll = t; }

  public func FindRecord(id: Int32) -> ref<NemesisRecord> {
    for rec in this.m_records {
      if rec.id == id {
        return rec;
      }
    }
    return null;
  }

  public func Records() -> array<ref<NemesisRecord>> {
    return this.m_records;
  }

  public func DumpRecords() -> Void {
    RNLog(ToString(ArraySize(this.m_records)) + " records:");
    for rec in this.m_records {
      RNLog("  " + rec.Describe());
    }
  }

  public func ClearRecords() -> Void {
    ArrayClear(this.m_records);
    ArrayClear(this.m_liveEntities);
    ArrayClear(this.m_liveRecordIds);
    this.m_lastLossRoll = 0.0;
    ArrayClear(this.m_events);
    RNLog("records cleared (the hierarchies are generated again on the next tick)");
  }

  // ---- live entities ----

  public func LinkEntity(entityId: EntityID, recordId: Int32) -> Void {
    ArrayPush(this.m_liveEntities, EntityID.GetHash(entityId));
    ArrayPush(this.m_liveRecordIds, recordId);
  }

  public func UnlinkEntity(entityId: EntityID) -> Void {
    let hash = EntityID.GetHash(entityId);
    let i = ArraySize(this.m_liveEntities) - 1;
    while i >= 0 {
      if this.m_liveEntities[i] == hash {
        ArrayErase(this.m_liveEntities, i);
        ArrayErase(this.m_liveRecordIds, i);
      }
      i -= 1;
    }
  }

  // Whether this record has a live entity in the world right now.
  public func IsLive(recId: Int32) -> Bool {
    return ArrayContains(this.m_liveRecordIds, recId);
  }

  public func RecordForEntity(entityId: EntityID) -> ref<NemesisRecord> {
    let hash = EntityID.GetHash(entityId);
    let i = 0;
    while i < ArraySize(this.m_liveEntities) {
      if this.m_liveEntities[i] == hash {
        return this.FindRecord(this.m_liveRecordIds[i]);
      }
      i += 1;
    }
    return null;
  }

  // True the first time it's asked about this hash, false afterwards (keeps the newest 256).
  public func FirstTime(hash: Uint32) -> Bool {
    if ArrayContains(this.m_seenOnce, hash) {
      return false;
    }
    ArrayPush(this.m_seenOnce, hash);
    if ArraySize(this.m_seenOnce) > 256 {
      ArrayErase(this.m_seenOnce, 0);
    }
    return true;
  }

  // ---- what V did ----

  public func NoteHitByV(target: EntityID, opt cause: Int32, opt certain: Bool) -> Void {
    let hash = EntityID.GetHash(target);
    let code = cause + (certain ? 100 : 0);
    let i = ArrayFindFirst(this.m_hitByV, hash);
    if i >= 0 {
      // Damage over time and the like (cause 0) doesn't overwrite how V actually hurt him.
      if cause > 0 || certain {
        this.m_hitCause[i] = code;
      }
      return;
    }
    ArrayPush(this.m_hitByV, hash);
    ArrayPush(this.m_hitCause, code);
    if ArraySize(this.m_hitByV) > 64 {
      ArrayErase(this.m_hitByV, 0);
      ArrayErase(this.m_hitCause, 0);
    }
  }

  // How V last hurt him (RNCause), 0 if unknown.
  public func HitCause(target: EntityID) -> Int32 {
    let hash = EntityID.GetHash(target);
    let i = ArrayFindFirst(this.m_hitByV, hash);
    return i >= 0 ? this.m_hitCause[i] % 100 : 0;
  }

  // V's last hit left no doubt (a takedown kill, a headshot, an explosion): no need to check the body.
  public func HitCertain(target: EntityID) -> Bool {
    let hash = EntityID.GetHash(target);
    let i = ArrayFindFirst(this.m_hitByV, hash);
    if i < 0 {
      return false;
    }
    let code = this.m_hitCause[i];
    return code >= 100 || RNCause.IsCertain(code % 100);
  }

  public func WasHitByV(target: EntityID) -> Bool {
    return ArrayContains(this.m_hitByV, EntityID.GetHash(target));
  }
}

// A short message in the middle-top of the screen (the game's own on-screen message widget). While any menu is open
// the message waits and is shown once V is back in the world (play test 00:08: messages played behind the menu).
// A text message notice: "Text from X" first, or under a faction header ("Valentinos:" then the text).
public func RNIsText(msg: String) -> Bool {
  return StrBeginsWith(msg, "Text from ") || StrContains(msg, ":\nText from ") || StrContains(msg, ":\nText: ");
}

// A notice that starts with the gang it is about as a header line (owner 13:58): "Tyger Claws:" then the news.
public func RNNotifyGang(game: GameInstance, gang: CName, msg: String) -> Void {
  RNNotify(game, RNRules.FactionName(gang) + ":\n" + msg);
}

public func RNNotify(game: GameInstance, msg: String) -> Void {
  RNLog("notify: " + msg);
  let core = RealNRAGESystem.Get(game);
  if IsDefined(core) && core.PopupsOff() && RNIsText(msg) {
    return;
  }
  if IsDefined(core) && (RNInMenu(game) || core.HasQueuedNotices() || core.NoticeBusy()) {
    core.QueueNotice(msg);
    return;
  }
  RNShowNotice(game, msg);
}

// A notice about what is happening to V right now, always shown whatever else is queued (see
// RealNRAGESystem.ShowUrgent): interrogation results (talks / won't talk / what they gave up, recruit answers, jack-in
// outcomes) and backup calls (a gang calling for backup, V's crew answering V's call). Popups-off only mutes texts.
public func RNNotifyGangUrgent(game: GameInstance, gang: CName, msg: String) -> Void {
  RNNotifyUrgent(game, RNRules.FactionName(gang) + ":\n" + msg);
}

public func RNNotifyUrgent(game: GameInstance, msg: String) -> Void {
  RNLog("notify (urgent): " + msg);
  let core = RealNRAGESystem.Get(game);
  if !IsDefined(core) {
    RNShowNotice(game, msg);
    return;
  }
  core.ShowUrgent(msg);
}

public func RNInMenu(game: GameInstance) -> Bool {
  let bb = GameInstance.GetBlackboardSystem(game).Get(GetAllBlackboardDefs().UI_System);
  return IsDefined(bb) && bb.GetBool(GetAllBlackboardDefs().UI_System.IsInMenu);
}

// Breaks a long notice into lines of about 52 characters (at spaces), so it stays a narrow block and never spreads across
// the screen (owner 20:24). Existing line breaks are kept.
public func RNWrap(msg: String) -> String {
  let out = "";
  let rest = msg;
  while StrLen(rest) > 52 {
    let chunk = StrLeft(rest, 52);
    let nl = StrFindFirst(chunk, "\n");
    if nl >= 0 {
      out += StrLeft(rest, nl + 1);
      rest = StrMid(rest, nl + 1);
    } else {
      let sp = StrFindLast(chunk, " ");
      if sp <= 0 {
        sp = 52;
      }
      out += StrLeft(rest, sp) + "\n";
      rest = StrMid(rest, sp + 1);
    }
  }
  return out + rest;
}

public func RNShowNotice(game: GameInstance, msg: String, opt urgent: Bool, opt silent: Bool) -> Void {
  let m: SimpleScreenMessage;
  m.isShown = true;
  m.isInstant = true;
  m.duration = RNNoticeQueue.SecondsFor(msg);
  m.message = RNWrap(msg);
  let core = RealNRAGESystem.Get(game);
  if IsDefined(core) {
    core.NoticeShown(m.duration, m.message, msg, urgent);
  }
  // A text message from someone (owner 20:20): the phone's message sound.
  if RNIsText(msg) && !silent {
    GameInstance.GetAudioSystem(game).Play(n"ui_phone_sms");
  }
  m.type = SimpleMessageType.Undefined;
  GameInstance.GetBlackboardSystem(game)
    .Get(GetAllBlackboardDefs().UI_Notifications)
    .SetVariant(GetAllBlackboardDefs().UI_Notifications.OnscreenMessage, ToVariant(m), true);
}

// The end of our notice's time: fade the game's message widget out (unless a newer notice took over).
public class RNNoticeFade extends DelayCallback {
  public let core: wref<RealNRAGESystem>;
  public let seq: Int32;

  public func Call() -> Void {
    if !IsDefined(this.core) || this.core.NoticeSeq() != this.seq {
      return;
    }
    let c = this.core.NoticeController();
    if IsDefined(c) {
      c.RNFadeOut(this.core.NoticeText());
    }
  }

  public static func FadeOut(root: ref<inkWidget>) -> Void {
    if !IsDefined(root) {
      return;
    }
    root.StopAllAnimations();
    let anim = new inkAnimDef();
    let fade = new inkAnimTransparency();
    fade.SetStartTransparency(root.GetOpacity());
    fade.SetEndTransparency(0.0);
    fade.SetDuration(0.6);
    anim.AddInterpolator(fade);
    root.PlayAnimation(anim);
  }
}

public class RNNoticeKeep extends DelayCallback {
  public let core: wref<RealNRAGESystem>;

  public static func Seconds() -> Float { return 0.25; }

  public func Call() -> Void {
    if IsDefined(this.core) {
      this.core.KeepTick();
    }
  }
}

// Polls until no menu is open, then shows the queued messages one after another.
public class RNNoticeQueue extends DelayCallback {
  public let core: wref<RealNRAGESystem>;

  // Long enough to read: 7 s for a short notice, more for a long one (text messages up to 16 s). The owner 20:20; two
  // more seconds for the long lead texts (owner 16:54, 2026-12-06).
  public static func SecondsFor(msg: String) -> Float {
    // The owner 2026-12-10: still too short, about half as long again (a reading pace of ~8 characters a second).
    let s = 8.0 + Cast<Float>(StrLen(msg)) / 8.0;
    if RNIsText(msg) {
      s += 4.0;
    }
    // Lead and reward notices carry the facts V has to act on, and a fight can bury them (owner 20:19): longer.
    if StrContains(msg, "holes up") || StrContains(msg, "Track them") || StrContains(msg, "lead") || StrContains(msg, "reward") {
      s = MaxF(s, 20.0);
      return ClampF(s, 20.0, 28.0);
    }
    return ClampF(s, 10.0, 24.0);
  }
  public static func PollSeconds() -> Float { return 0.5; }
  public static func MaxQueued() -> Int32 { return 8; }

  public func Call() -> Void {
    if IsDefined(this.core) {
      this.core.FlushNotices();
    }
  }
}
