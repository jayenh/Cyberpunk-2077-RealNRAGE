module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// Jobs in the game's own journal and phone (Phase 5, data layer step 6). Data and script together:
//   data   - realnrage\journal\jobs.journal (tools/assets/journal.py), merged into the game's journal by ArchiveXL: a
//            minor quest per job type and a "Street work" thread under each fixer, with fixed, name-free lines from
//            tools/assets/text/<lang>.json (the game cannot change journal text at run time, spike D5).
//   script - this file switches those entries on and off (JournalManager.ChangeEntryState) and reads V's replies by
//            polling the choice states once a second (Succeeded = picked; the journal's own callbacks never fire).
// What this replaces when Settings > Living City > Journal jobs is on: the bounty-style lead pin (now a quest pin), the
// "holed up at ... Marked on your map" and "Contract taken" notices (now the journal's own new-job toast and tracker),
// and a fixer's job text pop-up (now a phone message with reply choices). Off: everything as before.
// Saved: the journal keeps its own states; this system keeps which job each quest is about and where each fixer's
// thread is, as Int32 only. The pin itself is re-made from the lead's saved hideout on the director's tick.

public abstract class RNJobKind {
  public static func Bounty() -> Int32 { return 1; }
  public static func Lead() -> Int32 { return 2; }
  public static func Contract() -> Int32 { return 3; }
  public static func Hostage() -> Int32 { return 4; }
  public static func Count() -> Int32 { return 4; }

  public static func Name(kind: Int32) -> String {
    switch kind {
      case 1: return "bounty";
      case 2: return "lead";
      case 3: return "contract";
    }
    return "hostage";
  }
}

public abstract class RNJobRules {
  // Offers per fixer thread before it starts over (tools/assets/journal.py SLOTS).
  public static func Slots() -> Int32 { return 6; }
  public static func PollSeconds() -> Float { return 1.0; }

  public static func QuestPath(kind: Int32) -> String { return "quests/minor_quest/rn_job_" + RNJobKind.Name(kind); }
  public static func PhasePath(kind: Int32) -> String { return RNJobRules.QuestPath(kind) + "/main"; }
  public static func ObjectivePath(kind: Int32) -> String { return RNJobRules.PhasePath(kind) + "/go"; }

  // The game's own contact entry for an RNFixer number (1 Regina Jones ... 8 Rogue).
  public static func Contact(fixer: Int32) -> String {
    switch fixer {
      case 1: return "contacts/regina_jones";
      case 2: return "contacts/wakako_okada";
      case 3: return "contacts/sebastian_padre_perez";
      case 4: return "contacts/dino_dinovic";
      case 5: return "contacts/muamar_el_capitan_reyes";
      case 6: return "contacts/mr_hands";
      case 7: return "contacts/dakota_smith";
    }
    return "contacts/rogue";
  }

  public static func Thread(fixer: Int32) -> String { return RNJobRules.Contact(fixer) + "/rn_street_work"; }
  public static func Entry(fixer: Int32, slot: Int32, part: String) -> String {
    return RNJobRules.Thread(fixer) + "/s" + ToString(slot) + "_" + part;
  }
  public static func Choice(fixer: Int32, slot: Int32, yes: Bool) -> String {
    return RNJobRules.Entry(fixer, slot, "reply") + "/s" + ToString(slot) + (yes ? "_yes" : "_no");
  }

  // What an open job does when its person changed outside it (owner 20:43: no time limit, but the target may be dealt
  // with by someone else). 0 keep, 1 done, 2 failed.
  //   bounty, lead, contract: still free and alive -> keep (promoted, demoted, moved hideout: the pin follows);
  //     joined V's crew, or killed by V some other way (another hunt, a street fight) -> done;
  //     dead any other way (rival gang, NCPD, feud, betrayal, off-screen), arrested, or gone -> failed.
  //   hostage (the job is about V's crew member): alive -> keep; dead or gone -> failed.
  public static func Outcome(kind: Int32, exists: Bool, alive: Bool, crew: Bool, fate: Int32) -> Int32 {
    if !exists {
      return 2;
    }
    if kind == RNJobKind.Hostage() {
      return alive ? 0 : 2;
    }
    if alive {
      return crew ? 1 : 0;
    }
    return fate == RNFate.KilledByV() || fate == RNFate.JoinedV() ? 1 : 2;
  }

