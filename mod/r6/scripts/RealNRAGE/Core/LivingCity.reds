module RealNRAGE.Core

import RealNRAGE.Nemesis.*

// Living City (docs/LIVING_CITY.md): the city talks, shows its turf, remembers and reacts. One save-scoped system holds
// every Living City setting and saved number; each feature has its own file under Core/ or Nemesis/ and keeps its rules
// in a pure *Rules class with a SelfTest(), like the rest of the mod. Nothing here is saved as a String.

// Feature switches (one bit each; a set bit means OFF, so a fresh save has everything on).
public abstract class RNLC {
  public static func News() -> Int32 { return 0; }
  public static func Reputation() -> Int32 { return 1; }
  public static func CredPresence() -> Int32 { return 2; }
  public static func Backup() -> Int32 { return 3; }
  public static func BackupNotice() -> Int32 { return 4; }
  public static func Turf() -> Int32 { return 5; }
  public static func Activities() -> Int32 { return 6; }
  public static func Night() -> Int32 { return 7; }
  public static func Wakes() -> Int32 { return 8; }
  public static func Aftermath() -> Int32 { return 9; }
  public static func Recognition() -> Int32 { return 10; }
  public static func Adaptive() -> Int32 { return 11; }
  public static func Contracts() -> Int32 { return 12; }
  public static func NcpdGangs() -> Int32 { return 13; }
  public static func TipOffs() -> Int32 { return 14; }
  public static func Crackdowns() -> Int32 { return 15; }
  public static func CrowdVariety() -> Int32 { return 16; }
  public static func StreetLife() -> Int32 { return 17; }
  public static func JournalJobs() -> Int32 { return 18; }
  public static func Count() -> Int32 { return 19; }

  // 2 to the power f (redscript has no shifts).
  public static func Bit(f: Int32) -> Int32 {
    let b = 1;
    let i = 0;
    while i < f {
      b = b * 2;
      i += 1;
    }
    return b;
  }

  public static func Label(f: Int32) -> String {
    switch f {
      case 0: return "News headlines";
      case 1: return "District reputation";
      case 2: return "Street Cred presence";
      case 3: return "Backup calls";
      case 4: return "Backup notice";
      case 5: return "Turf shows on the street";
      case 6: return "Street activities";
      case 7: return "Night shift";
      case 8: return "Wakes";
      case 9: return "Aftermath scenes";
      case 10: return "Recognition";
      case 11: return "Adaptive tactics";
      case 12: return "Private contracts";
      case 13: return "NCPD and gangs";
      case 14: return "NCPD tip-offs";
      case 15: return "Corp crackdowns";
      case 16: return "Crowd variety";
      case 17: return "Street life";
      case 18: return "Journal jobs";
    }
    return "?";
  }

  public static func Help(f: Int32) -> String {
    switch f {
      case 0: return "Now and then a news headline names a big gang event. Off: the WORLD feed only.";
      case 1: return "Shops and bars in a district treat V by what V did there. Prices move a little.";
      case 2: return "A famous V makes weak gangers run instead of fight.";
      case 3: return "A caller on a fight radios for backup unless V downs them first.";
      case 4: return "The notice that says backup is coming.";
      case 5: return "The gang that holds a district is the one V mostly meets there; litter marks its hideouts.";
      case 6: return "Some street groups stand guard near their hideout instead of just standing about.";
      case 7: return "More gang life at night, less by day.";
      case 8: return "A crew gathers to mourn when a lieutenant dies.";
      case 9: return "V can come across the scene of an off-screen killing, raid or arrest.";
      case 10: return "Harm nobody saw leaves no heat. Off: every harm counts, as before.";
      case 11: return "Survivors fight differently the next time (a shotgun, an escort, an antidote).";
      case 12: return "Ambitious members text V a private job against the one above them.";
      case 13: return "NCPD looks away from paid gangs, raids the rest, and hauls members in.";
      case 14: return "CONTACTS lets V pay NCPD to raid a gang.";
      case 15: return "A gang that fights Arasaka or Militech gets a visit from corp security.";
      case 16: return "Our own gangers avoid the looks the last 20 of their gang used.";
      case 17: return "Street groups smoke, drink and squat while they wait; a hostage kneels; a ganger may give up. Off: they just stand.";
      case 18: return "Leads, bounties, contracts and hostages go in the journal with a quest pin; fixers text bounty jobs to the phone with a reply. Off: the old pin and notices.";
    }
    return "";
  }
}

// What the Living City remembers across saves. Every array has a cap; new fields start at zero or empty.
public class RNLivingCity extends ScriptableSystem {
  // Bit n set: feature n is OFF.
  private persistent let m_off: Int32;

  // LC1a: news pacing. The queue is not saved.
  private persistent let m_lastHeadline: Float;
  private persistent let m_headlineDay: Int32;
  private persistent let m_headlinesToday: Int32;
  private persistent let m_lastScan: Float;
  private persistent let m_lastCat: Int32;

  // Boss fight news (Core/BossNews.reds): headlines waiting for their time (who, gang, where, when), and gangs whose
  // head died in a boss fight and whose heir's headline is still to come.
  private persistent let m_bnRec: array<Int32>;
  private persistent let m_bnGang: array<CName>;
  private persistent let m_bnPlace: array<TweakDBID>;
  private persistent let m_bnDue: array<Float>;
  private persistent let m_bnHeirGang: array<CName>;
  // The dead boss for each of those gangs (record id), named in the heir's first text.
  private persistent let m_bnHeirOld: array<Int32>;

  // LC1b: what each district thinks of V (shops, bars). Capped at 40 districts; the decay clock is saved.
  private persistent let m_repDistrict: array<TweakDBID>;
  private persistent let m_repRespect: array<Int32>;
  private persistent let m_repFear: array<Int32>;
  private persistent let m_repDecayAt: Float;

  // LC2a: who holds each district the game has put V in (by hideouts), and since when (0 = no takeover seen).
  private persistent let m_holdDistrict: array<TweakDBID>;
  private persistent let m_holdGang: array<CName>;
  private persistent let m_holdAt: array<Float>;

  // LC2b: wakes. Not saved (a load cancels them).
  private let m_wakeGang: array<CName>;
  private let m_wakeDue: array<Float>;
  private let m_wakeDead: array<Int32>;
  private let m_wakeByV: array<Bool>;
  private let m_wakeIds: array<EntityID>;
  private let m_wakeActive: Bool;
  private let m_wakeUntil: Float;
  private let m_wakeNow: CName;
  private let m_wakeDeadNow: Int32;
  private let m_wakeVNow: Bool;
  private let m_wakeHostile: Bool;
  private let m_wakeSpot: Vector4;
  private let m_wakeHurt: array<Uint32>;

  // LC2c: aftermath scenes waiting for V, and built ones. Not saved.
  private let m_plans: array<ref<RNScenePlan>>;
  // Litter at held hideouts near V (Nemesis/Props.reds). Not saved.
  private let m_hideoutProps: ref<RNHideoutProps>;

  // LC3a: harm nobody saw waits here per faction (points of fear, capped), and when V was last identified where.
  private persistent let m_unseenGang: array<CName>;
  private persistent let m_unseenPts: array<Int32>;
  private persistent let m_unseenAt: array<Float>;
  private persistent let m_idGang: array<CName>;
  private persistent let m_idDistrict: array<TweakDBID>;
  private persistent let m_idAt: array<Float>;

  // LC3c: one private contract at a time (from = the member who offers it, target = the seat above) and who owes V.
  private persistent let m_conFrom: Int32;
  private persistent let m_conTarget: Int32;
  private persistent let m_conUntil: Float;
  private persistent let m_conPay: Int32;
  private persistent let m_conState: Int32; // 0 none, 1 offered, 2 accepted
  private persistent let m_debtIds: array<Int32>;
  private persistent let m_debtFree: array<Bool>;
  private let m_debtWarned: Int32;

  // LC4a: tip-offs V paid for (hideout ids and when the raid lands). Saved; at most 4.
  private persistent let m_tipHide: array<Int32>;
  private persistent let m_tipAt: array<Float>;

  // LC4b: when each corp last sent a crackdown squad.
  private persistent let m_crackCorp: array<CName>;
  private persistent let m_crackAt: array<Float>;

  // Not saved: looks used by our recent spawns (per gang), and where our street groups stood lately.
  private let m_recentGang: array<CName>;
  private let m_recentLook: array<CName>;
  private let m_spotAt: array<Float>;
  private let m_spots: array<Vector4>;
  // Last story-gate verdict written to the log (not saved), so it is logged only when it changes.
  private let m_storyNote: String;
  private let m_queue: array<ref<RNHeadline>>;
  private let m_text: ref<RNTalkText>;
  private let m_lastReal: Float;

