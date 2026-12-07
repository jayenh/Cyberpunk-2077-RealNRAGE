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
  public static func Count() -> Int32 { return 17; }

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
      case 5: return "The gang that holds a district is the one V mostly meets there.";
      case 6: return "Street groups lean on counters, drink, deal and guard instead of just standing.";
      case 7: return "More gang life at night, less by day.";
      case 8: return "A crew gathers to mourn when a lieutenant dies.";
      case 9: return "V can come across the scene of an off-screen killing, raid or arrest.";
      case 10: return "Harm nobody saw leaves no heat. Off: every harm counts, as before.";
      case 11: return "Survivors fight differently the next time (a shotgun, an escort, an antidote).";
      case 12: return "Ambitious members text V a private job against the one above them.";
      case 13: return "NCPD looks away from paid gangs, raids the rest, and hauls members in.";
      case 14: return "CONTACTS lets V pay NCPD to raid a gang.";
      case 15: return "A gang that fights Arasaka or Militech gets a visit from corp security.";
      case 16: return "Widens the looks of ordinary crowds with looks already in the game. Turn off with a crowd mod.";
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

  // Not saved.
  private let m_queue: array<ref<RNHeadline>>;
  private let m_text: ref<RNTalkText>;

  public static func Get(game: GameInstance) -> ref<RNLivingCity> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Core.RNLivingCity") as RNLivingCity;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    RNLog("living city: switches off mask " + ToString(this.m_off) + ", " + ToString(this.m_headlinesToday) + " headlines today");
    RNLCRules.SelfTest();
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
    if this.m_headlinesToday >= RNLCRules.NewsPerDay() || now - this.m_lastHeadline < RNLCRules.NewsGapHours() * RNRules.Hour() {
      return;
    }
    // The newest one first.
    let h = this.m_queue[ArraySize(this.m_queue) - 1];
    ArrayErase(this.m_queue, ArraySize(this.m_queue) - 1);
    this.Publish(core, h);
    this.m_lastHeadline = now;
    this.m_headlinesToday += 1;
  }

  private func Consider(core: ref<RealNRAGESystem>, e: ref<RNEvent>, now: Float) -> Void {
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
    let merc = RNNews.Merc(street, h.gang);
    // A different template from last time: the pick remembers recent lines of the same pool.
    let line = this.m_text.Pick(h.cat);
    if StrLen(line) == 0 {
      return;
    }
    let text = RNTalkText.Fill(line, h.nick, h.name, h.title, h.gang, h.other, h.district, 0);
    text = StrReplaceAll(text, "{merc}", merc);
    RNLog("news: " + text);
    RNNotify(this.GetGameInstance(), "N54 NEWS:\n" + text);
    this.m_lastCat = h.cat;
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
    if RNNews.CatFor(RNEventKind.StepUp(), 4) != RNLines.HeadSecond() || RNNews.CatFor(RNEventKind.StepUp(), 5) != RNLines.HeadHead() || RNNews.CatFor(RNEventKind.StepUp(), 3) != 0 { failed += 1; }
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
      case 4:
        if rank >= 5 { return RNLines.HeadHead(); }
        if rank == 4 { return RNLines.HeadSecond(); }
        return 0;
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
    if IsDefined(who) {
      h.nick = who.Nick();
      h.name = who.Name();
      h.title = RNRules.Title(who.NameGang(), rank);
    }
    h.district = RNNews.DistrictFor(turf, e, gang);
    return h;
  }

  // Where it happened: the hideout of a taken hideout, else one the gang holds, else the city.
  public static func DistrictFor(turf: ref<RNTurfSystem>, e: ref<RNEvent>, gang: CName) -> String {
    if e.kind == RNEventKind.HideoutTaken() {
      let h = turf.FindHideout(e.detail);
      if IsDefined(h) {
        return RNStreetSystem.DistrictName(h.district);
      }
    }
    let list = turf.Districts(gang);
    if ArraySize(list) > 0 {
      return RNStreetSystem.DistrictName(list[RandRange(0, ArraySize(list))]);
    }
    return "Night City";
  }

  // V is named only when the faction knows V well (notoriety stage 3 or higher).
  public static func Merc(street: ref<RNStreetSystem>, gang: CName) -> String {
    if street.FactionStage(gang) >= 3 {
      return "a merc called V";
    }
    return "an unidentified merc";
  }
}