  // A fixer's word when someone else got to the target first (no names: any target, any fixer).
  public static func BeatenToIt(n: Int32) -> String {
    switch n % 3 {
      case 0: return "Somebody got there before you. Job's off.";
      case 1: return "Target's out of the picture, and not by your hand. No pay this time.";
    }
    return "Word is someone beat you to it. Forget that one.";
  }

  // Fixer offers are capped (owner 20:51: a second job came from the same fixer before the first was done; the mod
  // already has plenty going on). rules.yaml Jobs.*, same defaults here. Times are game time.
  public static func MaxOpen() -> Int32 { return Max(1, RNData.Int("Jobs.MaxOpen", 1)); }
  public static func OfferExpireMinutes() -> Int32 { return Max(1, RNData.Int("Jobs.OfferExpireMinutes", 240)); }
  public static func FixerCooldownHours() -> Int32 { return Max(0, RNData.Int("Jobs.FixerCooldownHours", 3)); }
  public static func GapMinutes() -> Int32 { return Max(0, RNData.Int("Jobs.GapMinutes", 90)); }
  public static func MaxPerDay() -> Int32 { return Max(1, RNData.Int("Jobs.MaxPerDay", 3)); }

  // Whether a fixer may offer a job now. 0 yes; 1 a fixer job is still open (offered and unanswered, or taken and not
  // yet done, failed or dropped); 4 the day's offers are used up; 3 too soon after the last offer from any fixer;
  // 2 this fixer finished or lost a job too recently. idleMin and sinceMin are game minutes.
  public static func Block(open: Int32, today: Int32, sinceMin: Float, fixerIdleMin: Float) -> Int32 {
    if open >= RNJobRules.MaxOpen() {
      return 1;
    }
    if today >= RNJobRules.MaxPerDay() {
      return 4;
    }
    if sinceMin < Cast<Float>(RNJobRules.GapMinutes()) {
      return 3;
    }
    if fixerIdleMin < Cast<Float>(RNJobRules.FixerCooldownHours() * 60) {
      return 2;
    }
    return 0;
  }

  public static func BlockWhy(code: Int32) -> String {
    switch code {
      case 1: return "a fixer job is still open";
      case 2: return "this fixer is resting after the last job";
      case 3: return "too soon after the last offer";
      case 4: return "the day's offers are used up";
    }
    return "free";
  }

  public static func NextSlot(last: Int32) -> Int32 { return last >= RNJobRules.Slots() || last < 1 ? 1 : last + 1; }