  public static func Get(game: GameInstance) -> ref<RNLivingCity> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Core.RNLivingCity") as RNLivingCity;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    RNLog("living city: switches off mask " + ToString(this.m_off) + ", " + ToString(this.m_headlinesToday) + " headlines today");
    RNLCRules.SelfTest();
    RNRep.SelfTest();
    RNTurfLook.SelfTest();
    RNNight.SelfTest();
    RNContract.SelfTest();
    RNNcpd.SelfTest();
    RNIntelMode.SelfTest();
    RNStreetLifeRules.SelfTest();
    RNPropRules.SelfTest();
    RNJobRules.SelfTest();
    RNGangTrafficRules.SelfTest();
    RNCivBikeRules.SelfTest();
    RNStoryGate.SelfTest();
    RNHeatTextRules.SelfTest();
    RNHuntTexts.SelfTest();
    RNPersonalTexts.SelfTest();
  }

  // ---- switches ----

  public func On(feature: Int32) -> Bool {
    return (this.m_off / RNLC.Bit(feature)) % 2 == 0;
  }

  public func Toggle(feature: Int32) -> Void {
    if this.On(feature) {
      this.m_off += RNLC.Bit(feature);
    } else {
      this.m_off -= RNLC.Bit(feature);
    }
  }

  // ---- the tick (from the Director's tick, every 10 s) ----

  public func Tick(core: ref<RealNRAGESystem>) -> Void {
    this.NewsTick(core);
    this.BossNewsTick(core);
    this.RepDecay(core.Now());
    this.HolderTick(core.Now());
    this.WakeTick(core);
    this.SceneTick(core);
    this.HideoutPropsTick();
    this.ContractExpiry(core);
    this.TipTick(core);
  }

  // ---- LC2b night shift ----

  // Street groups and brawls by the clock: busier at night, quieter by day (percent; 100 normal).
  public func NightPercent() -> Int32 {
    if !this.On(RNLC.Night()) {
      return 100;
    }
    let hour = GameInstance.GetTimeSystem(this.GetGameInstance()).GetGameTime().Hours();
    return RNNight.Percent(hour);
  }

  // A held hideout of the gang 60 to 160 m away and out of sight: the group guards its entrance there.
  public func GuardSpot(gang: CName, player: ref<PlayerPuppet>, out spot: Vector4) -> Bool {
    if !this.On(RNLC.Activities()) || RandRange(0, 100) >= RNNight.GuardPercent() {
      return false;
    }
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let best = 100000.0;
    let found = false;
    for h in turf.Hideouts() {
      if Equals(h.gang, gang) {
        let d = Vector4.Distance(player.GetWorldPosition(), h.Position());
        if d > 60.0 && d < 160.0 && d < best && RNSpawnSpot.OutOfSight(this.GetGameInstance(), player, h.Position()) {
          best = d;
          spot = h.Position();
          found = true;
        }
      }
    }
    if found {
      let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
      let r = nav.FindPointInSphereOnlyHumanNavmesh(spot, 4.0, NavGenAgentSize.Human, false);
      if Equals(r.status, worldNavigationRequestStatus.OK) {
        spot = r.point;
      }
    }
    return found;
  }

  // ---- LC3c private contracts and debts ----

  public func DebtorOf(gang: CName) -> ref<NemesisRecord> {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    for id in this.m_debtIds {
      let r = core.FindRecord(id);
      if IsDefined(r) && r.Active() && Equals(r.gang, gang) {
        return r;
      }
    }
    return null;
  }

  public func HasOpenOffer() -> Bool { return this.m_conState == 1; }
  public func ContractFrom() -> Int32 { return this.m_conFrom; }
  public func ContractTarget() -> Int32 { return this.m_conTarget; }
  public func ContractPay() -> Int32 { return this.m_conPay; }
  public func ContractState() -> Int32 { return this.m_conState; }

  private func ClearContract() -> Void {
    this.m_conFrom = 0;
    this.m_conTarget = 0;
    this.m_conState = 0;
    this.m_conPay = 0;
  }

  private func ContractExpiry(core: ref<RealNRAGESystem>) -> Void {
    if this.m_conState != 0 && core.Now() > this.m_conUntil {
      core.AddEvent(RNEventKind.PrivateContract(), n"", n"", this.m_conFrom, this.m_conTarget, 0, 4);
      RNLog("contract: expired");
      this.ClearContract();
    }
    // Debts end with the debtor.
    let i = ArraySize(this.m_debtIds) - 1;
    while i >= 0 {
      let r = core.FindRecord(this.m_debtIds[i]);
      if !IsDefined(r) || !r.Active() {
        ArrayErase(this.m_debtIds, i);
        ArrayErase(this.m_debtFree, i);
      }
      i -= 1;
    }
  }

  // On the slow world turn: an ambitious, disloyal member offers V a job on the seat above.
  public func ContractTurn(core: ref<RealNRAGESystem>, force: Bool) -> Void {
    if !this.On(RNLC.Contracts()) || this.m_conState != 0 {
      return;
    }
    if !force && RandRange(0, 100) >= RNContract.OfferPercent() {
      return;
    }
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let offerer: ref<NemesisRecord>;
    let target: ref<NemesisRecord>;
    for r in core.Records() {
      if !IsDefined(offerer) && r.Active() && !r.crew && !r.IsSpike() && r.rank >= 1 && r.rank <= 3 && r.state != RNState.Hunting()
        && RNContract.Wants(r.Ambition(), r.Loyalty(), street.FactionStage(r.gang)) {
        for t in core.Records() {
          if !IsDefined(target) && t.Active() && !t.crew && !t.IsSpike() && Equals(t.gang, r.gang) && t.rank == r.rank + 1
            && t.rank < RNRules.MaxRank() && t.state != RNState.Hunting() {
            target = t;
          }
        }
        if IsDefined(target) {
          offerer = r;
        }
      }
    }
    if !IsDefined(offerer) {
      return;
    }
    this.m_conFrom = offerer.id;
    this.m_conTarget = target.id;
    this.m_conState = 1;
    this.m_conPay = RNContract.Pay(target.rank);
    this.m_conUntil = core.Now() + RNContract.OfferHours() * RNRules.Hour();
    if !IsDefined(this.m_text) {
      this.m_text = new RNTalkText();
    }
    let text = RNTalkText.Fill(this.m_text.Pick(RNLines.ContractOffer()), offerer.Nick(), target.Name(), RNRules.Title(target.gang, target.rank), target.gang, n"", "", this.m_conPay);
    core.AddEvent(RNEventKind.PrivateContract(), offerer.gang, n"", offerer.id, target.id, 0, 0);
    RNNotify(this.GetGameInstance(), "Text from " + offerer.Nick() + "\n" + text);
    RNLog("contract: " + offerer.Describe() + " offers " + target.Describe() + " for " + ToString(this.m_conPay));
  }

  // CONTACTS: V takes the job. The target becomes a lead.
  public func AcceptContract(director: ref<NemesisDirector>) -> Bool {
    if this.m_conState != 1 {
      return false;
    }
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let t = core.FindRecord(this.m_conTarget);
    if !IsDefined(t) || !t.Active() {
      this.ClearContract();
      return false;
    }
    t.exposed = true;
    RNSignature.LearnFromLead(t);
    director.AssignHideout(core, t, new Vector4(0.0, 0.0, 0.0, 1.0), false);
    this.m_conState = 2;
    core.AddEvent(RNEventKind.PrivateContract(), t.gang, n"", this.m_conFrom, t.id, 0, 1);
    RNNotify(this.GetGameInstance(), "Contract taken: " + t.Name() + " is on your map.");
    return true;
  }

  public func IgnoreContract() -> Void {
    if this.m_conState == 1 {
      this.ClearContract();
    }
  }

  // The director calls this when V downs or kills someone. Returns true if it was the contract target and nobody saw
  // V (heat must not rise for that kill).
  public func ContractResolve(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, killed: Bool, director: ref<NemesisDirector>) -> Bool {
    if this.m_conState != 2 || rec.id != this.m_conTarget {
      return false;
    }
    let employer = core.FindRecord(this.m_conFrom);
    let seen = this.IdentifiedNow(rec.gang);
    let line = "";
    if !IsDefined(this.m_text) {
      this.m_text = new RNTalkText();
    }
    if !IsDefined(employer) || !employer.Active() {
      this.ClearContract();
      return false;
    }
    if seen {
      core.AddEvent(RNEventKind.PrivateContract(), rec.gang, n"", employer.id, rec.id, 0, 3);
      line = RNTalkText.Fill(this.m_text.Pick(RNLines.ContractDeny()), employer.Nick(), rec.Name(), RNRules.Title(rec.gang, rec.rank), rec.gang, n"", "", 0);
      RNNotify(this.GetGameInstance(), "Text from " + employer.Nick() + "\n" + line);
      RNLog("contract: V was seen, " + employer.Nick() + " denies it");
      this.ClearContract();
      return false;
    }
    GameInstance.GetTransactionSystem(this.GetGameInstance()).GiveMoney(GetPlayer(this.GetGameInstance()), this.m_conPay, n"money");
    core.AddEvent(RNEventKind.PrivateContract(), rec.gang, n"", employer.id, rec.id, 0, 2);
    line = RNTalkText.Fill(this.m_text.Pick(RNLines.ContractThanks()), employer.Nick(), rec.Name(), RNRules.Title(rec.gang, rec.rank), rec.gang, n"", "", 0);
    RNNotify(this.GetGameInstance(), "Text from " + employer.Nick() + "\n" + line + "\n(" + ToString(this.m_conPay) + " eddies)");
    if ArraySize(this.m_debtIds) < RNContract.MaxDebtors() && !ArrayContains(this.m_debtIds, employer.id) {
      ArrayPush(this.m_debtIds, employer.id);
      ArrayPush(this.m_debtFree, true);
    }
    RNLog("contract: done unseen, " + employer.Describe() + " owes V");
    director.ContractStepUp(core, employer);
    this.ClearContract();
    return true;
  }

  // V harmed a debtor: the debt is void.
  public func DebtVoid(recId: Int32) -> Void {
    let i = ArraySize(this.m_debtIds) - 1;
    while i >= 0 {
      if this.m_debtIds[i] == recId {
        ArrayErase(this.m_debtIds, i);
        ArrayErase(this.m_debtFree, i);
      }
      i -= 1;
    }
  }

  // Before a hunt from this gang: a debtor texts V a warning, once per hunt. True if sent (the hunt waits a few minutes).
  public func DebtWarn(gang: CName, hunter: ref<NemesisRecord>) -> Bool {
    if !this.On(RNLC.Contracts()) || this.m_debtWarned == hunter.id {
      return false;
    }
    let d = this.DebtorOf(gang);
    if !IsDefined(d) || d.id == hunter.id {
      return false;
    }
    this.m_debtWarned = hunter.id;
    if !IsDefined(this.m_text) {
      this.m_text = new RNTalkText();
    }
    let line = RNTalkText.Fill(this.m_text.Pick(RNLines.DebtWarning()), d.Nick(), hunter.Name(), RNRules.Title(gang, hunter.rank), gang, n"", "", 0);
    RNNotify(this.GetGameInstance(), "Text from " + d.Nick() + "\n" + line);
    return true;
  }

  public func FreeSitDown(gang: CName) -> Bool {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let i = 0;
    while i < ArraySize(this.m_debtIds) {
      let r = core.FindRecord(this.m_debtIds[i]);
      if IsDefined(r) && Equals(r.gang, gang) && this.m_debtFree[i] {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public func UseFreeSitDown(gang: CName) -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let i = 0;
    while i < ArraySize(this.m_debtIds) {
      let r = core.FindRecord(this.m_debtIds[i]);
      if IsDefined(r) && Equals(r.gang, gang) && this.m_debtFree[i] {
        this.m_debtFree[i] = false;
        return;
      }
      i += 1;
    }
  }

  // ---- LC4a gang-aware NCPD ----

  // Does this gang pay NCPD to look away in this district? Fixed by the district and gang, so it needs no saving.
  public func Paid(gang: CName, district: TweakDBID) -> Bool {
    let idx = 0;
    let all = RNRules.NemesisFactions();
    let i = 0;
    while i < ArraySize(all) {
      if Equals(all[i], gang) {
        idx = i;
      }
      i += 1;
    }
    let h = Cast<Int32>(TDBID.ToNumber(district) % Cast<Uint64>(1000));
    return RNNcpd.IsPaid(gang, (h + 37 * idx) % 100);
  }

  // NCPD at a street brawl: not where either gang pays them, in the districts they ignore, or when an authority is involved.
  public func CopsCome(winner: CName, loser: CName, district: TweakDBID) -> Bool {
    return Equals(this.CopsStayWhy(winner, loser, district), "");
  }

  // Empty when the cops may come; else which rule keeps them away (for the log).
  public func CopsStayWhy(winner: CName, loser: CName, district: TweakDBID) -> String {
    if !this.On(RNLC.NcpdGangs()) {
      return "the NCPD feature is off";
    }
    if RNNcpd.Authority(winner) || RNNcpd.Authority(loser) {
      return "an authority gang is in it (" + NameToString(winner) + " / " + NameToString(loser) + ")";
    }
    if RNNcpd.SafeDistrict(RNStreetSystem.DistrictName(district)) {
      return "safe district " + RNStreetSystem.DistrictName(district);
    }
    if this.Paid(winner, district) {
      return "the " + NameToString(winner) + " have paid the NCPD here";
    }
    if this.Paid(loser, district) {
      return "the " + NameToString(loser) + " have paid the NCPD here";
    }
    return "";
  }

  public func RaidableNow(h: ref<RNHideout>) -> Bool {
    if !this.On(RNLC.NcpdGangs()) || Equals(h.gang, n"") || RNNcpd.Authority(h.gang) {
      return false;
    }
    return !RNNcpd.SafeDistrict(RNStreetSystem.DistrictName(h.district)) && !this.Paid(h.gang, h.district);
  }

  public func NcpdTurn(core: ref<RealNRAGESystem>) -> Void {
    if !this.On(RNLC.NcpdGangs()) {
      return;
    }
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    for h in turf.Hideouts() {
      if this.RaidableNow(h) && RandRange(0, 100) < RNNcpd.RaidPercent() {
        this.DoRaid(core, h, false);
        return;
      }
    }
  }

  public func DoRaid(core: ref<RealNRAGESystem>, h: ref<RNHideout>, tipped: Bool) -> Void {
    let gang = h.gang;
    if Equals(gang, n"") {
      return;
    }
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.Active() && !r.crew && !r.IsSpike() && Equals(r.gang, gang) && r.rank >= 1 && r.rank <= RNNcpd.MaxArrestRank() && r.state != RNState.Hunting() {
        ArrayPush(pool, r);
      }
    }
    let taken: ref<NemesisRecord>;
    if ArraySize(pool) > 0 {
      taken = pool[RandRange(0, ArraySize(pool))];
    }
    h.gang = n"";
    h.changedAt = core.Now();
    for r in core.Records() {
      if r.hideout == h.id && Equals(r.gang, gang) {
        r.hideout = 0;
      }
    }
    core.AddEvent(RNEventKind.Raid(), gang, n"NCPD", IsDefined(taken) ? taken.id : 0, 0, 0, h.id);
    RNNotify(this.GetGameInstance(), "NCPD raided a " + RNRules.FactionName(gang) + " hideout in " + RNStreetSystem.DistrictName(h.district) + ".");
    RNLog("ncpd: raid on hideout #" + ToString(h.id) + (tipped ? " (tipped off by V)" : ""));
    if IsDefined(taken) {
      NemesisDirector.Get(this.GetGameInstance()).RemoveMember(core, taken, RNFate.Arrested());
      core.AddEvent(RNEventKind.Arrest(), gang, n"NCPD", taken.id, 0, taken.rank);
    }
  }

  // Hideouts V can tip NCPD about, nearest to V first (at most 2).
  public func TipTargets() -> array<ref<RNHideout>> {
    let out: array<ref<RNHideout>>;
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) || !this.On(RNLC.TipOffs()) {
      return out;
    }
    let all: array<ref<RNHideout>>;
    for h in RNTurfSystem.Get(this.GetGameInstance()).Hideouts() {
      if this.RaidableNow(h) && !ArrayContains(this.m_tipHide, h.id) {
        ArrayPush(all, h);
      }
    }
    while ArraySize(out) < 2 && ArraySize(all) > 0 {
      let best = 0;
      let bestD = 1000000.0;
      let i = 0;
      while i < ArraySize(all) {
        let d = Vector4.Distance(player.GetWorldPosition(), all[i].Position());
        if d < bestD {
          bestD = d;
          best = i;
        }
        i += 1;
      }
      ArrayPush(out, all[best]);
      ArrayErase(all, best);
    }
    return out;
  }

  public func TipOff(director: ref<NemesisDirector>, hideoutId: Int32) -> Bool {
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let h = turf.FindHideout(hideoutId);
    if !IsDefined(h) || !this.RaidableNow(h) || ArraySize(this.m_tipHide) >= RNNcpd.MaxTips() {
      return false;
    }
    let cost = RNNcpd.TipCost();
    if !director.Pay(cost) {
      RNNotify(this.GetGameInstance(), "Not enough eddies: the tip costs " + ToString(cost) + ".");
      return false;
    }
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    ArrayPush(this.m_tipHide, h.id);
    ArrayPush(this.m_tipAt, core.Now() + RNNcpd.TipHours() * RNRules.Hour());
    core.AddEvent(RNEventKind.TipOff(), h.gang, n"NCPD", 0, 0, 0, h.id);
    RNNotify(this.GetGameInstance(), "Tip sent. NCPD will move on the " + RNRules.FactionName(h.gang) + " hideout within hours.");
    return true;
  }

  private func TipTick(core: ref<RealNRAGESystem>) -> Void {
    let i = ArraySize(this.m_tipHide) - 1;
    while i >= 0 {
      if core.Now() >= this.m_tipAt[i] {
        let h = RNTurfSystem.Get(this.GetGameInstance()).FindHideout(this.m_tipHide[i]);
        ArrayErase(this.m_tipHide, i);
        ArrayErase(this.m_tipAt, i);
        if IsDefined(h) {
          this.DoRaid(core, h, true);
        }
      }
      i -= 1;
    }
  }

  // ---- LC4b corp crackdowns ----

  // On the slow world turn: a gang at war with Arasaka or Militech gets a corp security squad at one of its hideouts
  // (a scene V can walk into: corp guards, gang dead; neutral to V). One per corp per game day.
  public func CrackdownTurn(core: ref<RealNRAGESystem>) -> Void {
    if !this.On(RNLC.Crackdowns()) || ArraySize(this.m_plans) >= RNScene.MaxScenes() {
      return;
    }
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    for war in turf.Wars() {
      let corp = n"";
      let gang = n"";
      if Equals(war.a, n"Arasaka") || Equals(war.a, n"Militech") {
        corp = war.a;
        gang = war.b;
      } else if Equals(war.b, n"Arasaka") || Equals(war.b, n"Militech") {
        corp = war.b;
        gang = war.a;
      }
      if NotEquals(corp, n"") && !RNNcpd.Authority(gang) && !this.CrackedRecently(corp, core.Now()) {
        let list: array<ref<RNHideout>>;
        for h in turf.Hideouts() {
          if Equals(h.gang, gang) {
            ArrayPush(list, h);
          }
        }
        if ArraySize(list) > 0 {
          let h = list[RandRange(0, ArraySize(list))];
          let plan = new RNScenePlan();
          plan.kind = 3;
          plan.gang = corp;
          plan.other = gang;
          plan.pos = h.Position();
          plan.district = h.district;
          plan.at = core.Now();
          ArrayPush(this.m_plans, plan);
          this.NoteCrack(corp, core.Now());
          core.AddEvent(RNEventKind.Crackdown(), corp, gang, 0, 0, 0, 0);
          RNNotify(this.GetGameInstance(), RNRules.FactionName(corp) + " security moved on the " + RNRules.FactionName(gang) + " in " + RNStreetSystem.DistrictName(h.district) + ".");
          RNLog("crackdown: " + RNRules.FactionName(corp) + " on " + RNRules.FactionName(gang) + " in " + RNStreetSystem.DistrictName(h.district));
          return;
        }
      }
    }
  }

  private func CrackedRecently(corp: CName, now: Float) -> Bool {
    let i = 0;
    while i < ArraySize(this.m_crackCorp) {
      if Equals(this.m_crackCorp[i], corp) {
        return now - this.m_crackAt[i] < 24.0 * RNRules.Hour();
      }
      i += 1;
    }
    return false;
  }

  private func NoteCrack(corp: CName, now: Float) -> Void {
    let i = 0;
    while i < ArraySize(this.m_crackCorp) {
      if Equals(this.m_crackCorp[i], corp) {
        this.m_crackAt[i] = now;
        return;
      }
      i += 1;
    }
    ArrayPush(this.m_crackCorp, corp);
    ArrayPush(this.m_crackAt, now);
  }

  // ---- LC3a recognition ----

  // Was V seen by this faction just now? A living member within 45 m whose detection of V is high (spike S2: 0 to 100),
  // or V was identified by them in this district in the last 2 game hours.
  public func IdentifiedNow(gang: CName) -> Bool {
    let game = this.GetGameInstance();
    let now = GameInstance.GetTimeSystem(game).GetGameTimeStamp();
    let district = RNStreetSystem.Get(game).CurrentDistrict();
    let i = 0;
    while i < ArraySize(this.m_idGang) {
      if Equals(this.m_idGang[i], gang) && this.m_idDistrict[i] == district && now - this.m_idAt[i] <= RNRecog.RememberHours() * RNRules.Hour() {
        return true;
      }
      i += 1;
    }
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return true;
    }
    for npc in player.GetNPCsAroundObject(RNRecog.WitnessRange()) {
      if IsDefined(npc) && !npc.IsDead() {
        let rec = TweakDBInterface.GetCharacterRecord(npc.GetRecordID());
        if IsDefined(rec) && Equals(rec.Affiliation().EnumName(), gang) {
          let senses = npc.GetSensesComponent();
          if IsDefined(senses) && senses.GetDetection(player.GetEntityID()) >= RNRecog.SeenAt() {
            this.NoteIdentified(gang, district, now);
            return true;
          }
        }
      }
    }
    return false;
  }

  private func NoteIdentified(gang: CName, district: TweakDBID, now: Float) -> Void {
    ArrayPush(this.m_idGang, gang);
    ArrayPush(this.m_idDistrict, district);
    ArrayPush(this.m_idAt, now);
    while ArraySize(this.m_idGang) > RNRecog.MaxIdentified() {
      ArrayErase(this.m_idGang, 0);
      ArrayErase(this.m_idDistrict, 0);
      ArrayErase(this.m_idAt, 0);
    }
    RNLog("recognition: " + NameToString(gang) + " identified V in " + RNStreetSystem.DistrictName(district));
  }

  // What a harm to a faction counts for: all of it (plus what was pooled) if V was seen, nothing (pooled) if not.
  public func Recognise(gang: CName, fear: Int32, respect: Int32) -> ref<RNHarm> {
    let out = new RNHarm();
    out.fear = fear;
    out.respect = respect;
    if !this.On(RNLC.Recognition()) || !RNRules.IsNemesisFaction(gang) {
      return out;
    }
    let now = GameInstance.GetTimeSystem(this.GetGameInstance()).GetGameTimeStamp();
    // The pool: per faction, expired after 24 game hours.
    let p = -1;
    let i = 0;
    while i < ArraySize(this.m_unseenGang) {
      if Equals(this.m_unseenGang[i], gang) {
        p = i;
      }
      i += 1;
    }
    if p >= 0 && now - this.m_unseenAt[p] > RNRecog.PoolHours() * RNRules.Hour() {
      this.m_unseenPts[p] = 0;
    }
    if this.IdentifiedNow(gang) {
      if p >= 0 && this.m_unseenPts[p] > 0 {
        out.fear += this.m_unseenPts[p];
        RNLog("recognition: " + ToString(this.m_unseenPts[p]) + " pooled points of fear paid out");
        this.m_unseenPts[p] = 0;
      }
      return out;
    }
    if p < 0 {
      ArrayPush(this.m_unseenGang, gang);
      ArrayPush(this.m_unseenPts, 0);
      ArrayPush(this.m_unseenAt, now);
      p = ArraySize(this.m_unseenGang) - 1;
    }
    this.m_unseenPts[p] = Min(RNRecog.PoolCap(), this.m_unseenPts[p] + Max(0, fear));
    this.m_unseenAt[p] = now;
    RNLog("recognition: nobody saw V, " + ToString(fear) + " points pooled for " + NameToString(gang) + " (pool " + ToString(this.m_unseenPts[p]) + ")");
    out.fear = 0;
    out.respect = Max(0, respect);
    return out;
  }

  // ---- LC2c aftermath scenes ----

  // A killing, arrest or hideout change off-screen: half the time a scene is left where it happened, for V to come across.
  private func MaybeScene(e: ref<RNEvent>) -> Void {
    if !this.On(RNLC.Aftermath()) || ArraySize(this.m_plans) >= RNScene.MaxScenes() || RandRange(0, 100) >= RNScene.Percent() {
      return;
    }
    let kind = -1;
    let gang = e.gang;
    let other = e.other;
    let dead = e.recId;
    if e.kind == RNEventKind.FeudKill() {
      kind = 0;
      gang = e.gang;
      other = e.other;
      dead = e.otherRecId;
    } else if e.kind == RNEventKind.Died() {
      kind = 0;
      other = e.gang;
    } else if e.kind == RNEventKind.Arrest() {
      kind = 1;
    } else if e.kind == RNEventKind.HideoutTaken() {
      kind = 2;
    }
    if kind < 0 {
      return;
    }
    // Where: the hideout the event is about, else one of the gang that lost someone.
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let where: ref<RNHideout>;
    if kind == 2 {
      where = turf.FindHideout(e.detail);
    } else {
      let seek = kind == 0 ? other : gang;
      let list: array<ref<RNHideout>>;
      for h in turf.Hideouts() {
        if Equals(h.gang, seek) {
          ArrayPush(list, h);
        }
      }
      if ArraySize(list) > 0 {
        where = list[RandRange(0, ArraySize(list))];
      }
    }
    if !IsDefined(where) {
      return;
    }
    let plan = new RNScenePlan();
    plan.kind = kind;
    plan.gang = gang;
    plan.other = other;
    plan.deadRec = dead;
    plan.pos = where.Position();
    plan.district = where.district;
    plan.at = RealNRAGESystem.Get(this.GetGameInstance()).Now();
    ArrayPush(this.m_plans, plan);
    RNLog("scene planned: kind " + ToString(kind) + " at " + RNStreetSystem.DistrictName(plan.district));
  }

  private func SceneTick(core: ref<RealNRAGESystem>) -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return;
    }
    let now = core.Now();
    let vPos = player.GetWorldPosition();
    let i = ArraySize(this.m_plans) - 1;
    while i >= 0 {
      let plan = this.m_plans[i];
      let d = Vector4.Distance(vPos, plan.pos);
      let over = now - plan.at > RNScene.Hours() * RNRules.Hour();
      if plan.built && (over || d > RNScene.LeaveDistance()) {
        let des = GameInstance.GetDynamicEntitySystem();
        for id in plan.ids {
          des.DeleteEntity(id);
        }
        ArrayErase(this.m_plans, i);
        RNLog("scene gone");
      } else if !plan.built && over {
        ArrayErase(this.m_plans, i);
      } else if !plan.built && d <= RNScene.BuildDistance() && !this.StoryBusy() && !RNInMenu(game) && RNSpawnSpot.OutOfSight(game, player, plan.pos) {
        if NemesisDirector.Get(game).BuildScene(plan, now) {
          plan.built = true;
        } else {
          ArrayErase(this.m_plans, i);
        }
      }
      i -= 1;
    }
  }

  // Held hideouts show their gang: litter at the door while V is near (with Turf shows on the street).
  private func HideoutPropsTick() -> Void {
    let player = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) {
      return;
    }
    if !IsDefined(this.m_hideoutProps) {
      this.m_hideoutProps = new RNHideoutProps();
    }
    this.m_hideoutProps.Tick(this.GetGameInstance(), player, this.On(RNLC.Turf()) && !RNInMenu(this.GetGameInstance()));
  }

  // Dev key (Phase 5 props): an aftermath scene 20 m ahead of V now, a killing, an arrest or a hideout takeover in
  // turn. It goes like any other scene (6 hours, or V 300 m away).
  private let m_devScene: Int32;
  public func DevScene(core: ref<RealNRAGESystem>) -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return;
    }
    let fwd = player.GetWorldForward();
    let plan = new RNScenePlan();
    plan.kind = this.m_devScene % 3;
    this.m_devScene += 1;
    plan.gang = NemesisDirector.Get(game).AngriestFaction(core);
    plan.other = Equals(plan.gang, n"TygerClaws") ? n"Valentinos" : n"TygerClaws";
    plan.pos = player.GetWorldPosition() + new Vector4(fwd.X * 20.0, fwd.Y * 20.0, 0.0, 0.0);
    plan.district = RNStreetSystem.Get(game).CurrentDistrict();
    plan.at = core.Now();
    if NemesisDirector.Get(game).BuildScene(plan, core.Now()) {
      plan.built = true;
      ArrayPush(this.m_plans, plan);
    }
    RNNotify(game, "RealNRAGE (dev): scene kind " + ToString(plan.kind) + " (0 killing, 1 arrest, 2 takeover) 20 m ahead.");
  }

  // ---- LC2b wakes ----

  // A member of rank 2 or higher died: 60% a wake is held 2 to 6 game hours later at a hideout of the gang.
  private func MaybeWake(e: ref<RNEvent>) -> Void {
    if !this.On(RNLC.Wakes()) || ArraySize(this.m_wakeGang) >= 3 {
      return;
    }
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let dead: ref<NemesisRecord>;
    let gang = e.gang;
    let byV = false;
    if e.kind == RNEventKind.Died() {
      dead = core.FindRecord(e.recId);
    } else if e.kind == RNEventKind.FeudKill() {
      dead = core.FindRecord(e.otherRecId);
      gang = e.other;
    } else if e.kind == RNEventKind.Buried() {
      dead = core.FindRecord(e.recId);
      byV = true;
    }
    if !IsDefined(dead) || dead.IsSpike() || dead.rank < 2 || RandRange(0, 100) >= RNWake.Percent() {
      return;
    }
    ArrayPush(this.m_wakeGang, gang);
    ArrayPush(this.m_wakeDue, core.Now() + RandRangeF(RNWake.MinHours(), RNWake.MaxHours()) * RNRules.Hour());
    ArrayPush(this.m_wakeDead, dead.id);
    ArrayPush(this.m_wakeByV, byV);
    RNLog("wake planned for " + dead.Name() + " (" + NameToString(gang) + ")");
  }

  public func IsWakeMember(id: EntityID) -> Bool {
    return this.m_wakeActive && ArrayContains(this.m_wakeIds, id);
  }

  // V hurt a mourner: it counts half again for heat, once per mourner.
  public func OnMournerHurt(id: EntityID) -> Void {
    let h = EntityID.GetHash(id);
    if ArrayContains(this.m_wakeHurt, h) {
      return;
    }
    ArrayPush(this.m_wakeHurt, h);
    RNStreetSystem.Get(this.GetGameInstance()).Shift(this.m_wakeNow, RNStreetRules.FearForKilling() / 2, 0);
    this.TurnWakeHostile(false);
  }

  private func WakeTick(core: ref<RealNRAGESystem>) -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    if !IsDefined(player) {
      return;
    }
    let now = core.Now();
    let vPos = player.GetWorldPosition();
    if this.m_wakeActive {
      let d = Vector4.Distance(vPos, this.m_wakeSpot);
      if now >= this.m_wakeUntil || d > RNWake.LeaveDistance() {
        this.EndWake(core, now >= this.m_wakeUntil || this.m_wakeHostile);
        return;
      }
      if !this.m_wakeHostile && d < RNWake.WatchDistance() {
        let street = RNStreetSystem.Get(game);
        let armed = this.PlayerArmed(player);
        if this.m_wakeVNow || street.FactionStage(this.m_wakeNow) >= 2 || (armed && d < RNWake.ArmedDistance()) {
          this.TurnWakeHostile(true);
        }
      }
      return;
    }
    // Plans: drop the stale, build the first due one when V is near its hideout and can't see it.
    let i = 0;
    while i < ArraySize(this.m_wakeGang) {
      if now - this.m_wakeDue[i] > 24.0 * RNRules.Hour() {
        this.DropWake(i);
      } else if now >= this.m_wakeDue[i] && !this.StoryBusy() && !RNInMenu(game) && !RNSpawnSpot.SafeHere(game, player) {
        if this.BuildWake(core, player, i) {
          this.DropWake(i);
          return;
        }
        i += 1;
      } else {
        i += 1;
      }
    }
  }

  private func DropWake(i: Int32) -> Void {
    ArrayErase(this.m_wakeGang, i);
    ArrayErase(this.m_wakeDue, i);
    ArrayErase(this.m_wakeDead, i);
    ArrayErase(this.m_wakeByV, i);
  }

  private func PlayerArmed(player: ref<PlayerPuppet>) -> Bool {
    let bb = GameInstance.GetBlackboardSystem(this.GetGameInstance()).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    return IsDefined(bb) && bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.UpperBody) == EnumInt(gamePSMUpperBodyStates.Aim);
  }

  private func BuildWake(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, i: Int32) -> Bool {
    let game = this.GetGameInstance();
    let gang = this.m_wakeGang[i];
    let turf = RNTurfSystem.Get(game);
    let vPos = player.GetWorldPosition();
    let best = 100000.0;
    let spot: Vector4;
    let found = false;
    for h in turf.Hideouts() {
      if Equals(h.gang, gang) {
        let d = Vector4.Distance(vPos, h.Position());
        if d >= RNWake.BuildMin() && d <= RNWake.BuildMax() && d < best && RNSpawnSpot.OutOfSight(game, player, h.Position()) {
          best = d;
          spot = h.Position();
          found = true;
        }
      }
    }
    if !found {
      return false;
    }
    let nav = GameInstance.GetNavigationSystem(game);
    let des = GameInstance.GetDynamicEntitySystem();
    let count = RandRange(4, 7);
    let pool: array<TweakDBID>;
    for id in RNChrome.Backup(gang, false) {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(pool, id);
      }
    }
    for id in RNChrome.Backup(gang, true) {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(pool, id);
      }
    }
    if ArraySize(pool) == 0 {
      return false;
    }
    ArrayClear(this.m_wakeIds);
    ArrayClear(this.m_wakeHurt);
    let k = 0;
    while k < count {
      let a = 6.2831 * Cast<Float>(k) / Cast<Float>(count);
      let c = new Vector4(spot.X + CosF(a) * 3.0, spot.Y + SinF(a) * 3.0, spot.Z, 1.0);
      let r = nav.FindPointInSphereOnlyHumanNavmesh(c, 2.0, NavGenAgentSize.Human, false);
      if Equals(r.status, worldNavigationRequestStatus.OK) {
        c = r.point;
      }
      let m = new DynamicEntitySpec();
      m.recordID = pool[RandRange(0, ArraySize(pool))];
      m.position = c;
      m.orientation = Quaternion.BuildFromDirectionVector(Vector4.Normalize(new Vector4(spot.X - c.X, spot.Y - c.Y, 0.0, 0.0)), new Vector4(0.0, 0.0, 1.0, 0.0));
      m.persistState = false;
      m.persistSpawn = false;
      m.tags = [n"RealNRAGE", n"RealNRAGE.Wake"];
      ArrayPush(this.m_wakeIds, des.CreateEntity(m));
      k += 1;
    }
    this.m_wakeActive = true;
    this.m_wakeUntil = core.Now() + RNWake.Hours() * RNRules.Hour();
    this.m_wakeNow = gang;
    this.m_wakeDeadNow = this.m_wakeDead[i];
    this.m_wakeVNow = this.m_wakeByV[i];
    this.m_wakeHostile = false;
    this.m_wakeSpot = spot;
    RNLog("wake: " + ToString(count) + " " + NameToString(gang) + " mourners, " + FloatToStringPrec(best, 0) + " m from V");
    return true;
  }

  private func TurnWakeHostile(news: Bool) -> Void {
    if this.m_wakeHostile {
      return;
    }
    this.m_wakeHostile = true;
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    for id in this.m_wakeIds {
      let npc = GameInstance.FindEntityByID(game, id) as ScriptedPuppet;
      if IsDefined(npc) && !npc.IsDead() {
        npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
        TargetTrackingExtension.InjectThreat(npc, player);
      }
    }
    RNLog("wake: the mourners turned on V");
  }

  private func EndWake(core: ref<RealNRAGESystem>, report: Bool) -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    for id in this.m_wakeIds {
      des.DeleteEntity(id);
    }
    ArrayClear(this.m_wakeIds);
    this.m_wakeActive = false;
    if report {
      core.AddEvent(RNEventKind.Wake(), this.m_wakeNow, n"", this.m_wakeDeadNow, 0, 0, this.m_wakeHostile ? 1 : 0);
    }
    RNLog("wake over (" + (this.m_wakeHostile ? "broken up" : "held") + ")");
  }

  // ---- LC2a turf on the street ----

  // The faction with the most hideouts in the district; none if nobody has one or two tie (the game's own owner stays).
  public func HolderOf(district: TweakDBID) -> CName {
    let turf = RNTurfSystem.Get(this.GetGameInstance());
    let best = n"";
    let bestN = 0;
    let tie = false;
    for f in RNRules.NemesisFactions() {
      let n = 0;
      for h in turf.Hideouts() {
        if Equals(h.gang, f) && h.district == district {
          n += 1;
        }
      }
      if n > bestN {
        bestN = n;
        best = f;
        tie = false;
      } else if n == bestN && n > 0 {
        tie = true;
      }
    }
    return tie ? n"" : best;
  }

  private func HolderTick(now: Float) -> Void {
    let district = RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict();
    if !TDBID.IsValid(district) {
      return;
    }
    let holder = this.HolderOf(district);
    let i = 0;
    while i < ArraySize(this.m_holdDistrict) {
      if this.m_holdDistrict[i] == district {
        if NotEquals(this.m_holdGang[i], holder) {
          // A takeover: the new holder's share ramps up over a day. Losing the district outright just clears it.
          this.m_holdAt[i] = NotEquals(holder, n"") ? now : 0.0;
          RNLog("turf: " + RNStreetSystem.DistrictName(district) + " is now held by " + NameToString(holder));
          this.m_holdGang[i] = holder;
        }
        return;
      }
      i += 1;
    }
    if ArraySize(this.m_holdDistrict) < 40 {
      ArrayPush(this.m_holdDistrict, district);
      ArrayPush(this.m_holdGang, holder);
      ArrayPush(this.m_holdAt, 0.0);
    }
  }

  // Percent of our spawns here that belong to the holder.
  public func HolderShare(district: TweakDBID, now: Float) -> Int32 {
    let i = 0;
    while i < ArraySize(this.m_holdDistrict) {
      if this.m_holdDistrict[i] == district {
        return RNTurfLook.Share(this.m_holdAt[i], now);
      }
      i += 1;
    }
    return RNTurfLook.Share(0.0, now);
  }

  // Which of the factions the game puts here our street group (or car) belongs to: the holder most of the time.
  public func PickGang(here: array<CName>, now: Float) -> CName {
    let district = RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict();
    let fallback = here[RandRange(0, ArraySize(here))];
    if !this.On(RNLC.Turf()) || !TDBID.IsValid(district) {
      return fallback;
    }
    let holder = this.HolderOf(district);
    if Equals(holder, n"") || !RNRules.IsNemesisFaction(holder) {
      return fallback;
    }
    if RandRange(0, 100) < this.HolderShare(district, now) {
      return holder;
    }
    let others: array<CName>;
    for g in here {
      if NotEquals(g, holder) {
        ArrayPush(others, g);
      }
    }
    return ArraySize(others) > 0 ? others[RandRange(0, ArraySize(others))] : holder;
  }

  // Looks the last 20 spawns of this gang used: new ones avoid them (the same faces are what made the crowds feel stale).
  public func RecentLooks(gang: CName) -> array<CName> {
    let out: array<CName>;
    if !this.On(RNLC.CrowdVariety()) {
      return out;
    }
    let i = 0;
    while i < ArraySize(this.m_recentGang) {
      if Equals(this.m_recentGang[i], gang) {
        ArrayPush(out, this.m_recentLook[i]);
      }
      i += 1;
    }
    return out;
  }

  public func RememberLook(gang: CName, look: CName) -> Void {
    if !this.On(RNLC.CrowdVariety()) || Equals(look, n"") {
      return;
    }
    ArrayPush(this.m_recentGang, gang);
    ArrayPush(this.m_recentLook, look);
    let mine = 0;
    for g in this.m_recentGang {
      if Equals(g, gang) {
        mine += 1;
      }
    }
    let i = 0;
    while mine > RNTurfLook.RecentLooks() && i < ArraySize(this.m_recentGang) {
      if Equals(this.m_recentGang[i], gang) {
        ArrayErase(this.m_recentGang, i);
        ArrayErase(this.m_recentLook, i);
        mine -= 1;
      } else {
        i += 1;
      }
    }
  }

  // The same corner is not used twice within 30 game minutes.
  public func SpotFree(spot: Vector4, now: Float) -> Bool {
    let i = 0;
    while i < ArraySize(this.m_spots) {
      if now - this.m_spotAt[i] > RNTurfLook.SpotMinutes() * 60.0 {
        ArrayErase(this.m_spots, i);
        ArrayErase(this.m_spotAt, i);
      } else {
        if Vector4.Distance2D(this.m_spots[i], spot) < RNTurfLook.SpotRadius() {
          return false;
        }
        i += 1;
      }
    }
    return true;
  }

  public func NoteSpot(spot: Vector4, now: Float) -> Void {
    ArrayPush(this.m_spots, spot);
    ArrayPush(this.m_spotAt, now);
    if ArraySize(this.m_spots) > 12 {
      ArrayErase(this.m_spots, 0);
      ArrayErase(this.m_spotAt, 0);
    }
  }

  // Q9 (owner 10:10): no hostile spawns, hunts or mod events while V is actually on a main-story or side-quest
  // objective (gigs, street stories and NCPD jobs are fine). A quest that is only tracked as "go here to start the next
  // mission" does not count: the tracked objective's nearest marker is far away (RNStoryGate.StartFarMetres), or the
  // quest is not active yet. Spike S8: the tracked quest's type can be read. Unverified in game.
  public func StoryBusy() -> Bool {
    let jm = GameInstance.GetJournalManager(this.GetGameInstance());
    let e = jm.GetTrackedEntry();
    if !IsDefined(e) {
      return false;
    }
    let walk: wref<JournalEntry> = e;
    let n = 0;
    while IsDefined(walk) && n < 8 {
      let q = walk as JournalQuest;
      if IsDefined(q) {
        // RealNRAGE's own job quests (Nemesis/Journal.reds) are not the story: going after a lead must not hold
        // the lead's own camp back.
        if StrBeginsWith(q.GetId(), "rn_job_") {
          return false;
        }
        let t = q.GetType();
        if !(Equals(t, gameJournalQuestType.MainQuest) || Equals(t, gameJournalQuestType.SideQuest) || Equals(t, gameJournalQuestType.MinorQuest)) {
          return false;
        }
        if NotEquals(jm.GetEntryState(q), gameJournalEntryState.Active) {
          return false;
        }
        // Busy only when the tracked objective's marker is known to be close. A distance of 0 or less means the game
        // has no usable marker (a timed "meet them tomorrow evening" objective read as busy for a whole play test,
        // 22:21, with its marker 2.2 km off), and an entry that is not an objective can't be measured: neither holds
        // anything back.
        let obj = e as JournalQuestObjective;
        let d = IsDefined(obj) ? jm.GetDistanceToNearestMappin(obj) : -1.0;
        let busy = RNStoryGate.Busy(d);
        this.StoryNote(q.GetId(), d, busy);
        return busy;
      }
      walk = jm.GetParentEntry(walk);
      n += 1;
    }
    return false;
  }

  private func StoryNote(questId: String, d: Float, busy: Bool) -> Void {
    let note = questId + (busy ? " holds" : " free");
    if NotEquals(note, this.m_storyNote) {
      this.m_storyNote = note;
      RNLog("story gate: tracked " + questId + ", marker " + (d > 0.0 ? ToString(Cast<Int32>(d)) + " m" : "unknown")
        + (busy ? ", V is on it: hunts, camps, backup and bikes wait" : ", too far or unknown: nothing held back"));
    }
  }

  // ---- LC1b district reputation ----

  private func RepIndex(district: TweakDBID, create: Bool) -> Int32 {
    if !TDBID.IsValid(district) {
      return -1;
    }
    let i = 0;
    while i < ArraySize(this.m_repDistrict) {
      if this.m_repDistrict[i] == district {
        return i;
      }
      i += 1;
    }
    if !create || ArraySize(this.m_repDistrict) >= RNRep.MaxDistricts() {
      return -1;
    }
    ArrayPush(this.m_repDistrict, district);
    ArrayPush(this.m_repRespect, 0);
    ArrayPush(this.m_repFear, 0);
    return ArraySize(this.m_repDistrict) - 1;
  }

  public func AddRep(district: TweakDBID, respect: Int32, fear: Int32) -> Void {
    if !this.On(RNLC.Reputation()) {
      return;
    }
    let i = this.RepIndex(district, true);
    if i < 0 {
      return;
    }
    this.m_repRespect[i] = RNRules.Clamp(this.m_repRespect[i] + respect, -100, 100);
    this.m_repFear[i] = RNRules.Clamp(this.m_repFear[i] + fear, 0, 100);
    RNLog("reputation: " + RNStreetSystem.DistrictName(district) + " respect " + ToString(this.m_repRespect[i]) + " fear " + ToString(this.m_repFear[i]));
  }

  public func RepRespect(district: TweakDBID) -> Int32 {
    let i = this.RepIndex(district, false);
    return i < 0 ? 0 : this.m_repRespect[i];
  }

  public func RepFear(district: TweakDBID) -> Int32 {
    let i = this.RepIndex(district, false);
    return i < 0 ? 0 : this.m_repFear[i];
  }

  // What a district's shops charge V relative to the usual (1.0).
  public func PriceFactor(district: TweakDBID) -> Float {
    if !this.On(RNLC.Reputation()) {
      return 1.0;
    }
    let f = RNRep.PriceFactor(this.RepRespect(district), this.RepFear(district));
    // A debtor's turf charges V a tenth less.
    if this.On(RNLC.Contracts()) && ArraySize(this.m_debtIds) > 0 {
      let holder = this.HolderOf(district);
      if NotEquals(holder, n"") && this.DebtorOf(holder) != null {
        f = f * RNContract.DebtPriceFactor();
      }
    }
    return f;
  }

  // The WORLD page's one line.
  public func RepLine(district: TweakDBID) -> String {
    return RNStreetSystem.DistrictName(district) + ": " + RNRep.Word(this.RepRespect(district), this.RepFear(district));
  }

  private func RepDecay(now: Float) -> Void {
    if this.m_repDecayAt == 0.0 {
      this.m_repDecayAt = now;
      return;
    }
    let step = RNRep.DecayHours() * RNRules.Hour();
    let n = 0;
    while now - this.m_repDecayAt >= step && n < 40 {
      this.m_repDecayAt += step;
      n += 1;
      let i = 0;
      while i < ArraySize(this.m_repDistrict) {
        this.m_repRespect[i] = RNRep.TowardZero(this.m_repRespect[i]);
        this.m_repFear[i] = RNRep.TowardZero(this.m_repFear[i]);
        i += 1;
      }
    }
  }

  // The feed events that change a district's mind, at V's current district.
  public func OnEvent(e: ref<RNEvent>) -> Void {
    this.MaybeWake(e);
    this.MaybeScene(e);
    let district = RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict();
    if e.kind == RNEventKind.Job() {
      this.AddRep(district, 3, 0);
    } else if e.kind == RNEventKind.HideoutCleared() {
      this.AddRep(district, 3, 2);
    } else if e.kind == RNEventKind.Hostage() && e.detail == 1 {
      this.AddRep(district, 5, 0);
    }
  }

  // V downed someone for good in the district: a ganger (fear), a named member (fear, a little less respect), a civilian
  // (a lot less respect and some fear). Only things V did.
  public func NoteDowned(named: Bool, civilian: Bool) -> Void {
    let district = RNStreetSystem.Get(this.GetGameInstance()).CurrentDistrict();
    if civilian {
      this.AddRep(district, -6, 3);
    } else if named {
      this.AddRep(district, -1, 4);
    } else {
      this.AddRep(district, 0, 2);
    }
  }

  // ---- LC1a news ----

  // Reads the feed for events newer than the last look, queues the ones that make news, and shows at most one headline
  // when the pacing allows (RNLCRules.NewsGapHours / NewsPerDay).
  private func NewsTick(core: ref<RealNRAGESystem>) -> Void {
    let now = core.Now();
    if this.m_lastScan == 0.0 {
      // First look in this save: nothing older than now is news.
      this.m_lastScan = now;
      return;
    }
    let newest = this.m_lastScan;
    for e in core.Events() {
      if e.time > this.m_lastScan {
        newest = MaxF(newest, e.time);
        if e.kind == RNEventKind.StepUp() && e.rank >= RNRules.MaxRank() {
          this.OnNewHead(core, e);
        }
        if this.On(RNLC.News()) {
          this.Consider(core, e, now);
        }
      }
    }
    this.m_lastScan = newest;
    if !this.On(RNLC.News()) {
      ArrayClear(this.m_queue);
      return;
    }
    // Stale ones go.
    let i = ArraySize(this.m_queue) - 1;
    while i >= 0 {
      if now - this.m_queue[i].at > RNLCRules.NewsStaleHours() * RNRules.Hour() {
        ArrayErase(this.m_queue, i);
      }
      i -= 1;
    }
    if ArraySize(this.m_queue) == 0 {
      return;
    }
    let day = FloorF(now / (24.0 * RNRules.Hour()));
    if day != this.m_headlineDay {
      this.m_headlineDay = day;
      this.m_headlinesToday = 0;
    }
    let real = EngineTime.ToFloat(GameInstance.GetEngineTime(this.GetGameInstance()));
    if this.m_headlinesToday >= RNLCRules.NewsPerDay() || now - this.m_lastHeadline < RNLCRules.NewsGapHours() * RNRules.Hour()
      || (this.m_lastReal > 0.0 && real - this.m_lastReal < 240.0) {
      return;
    }
    this.m_lastReal = real;
    // The newest one first.
    let h = this.m_queue[ArraySize(this.m_queue) - 1];
    ArrayErase(this.m_queue, ArraySize(this.m_queue) - 1);
    this.Publish(core, h);
    this.m_lastHeadline = now;
    this.m_headlinesToday += 1;
  }

  private func Consider(core: ref<RealNRAGESystem>, e: ref<RNEvent>, now: Float) -> Void {
    // A head whose boss fight news is waiting: that headline tells it, not a second one.
    if ArrayContains(this.m_bnRec, e.recId) && (e.kind == RNEventKind.Died() || e.kind == RNEventKind.KilledByV()) {
      return;
    }
    let h = RNNews.FromEvent(core, RNTurfSystem.Get(this.GetGameInstance()), e);
    if !IsDefined(h) {
      return;
    }
    h.at = now;
    ArrayPush(this.m_queue, h);
    while ArraySize(this.m_queue) > RNLCRules.NewsQueue() {
      ArrayErase(this.m_queue, 0);
    }
  }

  public func Publish(core: ref<RealNRAGESystem>, h: ref<RNHeadline>) -> Void {
    if !IsDefined(this.m_text) {
      this.m_text = new RNTalkText();
    }
    let street = RNStreetSystem.Get(this.GetGameInstance());
    // A different template from last time: the pick remembers recent lines of the same pool.
    let idx = this.m_text.PickIndex(h.cat);
    if idx < 0 {
      return;
    }
    // The headline goes into the WORLD feed in full (owner 2026-12-10), and the pop-up is built from that same entry,
    // so the two always read the same.
    core.AddEvent(RNEventKind.Headline(), h.gang, h.other, h.who, street.FactionStage(h.gang) >= 3 ? 1 : 0, h.rank,
      h.cat * 1000 + idx);
    let e = core.LastEvent();
    if !IsDefined(e) || e.kind != RNEventKind.Headline() {
      return;
    }
    e.place = h.place;
    let text = RNNews.Render(core, e);
    if StrLen(text) == 0 {
      return;
    }
    RNLog("news: " + text);
    RNNotify(this.GetGameInstance(), "N54 NEWS:\n" + text);
    this.m_lastCat = h.cat;
  }

  // ---- boss fight news (Core/BossNews.reds) ----

  // The Director, when a boss fight ends: the headline comes Boss.NewsDelayGameHours later.
  public func QueueBossNews(core: ref<RealNRAGESystem>, recId: Int32, gang: CName, place: TweakDBID) -> Void {
    if RNBossNews.Cat(RNBossNews.Survived(), gang) == 0 || ArrayContains(this.m_bnRec, recId) {
      return;
    }
    ArrayPush(this.m_bnRec, recId);
    ArrayPush(this.m_bnGang, gang);
    ArrayPush(this.m_bnPlace, place);
    ArrayPush(this.m_bnDue, core.Now() + RNBossNews.DelayHours() * RNRules.Hour());
    while ArraySize(this.m_bnRec) > 13 {
      ArrayErase(this.m_bnRec, 0);
      ArrayErase(this.m_bnGang, 0);
      ArrayErase(this.m_bnPlace, 0);
      ArrayErase(this.m_bnDue, 0);
    }
    RNLog("boss news: queued for " + NameToString(gang) + " #" + ToString(recId) + " in " + RNBossNews.PlaceName(place)
      + ", due in " + FloatToStringPrec(RNBossNews.DelayHours(), 2) + " game hours");
  }

  // Headlines whose time has come: the head's fate decides which kind. A kill V never confirmed waits until it is
  // settled (the survival roll), so the news never gets it wrong.
  private func BossNewsTick(core: ref<RealNRAGESystem>) -> Void {
    let now = core.Now();
    let i = ArraySize(this.m_bnRec) - 1;
    while i >= 0 {
      if now >= this.m_bnDue[i] {
        let rec = core.FindRecord(this.m_bnRec[i]);
        let kind = 0;
        let done = !IsDefined(rec);
        if IsDefined(rec) {
          if !rec.alive {
            kind = RNBossNews.Killed();
          } else if !rec.Pending() {
            kind = RNBossNews.Survived();
          } else if now - this.m_bnDue[i] > RNBossNews.WaitHours() * RNRules.Hour() {
            RNLog("boss news: dropped, " + rec.Name() + "'s fate was never settled");
            done = true;
          }
        }
        if kind > 0 {
          this.PublishBossNews(core, kind, rec, this.m_bnGang[i], this.m_bnPlace[i]);
          if kind == RNBossNews.Killed() {
            this.OnBossDied(core, rec, this.m_bnGang[i]);
          }
          done = true;
        }
        if done {
          ArrayErase(this.m_bnRec, i);
          ArrayErase(this.m_bnGang, i);
          ArrayErase(this.m_bnPlace, i);
          ArrayErase(this.m_bnDue, i);
        }
      }
      i -= 1;
    }
  }

  // A head is really dead after a boss fight: the gang's heat drops (Core/BossRewards.reds), and the heir's news and
  // first text are set up for when someone takes the seat.
  private func OnBossDied(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>, gang: CName) -> Void {
    let street = RNStreetSystem.Get(this.GetGameInstance());
    if IsDefined(street) && RNBossRewards.HeatDropOnDeath() > 0 {
      street.DropHeat(gang, RNBossRewards.HeatDropOnDeath(), "its head died after a boss fight");
      RNLog("boss rewards: " + NameToString(gang) + " heat drops with its head's death, now " + ToString(street.Heat(gang)));
    }
    let at = ArrayFindFirst(this.m_bnHeirGang, gang);
    if at >= 0 {
      this.m_bnHeirOld[at] = rec.id;
      return;
    }
    ArrayPush(this.m_bnHeirGang, gang);
    ArrayPush(this.m_bnHeirOld, rec.id);
  }

  // Someone took a head's seat: news only when the head before them died in a boss fight.
  private func OnNewHead(core: ref<RealNRAGESystem>, e: ref<RNEvent>) -> Void {
    if !ArrayContains(this.m_bnHeirGang, e.gang) {
      return;
    }
    let heir = core.FindRecord(e.recId);
    if !IsDefined(heir) || !heir.alive {
      return;
    }
    let at = ArrayFindFirst(this.m_bnHeirGang, e.gang);
    let oldId = at < ArraySize(this.m_bnHeirOld) ? this.m_bnHeirOld[at] : 0;
    ArrayErase(this.m_bnHeirGang, at);
    if at < ArraySize(this.m_bnHeirOld) {
      ArrayErase(this.m_bnHeirOld, at);
    }
    this.PublishBossNews(core, RNBossNews.Heir(), heir, e.gang, RNNews.PlaceFor(RNTurfSystem.Get(this.GetGameInstance()), e, e.gang));
    // The new head's first word to V names the boss V killed.
    let street = RNStreetSystem.Get(this.GetGameInstance());
    if IsDefined(street) && oldId > 0 {
      street.SendVariant(RNTextKind.HeirText(), heir.id, 0, e.gang, oldId * 1000 + RandRange(0, 5));
    }
  }

  // Shown at once, outside the usual pacing; with the News switch off it goes to the WORLD feed only.
  private func PublishBossNews(core: ref<RealNRAGESystem>, kind: Int32, rec: ref<NemesisRecord>, gang: CName, place: TweakDBID) -> Void {
    let cat = RNBossNews.Cat(kind, gang);
    if cat == 0 || !IsDefined(rec) {
      return;
    }
    if !IsDefined(this.m_text) {
      this.m_text = new RNTalkText();
    }
    let idx = this.m_text.PickIndex(cat);
    if idx < 0 {
      return;
    }
    let street = RNStreetSystem.Get(this.GetGameInstance());
    let named = IsDefined(street) && street.FactionStage(gang) >= 3;
    core.AddEvent(RNEventKind.Headline(), gang, n"", rec.id, named ? 1 : 0, rec.rank, cat * 1000 + idx);
    let e = core.LastEvent();
    if !IsDefined(e) || e.kind != RNEventKind.Headline() {
      return;
    }
    e.place = place;
    let text = RNNews.Render(core, e);
    if StrLen(text) == 0 {
      return;
    }
    RNLog("boss news: " + text);
    if this.On(RNLC.News()) {
      RNNotify(this.GetGameInstance(), "N54 NEWS:\n" + text);
      this.m_lastHeadline = core.Now();
    }
  }

  // Dev key: a headline now, from the newest event that makes news (ignores pacing).
  public func DevHeadline(core: ref<RealNRAGESystem>) -> Void {
    let events = core.Events();
    let i = ArraySize(events) - 1;
    while i >= 0 {
      let h = RNNews.FromEvent(core, RNTurfSystem.Get(this.GetGameInstance()), events[i]);
      if IsDefined(h) {
        this.Publish(core, h);
        return;
      }
      i -= 1;
    }
    RNLog("news: no event in the feed makes a headline yet");
  }
}

// LC3b: how a survivor says they changed.
public abstract class RNTactics {
  public static func Phrase(rec: ref<NemesisRecord>) -> String {
    if rec.Adapted(RNCause.Gun()) || rec.Adapted(RNCause.Headshot()) {
      return "closing in fast, in better armour";
    }
    if rec.Adapted(RNCause.Blade()) || rec.Adapted(RNCause.Blunt()) {
      return "keeping their distance, with better aim";
    }
    if rec.Adapted(RNCause.Hack()) || rec.Adapted(RNCause.Burnout()) {
      return "with a netrunner at their side";
    }
    if rec.Adapted(RNCause.Fire()) || rec.Adapted(RNCause.Shock()) || rec.Adapted(RNCause.Toxin()) {
      return "carrying an antidote";
    }
    if rec.Adapted(RNCause.Explosion()) {
      return "in blast plating";
    }
    return "";
  }
}

// LC3a: what a harm counts for after recognition.
public class RNHarm {
  public let fear: Int32;
  public let respect: Int32;
}

public abstract class RNRecog {
  public static func WitnessRange() -> Float { return 45.0; }
  public static func SeenAt() -> Float { return RNData.Float("LC.SeenAt", 60.0); }
  public static func RememberHours() -> Float { return 2.0; }
  public static func PoolHours() -> Float { return 24.0; }
  public static func PoolCap() -> Int32 { return 30; }
  public static func MaxIdentified() -> Int32 { return 64; }
}