  public static func SelfTest() -> Void {
    let failed = 0;
    failed += RNRules.Expect("jobs: objective path", Equals(RNJobRules.ObjectivePath(1), "quests/minor_quest/rn_job_bounty/main/go") ? 1 : 0, 1);
    failed += RNRules.Expect("jobs: choice path", Equals(RNJobRules.Choice(3, 2, true), "contacts/sebastian_padre_perez/rn_street_work/s2_reply/s2_yes") ? 1 : 0, 1);
    failed += RNRules.Expect("jobs: slots wrap", RNJobRules.NextSlot(6) * 10 + RNJobRules.NextSlot(0), 11);
    failed += RNRules.Expect("jobs: next slot", RNJobRules.NextSlot(2), 3);
    failed += RNRules.Expect("jobs: target alive keeps", RNJobRules.Outcome(1, true, true, false, RNFate.Alive()), 0);
    failed += RNRules.Expect("jobs: target joined V", RNJobRules.Outcome(1, true, true, true, RNFate.Alive()), 1);
    failed += RNRules.Expect("jobs: killed by V elsewhere", RNJobRules.Outcome(2, true, false, false, RNFate.KilledByV()), 1);
    failed += RNRules.Expect("jobs: killed by a rival", RNJobRules.Outcome(1, true, false, false, RNFate.KilledInFeud()), 2);
    failed += RNRules.Expect("jobs: arrested", RNJobRules.Outcome(3, true, false, false, RNFate.Arrested()), 2);
    failed += RNRules.Expect("jobs: betrayed", RNJobRules.Outcome(1, true, false, false, RNFate.Betrayed()), 2);
    failed += RNRules.Expect("jobs: record gone", RNJobRules.Outcome(2, false, false, false, RNFate.Alive()), 2);
    failed += RNRules.Expect("jobs: hostage alive in crew", RNJobRules.Outcome(4, true, true, true, RNFate.Alive()), 0);
    failed += RNRules.Expect("jobs: hostage dead", RNJobRules.Outcome(4, true, false, true, RNFate.KilledInFeud()), 2);
    failed += RNRules.Expect("jobs: offer free", RNJobRules.Block(0, 0, 100000.0, 100000.0), 0);
    failed += RNRules.Expect("jobs: one open blocks", RNJobRules.Block(RNJobRules.MaxOpen(), 0, 100000.0, 100000.0), 1);
    failed += RNRules.Expect("jobs: day used up", RNJobRules.Block(0, RNJobRules.MaxPerDay(), 100000.0, 100000.0), 4);
    failed += RNRules.Expect("jobs: gap", RNJobRules.Block(0, 0, Cast<Float>(RNJobRules.GapMinutes()) - 1.0, 100000.0), 3);
    failed += RNRules.Expect("jobs: fixer resting", RNJobRules.FixerCooldownHours() > 0 ? RNJobRules.Block(0, 0, 100000.0, 1.0) : 2, 2);
    if failed == 0 {
      RNLog("journal jobs self-test passed");
    }
  }
}

public class RNJobs extends ScriptableSystem {
  // Per job kind (index kind - 1): the record the open quest is about, 0 if none.
  private persistent let m_open: array<Int32>;
  // Per fixer (index fixer - 1): last slot used, the slot waiting for V's reply and its lead, the accepted slot
  // waiting for payment and its lead.
  private persistent let m_slot: array<Int32>;
  private persistent let m_waitSlot: array<Int32>;
  private persistent let m_waitRec: array<Int32>;
  private persistent let m_jobSlot: array<Int32>;
  private persistent let m_jobRec: array<Int32>;
  // Offer caps (RNJobRules.Block): per fixer, when V's offer was answered, finished or lost and when the waiting offer
  // went out; the last offer from anyone, and the game day and count of offers on it.
  private persistent let m_endAt: array<Float>;
  private persistent let m_waitAt: array<Float>;
  private persistent let m_lastOfferAt: Float;
  private persistent let m_day: Int32;
  private persistent let m_dayCount: Int32;
  private let m_polling: Bool;