// LC2b numbers.
public abstract class RNNight {
  // 20:00 to 04:00 x1.5, 06:00 to 16:00 x0.6, otherwise normal.
  public static func Percent(hour: Int32) -> Int32 {
    if hour >= 20 || hour < 4 {
      return RNData.Int("LC.NightPercent", 150);
    }
    if hour >= 6 && hour < 16 {
      return RNData.Int("LC.DayPercent", 60);
    }
    return 100;
  }

  // A street group guards a held hideout this often when one is near enough.
  public static func GuardPercent() -> Int32 { return RNData.Int("LC.GuardPercent", 25); }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    if RNNight.Percent(22) != 150 || RNNight.Percent(2) != 150 || RNNight.Percent(10) != 60 || RNNight.Percent(18) != 100 || RNNight.Percent(5) != 100 { failed += 1; }
    if failed > 0 {
      RNLog("night self-test: " + ToString(failed) + " FAILED");
    }
    return failed;
  }
}

public abstract class RNWake {
  public static func Percent() -> Int32 { return RNData.Int("LC.WakePercent", 60); }
  public static func MinHours() -> Float { return 2.0; }
  public static func MaxHours() -> Float { return 6.0; }
  public static func Hours() -> Float { return 3.0; }
  public static func BuildMin() -> Float { return 120.0; }
  public static func BuildMax() -> Float { return 250.0; }
  public static func LeaveDistance() -> Float { return 320.0; }
  public static func WatchDistance() -> Float { return 45.0; }
  public static func ArmedDistance() -> Float { return 25.0; }
}

// LC2a numbers.
public abstract class RNTurfLook {
  public static func RecentLooks() -> Int32 { return 20; }
  public static func SpotMinutes() -> Float { return 30.0; }
  public static func SpotRadius() -> Float { return 40.0; }
  public static func BaseShare() -> Int32 { return RNData.Int("LC.HolderPercent", 70); }
  public static func StartShare() -> Int32 { return 30; }
  public static func RampHours() -> Float { return 24.0; }

  // The holder's share: 70%, or after a takeover (at > 0) 30% climbing to 70% over a game day.
  public static func Share(at: Float, now: Float) -> Int32 {
    if at <= 0.0 || now - at >= RNTurfLook.RampHours() * RNRules.Hour() {
      return RNTurfLook.BaseShare();
    }
    let f = (now - at) / (RNTurfLook.RampHours() * RNRules.Hour());
    return RNTurfLook.StartShare() + Cast<Int32>(f * Cast<Float>(RNTurfLook.BaseShare() - RNTurfLook.StartShare()));
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    let h = RNRules.Hour();
    if RNTurfLook.Share(0.0, 100.0 * h) != 70 { failed += 1; }
    if RNTurfLook.Share(10.0 * h, 10.0 * h) != 30 { failed += 1; }
    if RNTurfLook.Share(10.0 * h, 22.0 * h) != 50 { failed += 1; }
    if RNTurfLook.Share(10.0 * h, 34.0 * h) != 70 { failed += 1; }
    if failed > 0 {
      RNLog("turf look self-test: " + ToString(failed) + " FAILED");
    }
    return failed;
  }
}