  public static func Get(game: GameInstance) -> ref<RNJobs> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Nemesis.RNJobs") as RNJobs;
  }

  public func OnAttach() -> Void {
    this.Fill();
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.Fill();
    this.Poll();
  }

  private func Fill() -> Void {
    while ArraySize(this.m_open) < RNJobKind.Count() {
      ArrayPush(this.m_open, 0);
    }
    while ArraySize(this.m_slot) < 8 {
      ArrayPush(this.m_slot, 0);
      ArrayPush(this.m_waitSlot, 0);
      ArrayPush(this.m_waitRec, 0);
      ArrayPush(this.m_jobSlot, 0);
      ArrayPush(this.m_jobRec, 0);
    }
    while ArraySize(this.m_endAt) < 8 {
      ArrayPush(this.m_endAt, -100000.0);
      ArrayPush(this.m_waitAt, 0.0);
    }
  }

  public func On() -> Bool {
    let lc = RNLivingCity.Get(this.GetGameInstance());
    return IsDefined(lc) && lc.On(RNLC.JournalJobs());
  }

  private func J() -> ref<JournalManager> {
    return GameInstance.GetJournalManager(this.GetGameInstance());
  }

  private func Set(path: String, cls: String, state: gameJournalEntryState, notify: Bool) -> Void {
    this.J().ChangeEntryState(path, cls, state, notify ? JournalNotifyOption.Notify : JournalNotifyOption.DoNotNotify);
  }

  private func State(path: String, cls: String) -> gameJournalEntryState {
    let e = this.J().GetEntryByString(path, cls);
    return IsDefined(e) ? this.J().GetEntryState(e) : gameJournalEntryState.Undefined;
  }

  // Whether the journal patch is there at all (ArchiveXL and RealNRAGE.archive installed).
  public func Loaded() -> Bool {
    return IsDefined(this.J().GetEntryByString(RNJobRules.QuestPath(1), "gameJournalQuest"));
  }

  // ---- job quests ----

  // The quest for a job of this kind about record recId is open and tracked. False when journal jobs are off or
  // missing: the caller then does it the old way (bounty pin, notice).
  public func Open(kind: Int32, recId: Int32) -> Bool {
    this.Fill();
    if !this.On() || !this.Loaded() {
      return false;
    }
    let i = kind - 1;
    let obj = RNJobRules.ObjectivePath(kind);
    if this.m_open[i] == recId && Equals(this.State(obj, "gameJournalQuestObjective"), gameJournalEntryState.Active) {
      return true;
    }
    // A quest that ran before starts over.
    if NotEquals(this.State(RNJobRules.QuestPath(kind), "gameJournalQuest"), gameJournalEntryState.Inactive) {
      this.Quiet(kind);
    }
    this.Set(RNJobRules.QuestPath(kind), "gameJournalQuest", gameJournalEntryState.Active, true);
    this.Set(RNJobRules.PhasePath(kind), "gameJournalQuestPhase", gameJournalEntryState.Active, false);
    this.Set(obj, "gameJournalQuestObjective", gameJournalEntryState.Active, true);
    let e = this.J().GetEntryByString(obj, "gameJournalQuestObjective");
    if IsDefined(e) {
      this.J().TrackEntry(e);
    }
    this.m_open[i] = recId;
    RNLog("journal: " + RNJobKind.Name(kind) + " job open for #" + ToString(recId));
    return true;
  }

  // The record an open job of this kind is about, 0 if none.
  public func OpenRec(kind: Int32) -> Int32 {
    this.Fill();
    return this.m_open[kind - 1];
  }

  // The fixer (1-8) whose job is about recId, 0 if none.
  public func FixerOf(recId: Int32) -> Int32 {
    this.Fill();
    let i = 0;
    while i < ArraySize(this.m_jobRec) {
      if recId != 0 && this.m_jobRec[i] == recId {
        return i + 1;
      }
      i += 1;
    }
    return 0;
  }

  // The job about recId is over without pay: the fixer forgets it (no "paid" text later).
  public func Release(recId: Int32) -> Void {
    let f = this.FixerOf(recId);
    if f > 0 {
      this.m_jobRec[f - 1] = 0;
      this.m_jobSlot[f - 1] = 0;
      this.Ended(f);
    }
  }

  private func Now() -> Float {
    return GameInstance.GetTimeSystem(this.GetGameInstance()).GetGameTimeStamp();
  }

  // A fixer's job or offer is over (paid, lost, passed, ignored or dropped): their rest starts.
  private func Ended(f: Int32) -> Void {
    this.Fill();
    this.m_endAt[f - 1] = this.Now();
  }

  // The fixer of the district V is in (RNFixer.For) or the one who would stand in; 0 if none is met yet.
  public func FixerFor(want: Int32) -> Int32 {
    this.Fill();
    return this.Fixer(want);
  }

  // Why a fixer offer may not go now (RNJobRules.Block); open is the fixer jobs V holds (the Director counts them).
  public func Gate(want: Int32, open: Int32) -> Int32 {
    this.Fill();
    let now = this.Now();
    let day = Cast<Int32>(now / (24.0 * RNRules.Hour()));
    let today = day == this.m_day ? this.m_dayCount : 0;
    let f = this.Fixer(want);
    let idle = f > 0 ? (now - this.m_endAt[f - 1]) / 60.0 : 100000.0;
    return RNJobRules.Block(open, today, (now - this.m_lastOfferAt) / 60.0, idle);
  }

  // A fixer offer went out (any way: phone thread or plain text): counts for the gap and the day.
  public func NoteOffer() -> Void {
    this.Fill();
    let now = this.Now();
    let day = Cast<Int32>(now / (24.0 * RNRules.Hour()));
    if day != this.m_day {
      this.m_day = day;
      this.m_dayCount = 0;
    }
    this.m_dayCount += 1;
    this.m_lastOfferAt = now;
  }

  public func IsOpen(kind: Int32) -> Bool {
    this.Fill();
    return this.m_open[kind - 1] != 0;
  }

  // The job about recId is over: done (V got them) or failed. Quests about anyone else are left alone. True if one
  // was open (the journal's own toast then says so).
  public func Close(recId: Int32, done: Bool) -> Bool {
    this.Fill();
    let closed = false;
    let kind = 1;
    while kind <= RNJobKind.Count() {
      if recId != 0 && this.m_open[kind - 1] == recId {
        let s = done ? gameJournalEntryState.Succeeded : gameJournalEntryState.Failed;
        this.Set(RNJobRules.ObjectivePath(kind), "gameJournalQuestObjective", s, true);
        this.Set(RNJobRules.PhasePath(kind), "gameJournalQuestPhase", s, false);
        this.Set(RNJobRules.QuestPath(kind), "gameJournalQuest", s, true);
        this.m_open[kind - 1] = 0;
        closed = true;
        RNLog("journal: " + RNJobKind.Name(kind) + " job " + (done ? "done" : "failed"));
      }
      kind += 1;
    }
    return closed;
  }

  // Only one lead is tracked at a time: a bounty, lead or contract quest about anyone else goes (play test 19:16:
  // the Lead quest stayed open after a fixer's bounty took over).
  public func OnlyLead(kind: Int32, recId: Int32) -> Void {
    this.Fill();
    let k = RNJobKind.Bounty();
    while k <= RNJobKind.Contract() {
      if k != kind && this.m_open[k - 1] != 0 && this.m_open[k - 1] != recId {
        this.Drop(k);
      }
      k += 1;
    }
  }

  // V dropped the lead on recId (CONTACTS): its job quest goes quietly, and a fixer waiting for V's reply about
  // them stops waiting.
  public func Forget(recId: Int32) -> Void {
    this.Fill();
    let k = RNJobKind.Bounty();
    while k <= RNJobKind.Contract() {
      if recId != 0 && this.m_open[k - 1] == recId {
        this.Drop(k);
      }
      k += 1;
    }
    let f = 0;
    while f < ArraySize(this.m_waitRec) {
      if recId != 0 && this.m_waitRec[f] == recId {
        this.m_waitRec[f] = 0;
        this.m_waitSlot[f] = 0;
        this.m_endAt[f] = this.Now();
      }
      if recId != 0 && this.m_jobRec[f] == recId {
        this.m_jobRec[f] = 0;
        this.m_jobSlot[f] = 0;
        this.m_endAt[f] = this.Now();
      }
      f += 1;
    }
  }

  // V stopped going after them (untracked, or the lead went cold): the quest goes away without a fuss.
  public func Drop(kind: Int32) -> Void {
    this.Fill();
    if this.m_open[kind - 1] != 0 {
      this.Quiet(kind);
      this.m_open[kind - 1] = 0;
      RNLog("journal: " + RNJobKind.Name(kind) + " job dropped");
    }
  }

  private func Quiet(kind: Int32) -> Void {
    this.Set(RNJobRules.ObjectivePath(kind), "gameJournalQuestObjective", gameJournalEntryState.Inactive, false);
    this.Set(RNJobRules.PhasePath(kind), "gameJournalQuestPhase", gameJournalEntryState.Inactive, false);
    this.Set(RNJobRules.QuestPath(kind), "gameJournalQuest", gameJournalEntryState.Inactive, false);
  }

  // A pin for a job: quest-style with journal jobs on, the bounty marker otherwise.
  public static func Pin(journal: Bool) -> MappinData {
    let pin: MappinData;
    if journal {
      pin.mappinType = t"Mappins.QuestStaticMappinDefinition";
      pin.variant = gamedataMappinVariant.DefaultQuestVariant;
    } else {
      pin.mappinType = t"Mappins.DefaultStaticMappin";
      pin.variant = gamedataMappinVariant.BountyHuntVariant;
    }
    pin.active = true;
    pin.visibleThroughWalls = true;
    return pin;
  }

  // ---- fixer threads ----

  // A fixer the player has met (their contact is open in the phone): the district's own, else Regina Jones; 0 if
  // neither, so nobody turns up in the phone before the story brings them in.
  private func Fixer(want: Int32) -> Int32 {
    if Equals(this.State(RNJobRules.Contact(want), "gameJournalContact"), gameJournalEntryState.Active) {
      return want;
    }
    if Equals(this.State(RNJobRules.Contact(1), "gameJournalContact"), gameJournalEntryState.Active) {
      return 1;
    }
    return 0;
  }

  // A gang's bounty passed on by a fixer as a phone message V can answer. False: send it the old way.
  public func Offer(want: Int32, recId: Int32) -> Bool {
    this.Fill();
    if !this.On() || !this.Loaded() {
      return false;
    }
    let f = this.Fixer(want);
    if f == 0 {
      return false;
    }
    let i = f - 1;
    // An offer still unanswered is withdrawn: its reply options go.
    if this.m_waitSlot[i] != 0 {
      this.Set(RNJobRules.Entry(f, this.m_waitSlot[i], "reply"), "gameJournalPhoneChoiceGroup", gameJournalEntryState.Inactive, false);
      this.m_waitSlot[i] = 0;
    }
    let slot = RNJobRules.NextSlot(this.m_slot[i]);
    if slot == 1 && this.m_slot[i] != 0 {
      this.Reset(f);
    }
    if NotEquals(this.State(RNJobRules.Thread(f), "gameJournalPhoneConversation"), gameJournalEntryState.Active) {
      this.Set(RNJobRules.Thread(f), "gameJournalPhoneConversation", gameJournalEntryState.Active, false);
    }
    this.Set(RNJobRules.Entry(f, slot, "offer"), "gameJournalPhoneMessage", gameJournalEntryState.Active, true);
    this.Set(RNJobRules.Entry(f, slot, "reply"), "gameJournalPhoneChoiceGroup", gameJournalEntryState.Active, false);
    this.Set(RNJobRules.Choice(f, slot, true), "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, false);
    this.Set(RNJobRules.Choice(f, slot, false), "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, false);
    this.m_slot[i] = slot;
    this.m_waitSlot[i] = slot;
    this.m_waitRec[i] = recId;
    this.m_waitAt[i] = this.Now();
    RNLog("journal: " + RNFixer.Name(f) + " offers #" + ToString(recId) + " in slot " + ToString(slot));
    this.Poll();
    return true;
  }

  // A thread that ran through every offer is cleared and starts again.
  private func Reset(f: Int32) -> Void {
    let s = 1;
    while s <= RNJobRules.Slots() {
      for part in ["offer", "ok", "pass", "paid"] {
        this.Set(RNJobRules.Entry(f, s, part), "gameJournalPhoneMessage", gameJournalEntryState.Inactive, false);
      }
      this.Set(RNJobRules.Choice(f, s, true), "gameJournalPhoneChoiceEntry", gameJournalEntryState.Inactive, false);
      this.Set(RNJobRules.Choice(f, s, false), "gameJournalPhoneChoiceEntry", gameJournalEntryState.Inactive, false);
      this.Set(RNJobRules.Entry(f, s, "reply"), "gameJournalPhoneChoiceGroup", gameJournalEntryState.Inactive, false);
      s += 1;
    }
  }

  private func Poll() -> Void {
    if this.m_polling {
      return;
    }
    let any = false;
    for w in this.m_waitSlot {
      if w != 0 {
        any = true;
      }
    }
    if !any {
      return;
    }
    this.m_polling = true;
    let cb = new RNJobsPoll();
    cb.jobs = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, RNJobRules.PollSeconds(), false);
  }

  // Once a second while an offer waits: V's tap on a reply sets that choice Succeeded.
  public func Check() -> Void {
    this.m_polling = false;
    let f = 1;
    while f <= 8 {
      let i = f - 1;
      let slot = this.m_waitSlot[i];
      if slot != 0 {
        if Equals(this.State(RNJobRules.Choice(f, slot, true), "gameJournalPhoneChoiceEntry"), gameJournalEntryState.Succeeded) {
          this.m_waitSlot[i] = 0;
          this.Set(RNJobRules.Entry(f, slot, "ok"), "gameJournalPhoneMessage", gameJournalEntryState.Active, true);
          this.m_jobSlot[i] = slot;
          this.m_jobRec[i] = this.m_waitRec[i];
          RNLog("journal: V took " + RNFixer.Name(f) + "'s job");
          NemesisDirector.Get(this.GetGameInstance()).TrackFromPhone(this.m_waitRec[i]);
        } else if Equals(this.State(RNJobRules.Choice(f, slot, false), "gameJournalPhoneChoiceEntry"), gameJournalEntryState.Succeeded) {
          this.m_waitSlot[i] = 0;
          this.Set(RNJobRules.Entry(f, slot, "pass"), "gameJournalPhoneMessage", gameJournalEntryState.Active, true);
          RNLog("journal: V passed on " + RNFixer.Name(f) + "'s job");
          this.Passed(f, this.m_waitRec[i]);
        } else if this.m_waitAt[i] <= 0.0 {
          // An offer from before the caps: its wait starts now.
          this.m_waitAt[i] = this.Now();
        } else if this.Now() - this.m_waitAt[i] >= Cast<Float>(RNJobRules.OfferExpireMinutes()) * 60.0 {
          // Left unanswered too long: the offer lapses as if V passed, without the pass message or any penalty.
          this.m_waitSlot[i] = 0;
          this.Set(RNJobRules.Entry(f, slot, "reply"), "gameJournalPhoneChoiceGroup", gameJournalEntryState.Inactive, false);
          RNLog("journal: " + RNFixer.Name(f) + "'s offer lapsed unanswered");
          this.Passed(f, this.m_waitRec[i]);
        }
      }
      f += 1;
    }
    this.Poll();
  }

  // V passed on the offer or let it lapse: the fixer rests, and the target is a plain lead with no bounty.
  private func Passed(f: Int32, recId: Int32) -> Void {
    this.m_waitRec[f - 1] = 0;
    this.Ended(f);
    NemesisDirector.Get(this.GetGameInstance()).FixerOfferPassed(recId);
  }

  // The gang paid for the job a fixer passed on: the fixer says so in the thread. True if one did.
  public func Paid(recId: Int32) -> Bool {
    this.Fill();
    let f = 1;
    while f <= 8 {
      let i = f - 1;
      if recId != 0 && this.m_jobRec[i] == recId {
        this.Set(RNJobRules.Entry(f, this.m_jobSlot[i], "paid"), "gameJournalPhoneMessage", gameJournalEntryState.Active, true);
        this.m_jobRec[i] = 0;
        this.m_jobSlot[i] = 0;
        this.Ended(f);
        return true;
      }
      f += 1;
    }
    return false;
  }
}

public class RNJobsPoll extends DelayCallback {
  public let jobs: wref<RNJobs>;

  public func Call() -> Void {
    if IsDefined(this.jobs) {
      this.jobs.Check();
    }
  }
}