// LC1c numbers.
public abstract class RNBackupRules {
  public static func CallerSeconds() -> Float { return 8.0; }
  public static func CooldownHours() -> Float { return 10.0 / 60.0; }
  public static func ArriveMin() -> Float { return RNData.Float("LC.BackupMinSeconds", 45.0); }
  public static func ArriveMax() -> Float { return RNData.Float("LC.BackupMaxSeconds", 90.0); }
  public static func StayMinutes() -> Float { return 10.0; }
}

// LC1b numbers.
public abstract class RNRep {
  public static func MaxDistricts() -> Int32 { return 40; }
  public static func DecayHours() -> Float { return 6.0; }

  public static func TowardZero(v: Int32) -> Int32 {
    if v > 0 { return v - 1; }
    if v < 0 { return v + 1; }
    return 0;
  }

  // -1% per 10 respect; when respect is negative +1% per 10 fear; at most 10% either way.
  public static func PriceFactor(respect: Int32, fear: Int32) -> Float {
    let pct = 0;
    if respect > 0 {
      pct = -(respect / 10);
    } else if respect < 0 {
      pct = fear / 10;
    }
    pct = RNRules.Clamp(pct, -10, 10);
    return 1.0 + Cast<Float>(pct) / 100.0;
  }

  public static func Word(respect: Int32, fear: Int32) -> String {
    if respect <= -25 { return "hated"; }
    if fear >= 30 && fear >= respect { return "feared"; }
    if respect >= 25 { return "respected"; }
    return "unknown";
  }

  // 0 respected, 1 feared, 2 hated, 3 neutral.
  public static func Mood(respect: Int32, fear: Int32) -> Int32 {
    let w = RNRep.Word(respect, fear);
    if Equals(w, "respected") { return 0; }
    if Equals(w, "feared") { return 1; }
    if Equals(w, "hated") { return 2; }
    return 3;
  }

  // Weak gangers run when a famous V squares up: rank 1 and 2 (Q5: 35 and 45 Street Cred).
  public static func FleePercent(cred: Float, rank: Int32) -> Int32 {
    if rank > 2 || rank < 1 {
      return 0;
    }
    if cred >= 45.0 {
      return rank == 1 ? 40 : 20;
    }
    if cred >= 35.0 {
      return rank == 1 ? 25 : 10;
    }
    return 0;
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    if AbsF(RNRep.PriceFactor(50, 0) - 0.95) > 0.001 { failed += 1; }
    if AbsF(RNRep.PriceFactor(100, 0) - 0.9) > 0.001 { failed += 1; }
    if AbsF(RNRep.PriceFactor(-40, 60) - 1.06) > 0.001 { failed += 1; }
    if AbsF(RNRep.PriceFactor(-40, 100) - 1.10) > 0.001 { failed += 1; }
    if RNRep.TowardZero(3) != 2 || RNRep.TowardZero(-3) != -2 || RNRep.TowardZero(0) != 0 { failed += 1; }
    if !Equals(RNRep.Word(0, 0), "unknown") || !Equals(RNRep.Word(30, 5), "respected") || !Equals(RNRep.Word(0, 40), "feared") || !Equals(RNRep.Word(-30, 40), "hated") { failed += 1; }
    if RNRep.FleePercent(34.0, 1) != 0 || RNRep.FleePercent(35.0, 1) != 25 || RNRep.FleePercent(45.0, 2) != 20 || RNRep.FleePercent(60.0, 3) != 0 { failed += 1; }
    if failed > 0 {
      RNLog("reputation self-test: " + ToString(failed) + " FAILED");
    }
    return failed;
  }
}

// An aftermath scene: where, what kind (0 a killing, 1 an arrest, 2 a hideout taken), who was involved.
public class RNScenePlan {
  public let kind: Int32;
  public let gang: CName;
  public let other: CName;
  public let deadRec: Int32;
  public let pos: Vector4;
  public let district: TweakDBID;
  public let at: Float;
  public let built: Bool;
  public let ids: array<EntityID>;
}

public abstract class RNScene {
  public static func Percent() -> Int32 { return RNData.Int("LC.ScenePercent", 50); }
  public static func MaxScenes() -> Int32 { return 3; }
  public static func Hours() -> Float { return 6.0; }
  public static func BuildDistance() -> Float { return 120.0; }
  public static func LeaveDistance() -> Float { return 300.0; }
  // Bodies of the old holder lie about for this long after a hideout is taken.
  public static func BodyHours() -> Float { return 2.0; }
}

// A headline waiting to be told.
public class RNHeadline {
  public let cat: Int32;
  public let gang: CName;
  public let other: CName;
  public let nick: String;
  public let name: String;
  public let title: String;
  public let district: String;
  public let at: Float;
  // Who it is about (0 for none), the rank for their title, and the district named (invalid: Night City).
  public let who: Int32;
  public let rank: Int32;
  public let place: TweakDBID;
}

// The numbers in one place (tuned in rules.yaml through RNData where it matters).
public abstract class RNLCRules {
  public static func NewsGapHours() -> Float { return RNData.Float("LC.NewsGapHours", 2.0); }
  public static func NewsPerDay() -> Int32 { return RNData.Int("LC.NewsPerDay", 4); }
  public static func NewsQueue() -> Int32 { return 5; }
  public static func NewsStaleHours() -> Float { return 12.0; }
  // News is about the people near the top: lieutenants and up.
  public static func NewsMinRank() -> Int32 { return 3; }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    if RNLCRules.NewsMinRank() != 3 { failed += 1; }
    if RNNews.CatFor(RNEventKind.Died(), 2) != 0 || RNNews.CatFor(RNEventKind.Died(), 3) != RNLines.HeadDied() { failed += 1; }
    if RNNews.CatFor(RNEventKind.StepUp(), 4) != 0 || RNNews.CatFor(RNEventKind.StepUp(), 5) != 0 { failed += 1; }
    if RNNews.CatFor(RNEventKind.WarDeclared(), 0) != RNLines.HeadWar() { failed += 1; }
    if RNNews.CatFor(RNEventKind.Brawl(), 5) != 0 { failed += 1; }
    if failed > 0 {
      RNLog("living city rules self-test: " + ToString(failed) + " FAILED");
    }
    return failed;
  }
}

// Which events make the news, and how a headline is built from one.
public abstract class RNNews {
  // The line pool for an event kind and the rank involved, or 0 if it is not news.
  public static func CatFor(kind: Int32, rank: Int32) -> Int32 {
    switch kind {
      case 5: return rank >= RNLCRules.NewsMinRank() ? RNLines.HeadDied() : 0;
      case 2: return rank >= RNLCRules.NewsMinRank() ? RNLines.HeadFeudKill() : 0;
      case 7: return rank >= RNLCRules.NewsMinRank() ? RNLines.HeadDied() : 0;
      case 43: return rank >= RNLCRules.NewsMinRank() ? RNLines.HeadBuried() : 0;
      // Step-ups (a new lieutenant, a new head) are not news (owner 09:37): the WORLD feed tells them, the news does not.
      case 23: return RNLines.HeadWar();
      case 24: return RNLines.HeadPeace();
      case 25: return RNLines.HeadHideout();
      case 3: return rank >= RNLCRules.NewsMinRank() ? RNLines.HeadArrest() : 0;
      case 27: return rank >= RNLCRules.NewsMinRank() ? RNLines.HeadBetrayal() : 0;
      case 28: return rank >= RNLCRules.NewsMinRank() ? RNLines.HeadDefection() : 0;
    }
    return 0;
  }

  public static func FromEvent(core: ref<RealNRAGESystem>, turf: ref<RNTurfSystem>, e: ref<RNEvent>) -> ref<RNHeadline> {
    let who: ref<NemesisRecord>;
    let gang = e.gang;
    let other = e.other;
    let rank = e.rank;
    if e.kind == RNEventKind.FeudKill() {
      // Told from the side of the dead: otherRecId in the other gang.
      who = core.FindRecord(e.otherRecId);
      gang = e.other;
      other = e.gang;
    } else {
      who = core.FindRecord(e.recId);
    }
    if IsDefined(who) && (e.kind == RNEventKind.Died() || e.kind == RNEventKind.KilledByV() || e.kind == RNEventKind.Buried()
      || e.kind == RNEventKind.Arrest() || e.kind == RNEventKind.Betrayal() || e.kind == RNEventKind.Defection()) {
      // The rank they held (the record keeps it).
      rank = Max(rank, who.rank);
    }
    if e.kind == RNEventKind.FeudKill() && IsDefined(who) {
      rank = Max(rank, who.rank);
    }
    let cat = RNNews.CatFor(e.kind, rank);
    if cat == 0 {
      return null;
    }
    // Lines about a person need the person.
    let needsPerson = cat != RNLines.HeadWar() && cat != RNLines.HeadPeace() && cat != RNLines.HeadHideout();
    if needsPerson && !IsDefined(who) {
      return null;
    }
    let h = new RNHeadline();
    h.cat = cat;
    h.gang = gang;
    h.other = other;
    h.rank = rank;
    if IsDefined(who) {
      h.who = who.id;
      h.nick = who.Nick();
      h.name = who.Name();
      h.title = RNRules.Title(who.NameGang(), rank);
    }
    h.place = RNNews.PlaceFor(turf, e, gang);
    h.district = TDBID.IsValid(h.place) ? RNStreetSystem.DistrictName(h.place) : "Night City";
    return h;
  }

  // Where it happened: the hideout of a taken hideout, else one the gang holds, else invalid (the city).
  public static func PlaceFor(turf: ref<RNTurfSystem>, e: ref<RNEvent>, gang: CName) -> TweakDBID {
    let none: TweakDBID;
    if !IsDefined(turf) {
      return none;
    }
    if e.kind == RNEventKind.HideoutTaken() {
      let h = turf.FindHideout(e.detail);
      if IsDefined(h) {
        return h.district;
      }
    }
    let list = turf.Districts(gang);
    if ArraySize(list) > 0 {
      return list[RandRange(0, ArraySize(list))];
    }
    return none;
  }

  // The full text of a Headline event, word for word as it was shown. "" if its line or person is gone.
  public static func Render(core: ref<RealNRAGESystem>, e: ref<RNEvent>) -> String {
    let cat = e.detail / 1000;
    let idx = e.detail % 1000;
    let lines = RNDialogue.Lines(cat);
    if idx < 0 || idx >= ArraySize(lines) {
      return "";
    }
    let who = core.FindRecord(e.recId);
    let needsPerson = cat != RNLines.HeadWar() && cat != RNLines.HeadPeace() && cat != RNLines.HeadHideout();
    if needsPerson && !IsDefined(who) {
      return "";
    }
    let nick = IsDefined(who) ? who.Nick() : "";
    let name = IsDefined(who) ? who.Name() : "";
    let title = IsDefined(who) ? RNRules.Title(who.NameGang(), e.rank) : "";
    let district = TDBID.IsValid(e.place) ? RNStreetSystem.DistrictName(e.place) : "Night City";
    let line = lines[idx];
    if RNBossNews.IsBossCat(cat) {
      // Boss fight news: the boss title for the person's sex, and the sub-district with its district.
      district = RNBossNews.PlaceName(e.place);
      line = StrReplaceAll(line, "{boss}", RNBossNews.ShortTitle(e.gang, IsDefined(who) ? who.female : false));
    }
    let text = RNTalkText.Fill(line, nick, name, title, e.gang, e.other, district, 0);
    return StrReplaceAll(text, "{merc}", e.otherRecId == 1 ? "a merc called V" : "an unidentified merc");
  }

  // V is named only when the faction knows V well (notoriety stage 3 or higher).
  public static func Merc(street: ref<RNStreetSystem>, gang: CName) -> String {
    if street.FactionStage(gang) >= 3 {
      return "a merc called V";
    }
    return "an unidentified merc";
  }
}

// LC3c rules.
public abstract class RNContract {
  public static func OfferPercent() -> Int32 { return RNData.Int("LC.ContractPercent", 3); }
  public static func OfferHours() -> Float { return 48.0; }
  public static func MinAmbition() -> Int32 { return 70; }
  public static func MaxLoyalty() -> Int32 { return 30; }
  public static func MaxStage() -> Int32 { return 2; }
  public static func MaxDebtors() -> Int32 { return 16; }
  public static func DebtPriceFactor() -> Float { return 0.9; }
  public static func Pay(targetRank: Int32) -> Int32 { return 2000 + 1500 * targetRank; }
  public static func Wants(ambition: Int32, loyalty: Int32, stage: Int32) -> Bool {
    return ambition >= RNContract.MinAmbition() && loyalty <= RNContract.MaxLoyalty() && stage <= RNContract.MaxStage();
  }
  public static func SelfTest() -> Void {
    if RNContract.Pay(2) != 5000 || !RNContract.Wants(80, 20, 2) || RNContract.Wants(80, 40, 1) || RNContract.Wants(60, 10, 1) || RNContract.Wants(80, 10, 3) {
      RNLog("SELF-TEST FAILED: RNContract");
    }
  }
}

// LC4a rules.
public abstract class RNNcpd {
  public static func RaidPercent() -> Int32 { return RNData.Int("LC.RaidPercent", 4); }
  public static func CopBrawlPercent() -> Int32 { return RNData.Int("LC.CopBrawlPercent", 6); }
  // Of the patrols that do come, how many arrest the killer (he kneels, hands up) rather than shoot it out.
  public static func CopArrestPercent() -> Int32 { return RNData.Int("LC.CopArrestPercent", 30); }
  public static func CopBrawlCooldownHours() -> Float { return RNData.Float("LC.CopBrawlCooldownHours", 3.0); }
  public static func CopBrawlDelay() -> Float { return RNData.Float("LC.CopBrawlDelaySeconds", 20.0); }
  public static func TipHours() -> Float { return 6.0; }
  public static func TipCost() -> Int32 { return 4000; }
  public static func MaxTips() -> Int32 { return 4; }
  public static func MaxArrestRank() -> Int32 { return 3; }
  public static func Authority(gang: CName) -> Bool {
    return Equals(gang, n"Arasaka") || Equals(gang, n"Militech") || Equals(gang, n"Barghest") || Equals(gang, n"NCPD");
  }
  public static func SafeDistrict(name: String) -> Bool {
    return StrContains(name, "Pacifica") || StrContains(name, "Dogtown") || StrContains(name, "Badlands");
  }
  // Percent of districts where this gang pays NCPD off.
  public static func PaidPercent(gang: CName) -> Int32 {
    if Equals(gang, n"TygerClaws") || Equals(gang, n"Valentinos") || Equals(gang, n"SixthStreet") {
      return 60;
    }
    if Equals(gang, n"Maelstrom") || Equals(gang, n"Animals") || Equals(gang, n"TheMox") {
      return 30;
    }
    return 10;
  }
  public static func IsPaid(gang: CName, roll: Int32) -> Bool { return roll < RNNcpd.PaidPercent(gang); }
  public static func SelfTest() -> Void {
    if !RNNcpd.IsPaid(n"TygerClaws", 59) || RNNcpd.IsPaid(n"TygerClaws", 60) || RNNcpd.IsPaid(n"Animals", 30) || !RNNcpd.IsPaid(n"Wraiths", 9) || !RNNcpd.Authority(n"Militech") {
      RNLog("SELF-TEST FAILED: RNNcpd");
    }
  }
}

public abstract class RNStoryGate {
  // A tracked objective whose nearest marker is farther than this is "go here to start": nothing is held back.
  public static func StartFarMetres() -> Float { return 300.0; }
  // d is the distance to the tracked objective's nearest marker, 0 or less when unknown.
  public static func Busy(d: Float) -> Bool { return d > 0.0 && d <= RNStoryGate.StartFarMetres(); }
  public static func SelfTest() -> Void {
    let failed = 0;
    failed += RNRules.Expect("story gate: close marker holds", RNStoryGate.Busy(50.0) ? 1 : 0, 1);
    failed += RNRules.Expect("story gate: far marker does not", RNStoryGate.Busy(2200.0) ? 1 : 0, 0);
    failed += RNRules.Expect("story gate: unknown distance does not", RNStoryGate.Busy(0.0) ? 1 : 0, 0);
    failed += RNRules.Expect("story gate: no objective does not", RNStoryGate.Busy(-1.0) ? 1 : 0, 0);
    if failed == 0 {
      RNLog("story gate self-test passed");
    }
  }
}
