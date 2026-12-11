module RealNRAGE.Core

// A remembered gang member.
//
// Rules for anything saved (see docs/decisions/D-001-stack-and-persistence.md):
// - every field the save must keep is marked `persistent`, including fields of nested classes;
// - no String fields, and no CNames made at runtime from strings (they may not resolve after a reload):
//   names are indices into the tables in Core/Names.reds.
public class NemesisRecord {
  // Our own id, never reused within a save.
  public persistent let id: Int32;

  // Phase 0 spike records only (a CName literal). Phase 1 records leave it empty and use the name indices.
  public persistent let handle: CName;

  // Indices into the RNNames lists for his gang. nameVersion 0 = the first Phase 1 records ("Nick" Family from the
  // original Tyger Claws lists); 1 = per-faction lists with a given name and a style (RNNames.Format).
  public persistent let nameVersion: Int32;
  public persistent let nickIdx: Int32;
  public persistent let familyIdx: Int32;
  public persistent let givenIdx: Int32;
  public persistent let nameStyle: Int32;
  public persistent let female: Bool;

  // The character record and appearance he was first seen with, so he looks the same every time.
  public persistent let recordID: TweakDBID;
  public persistent let appearance: CName;

  // The gang, as the game's affiliation name (e.g. n"TygerClaws").
  public persistent let gang: CName;

  public persistent let rank: Int32;
  public persistent let hate: Int32;
  public persistent let timesBeatenByV: Int32;
  // Times he "died" at V's hands and came back.
  public persistent let scars: Int32;
  public persistent let alive: Bool;

  // RNState values.
  public persistent let state: Int32;
  // Game time (seconds) when he may come after V again.
  public persistent let returnAt: Float;
  // Game time this one became due to hunt V and joined its gang's queue (0 = not queued). Older first; at most two per
  // gang hunt at once (owner 17:06, 2026-12-06).
  public persistent let queuedAt: Float;
  // Game time he became a lead V knows about (0 = not a lead); leads that are never followed up expire (owner 20:33).
  public persistent let leadAt: Float;
  // Game time this one's last hunt started (0 = never): the same member does not loop (owner 17:09).
  public persistent let huntedAt: Float;
  public persistent let createdAt: Float;

  // Standing inside his faction, earned off-screen (feuds won). With hate, decides who steps into an empty seat.
  public persistent let renown: Int32;
  // How he left the hierarchy (RNFate); Alive while he's in it.
  public persistent let fate: Int32;

  // Phase 2. Fear of V (0..100), next to hate: beatings, interrogation and V's reputation raise it.
  public persistent let fear: Int32;
  // V has a lead on him (from an interrogation or an informant): his dossier says where he is, and V can track him.
  public persistent let exposed: Bool;
  // A faction sent V this lead (a job, the owner 13:58) and pays `bounty` eddies when V takes him down.
  public persistent let sentBy: CName;
  public persistent let bounty: Int32;
  // V chose to track him: he waits at a pinned spot for V to come and get him.
  public persistent let tracked: Bool;
  // Times V left him alive when he was down and helpless.
  public persistent let spared: Int32;
  // He left his faction to work for V (fate JoinedV). Crew members back V up when a hunter comes.
  public persistent let crew: Bool;
  // The district V last met him in (a District record), for reputation and dossiers. Empty if never met.
  public persistent let district: TweakDBID;
  // His faction before he joined V's crew (gang is then RNRules.CrewGang()). Names come from this faction's lists.
  public persistent let formerGang: CName;
  // Phase 3. The hideout (RNTurfSystem) a lead holes up in; 0 if V doesn't know where.
  public persistent let hideout: Int32;
  // Phase 3. One tie to another member (RNTie): kin, friend or rival. 0 if none.
  public persistent let tieId: Int32;
  public persistent let tieKind: Int32;
  // Phase 3. Who he blames most besides V: a faction that killed his kin or friend (n"" if none).
  public persistent let vendetta: CName;
  // Full heat (Core/Heat.reds). A crew member held by a faction until hostageUntil (game time), by captorId.
  public persistent let hostageOf: CName;
  public persistent let hostageUntil: Float;
  public persistent let captorId: Int32;
  // Stories (owner, 05:01). What happened between him and V, newest last (RNStoryRules.MaxStory).
  public persistent let story: array<ref<RNStory>>;
  // An earned title (index + 1 into RNEpithets.All; 0 none).
  public persistent let epithet: Int32;
  // Comebacks adapt to how he nearly died: one bit per RNCause.
  public persistent let adapted: Int32;
  // V "killed" him without making sure: off the ladder, his seat filled, until he turns up again (or forever).
  public persistent let presumedDead: Bool;
  // Their last comeback was a hunt on V at once (owner 2026-12-09): the next comeback is a quiet return to their seat,
  // so nobody loops die, come back hunting, die again. Cleared by that quiet return. Old saves load false.
  public persistent let returnHunted: Bool;
  // He took a dead nemesis's seat and wears their chrome (their record id; 0 if none).
  public persistent let heirOf: Int32;
  // A head's two signature moves for life (Core/Signature.reds): (phase-2 move + 1) * 10 + (phase-3 move + 1); 0 = none yet.
  public persistent let bossMoves: Int32;
  // Which of them V knows (bit 1 the phase-2 move, bit 2 the phase-3 move): seen in a fight, or both from a lead.
  public persistent let bossMovesKnown: Int32;
  // A head who lived through a boss fight comes back ready for what hurt them most (an RNCause; Core/BossRewards.reds).
  public persistent let bossCounter: Int32;
  // Why he hunts V if V never fought him (RNOrigin), so nobody hunts V without a reason.
  public persistent let origin: Int32;
  // His seat stays empty until then (game time) after he died or was presumed dead: no heir, no reshuffle, nothing
  // given away (owner, 05:39). 0: holds no seat.
  public persistent let seatHeldUntil: Float;

  // On the ladder: alive, and not one V thinks is dead (a presumed-dead survivor is out of sight until he returns).
  public func Active() -> Bool {
    return this.alive && !this.presumedDead && !this.queued;
  }

  // An active member of this faction's own hierarchy (not V's crew, not a Phase 0 spike record).
  public func ServesIn(gang: CName) -> Bool {
    return this.Active() && !this.IsSpike() && !this.crew && Equals(this.gang, gang);
  }

  // Handed over to their old gang while its bottom rank was full (owner 19:41): they wait in a queue, off the ladder, and
  // take a bottom seat when one opens (NemesisDirector.TakeFromQueue). They still hate V and may hunt.
  public persistent let queued: Bool;
  // Queued only because the bottom rank was already full (owner 2026-12-10: never more than RNRules.BaseRecruits()
  // at rank 1). Takes the next free bottom seat quietly, without the "has a place again" notice.
  public persistent let waitlisted: Bool;

  // Name plus earned title: Kenji "Razorwire" Mori, the Scorched.
  // The title stays secret while V thinks he is dead (it was earned surviving V).
  public func Known() -> String {
    if this.epithet <= 0 || this.presumedDead {
      return this.Name();
    }
    return this.Name() + ", " + RNEpithets.Text(this.epithet);
  }

  public func AddStory(kind: Int32, cause: Int32, district: TweakDBID, time: Float, revealed: Bool, other: Int32) -> ref<RNStory> {
    let s = new RNStory();
    s.kind = kind;
    s.cause = cause;
    s.district = district;
    s.time = time;
    s.revealed = revealed;
    s.other = other;
    ArrayPush(this.story, s);
    while ArraySize(this.story) > RNStoryRules.MaxStory() {
      ArrayErase(this.story, 0);
    }
    return s;
  }

  // Counts against his rank's seats: on the ladder, a presumed-dead survivor (always: the seat waits for him), or
  // a dead member whose seat is still being held.
  public func HoldsSeat(now: Float) -> Bool {
    return this.Active() || (this.alive && this.presumedDead && !this.queued) || (!this.queued && this.seatHeldUntil > now);
  }

  // Something about him V may see: a presumed-dead stranger V never knew (a plain ganger who lived) stays unseen
  // until he turns up.
  public func Visible() -> Bool {
    if !this.presumedDead {
      return true;
    }
    for s in this.story {
      if s.revealed {
        return true;
      }
    }
    return false;
  }

  // Left for dead by V and the body check not settled yet (the survival roll is still to come).
  public func Pending() -> Bool {
    return this.alive && this.presumedDead && this.returnAt < 0.0;
  }

  public func Adapted(cause: Int32) -> Bool {
    return cause > 0 && (this.adapted / RNStoryRules.Bit(cause)) % 2 == 1;
  }

  public func Adapt(cause: Int32) -> Void {
    if cause > 0 && !this.Adapted(cause) {
      this.adapted += RNStoryRules.Bit(cause);
    }
  }

  // The cause of his last survival V doesn't know about yet (or the last one at all), 0 if none.
  public func LastSurvivedCause() -> Int32 {
    let i = ArraySize(this.story) - 1;
    while i >= 0 {
      if this.story[i].kind == RNStoryKind.Survived() {
        return this.story[i].cause;
      }
      i -= 1;
    }
    return 0;
  }

  public func Survivals() -> Int32 {
    let n = 0;
    for s in this.story {
      if s.kind == RNStoryKind.Survived() {
        n += 1;
      }
    }
    return n;
  }

  // The story so far comes out when he turns up again.
  public func RevealStory() -> Void {
    for s in this.story {
      s.revealed = true;
    }
  }

  // Named: V has a history with him (the survival odds for story characters apply).
  public func HasHistory() -> Bool {
    return this.timesBeatenByV > 0 || this.scars > 0 || ArraySize(this.story) > 0;
  }

  public func IsHostage() -> Bool {
    return NotEquals(this.hostageOf, n"");
  }

  // Phase 3 minds: temper, loyalty and ambition, 0..100, fixed per member and worked out from his id, so they cost
  // nothing in the save.
  // Characters change (owner 19:37): what happens to a member nudges the three traits away from where their id put them
  // (persistent shifts, at most +-40), e.g. a loss at the top takes the edge off someone ambitious.
  public persistent let temperShift: Int32;
  public persistent let loyaltyShift: Int32;
  public persistent let ambitionShift: Int32;

  public func Temper() -> Int32 { return RNRules.Clamp(RNMind.Trait(this.id, 1) + this.temperShift, 0, 100); }
  public func Loyalty() -> Int32 { return RNRules.Clamp(RNMind.Trait(this.id, 2) + this.loyaltyShift, 0, 100); }
  public func Ambition() -> Int32 { return RNRules.Clamp(RNMind.Trait(this.id, 3) + this.ambitionShift, 0, 100); }

  public func Nudge(temper: Int32, loyalty: Int32, ambition: Int32) -> Void {
    this.temperShift = RNRules.Clamp(this.temperShift + temper, -40, 40);
    this.loyaltyShift = RNRules.Clamp(this.loyaltyShift + loyalty, -40, 40);
    this.ambitionShift = RNRules.Clamp(this.ambitionShift + ambition, -40, 40);
  }

  // The faction whose name lists he uses: the one he started in, if he has since joined V's crew or gone over to
  // another faction (Phase 3 defection), so his name never changes.
  public func NameGang() -> CName {
    return NotEquals(this.formerGang, n"") ? this.formerGang : this.gang;
  }

  // Phase 0 spike records carry a handle; Phase 1 records leave it empty (old saves load new fields as 0).
  public func IsSpike() -> Bool {
    return NotEquals(this.handle, n"");
  }

  // Built once and kept (not saved): a name is put together from the faction's full name lists, which the generated
  // RNNames functions rebuild on every call. Call ClearNameCache after changing anything the name is made from.
  private let m_nameCache: String;
  private let m_nickCache: String;

  public func ClearNameCache() -> Void {
    this.m_nameCache = "";
    this.m_nickCache = "";
  }

  public func Name() -> String {
    if StrLen(this.m_nameCache) == 0 {
      this.m_nameCache = this.BuildName();
    }
    return this.m_nameCache;
  }

  public func Nick() -> String {
    if StrLen(this.m_nickCache) == 0 {
      this.m_nickCache = this.BuildNick();
    }
    return this.m_nickCache;
  }

  private func BuildName() -> String {
    if this.IsSpike() {
      return NameToString(this.handle);
    }
    if this.nameVersion == 0 {
      return RNNames.LegacyFull(this.nickIdx, this.familyIdx);
    }
    return RNNames.Format(this.NameGang(), this.female, this.nameStyle, this.givenIdx, this.nickIdx, this.familyIdx);
  }

  private func BuildNick() -> String {
    if this.IsSpike() {
      return NameToString(this.handle);
    }
    if this.nameVersion == 0 {
      return RNNames.LegacyNick(this.nickIdx);
    }
    return RNNames.Pick(RNNames.Nicks(this.NameGang()), this.nickIdx);
  }

  public func Describe() -> String {
    return "#" + ToString(this.id) + " " + this.Name()
      + " gang=" + NameToString(this.gang)
      + " rank=" + ToString(this.rank) + " (" + RNRules.Title(this.gang, this.rank) + ")"
      + " hate=" + ToString(this.hate)
      + " beaten=" + ToString(this.timesBeatenByV)
      + " scars=" + ToString(this.scars)
      + " state=" + RNState.Label(this.state)
      + " alive=" + ToString(this.alive)
      + " returnAt=" + FloatToString(this.returnAt)
      + " record=" + TDBID.ToStringDEBUG(this.recordID)
      + " appearance=" + NameToString(this.appearance)
      + " fear=" + ToString(this.fear)
      + (this.exposed ? " exposed" : "") + (this.tracked ? " tracked" : "") + (this.crew ? " crew" : "");
  }
}

// One line of a nemesis's story with V.
public class RNStory {
  public persistent let kind: Int32;
  public persistent let cause: Int32;
  public persistent let district: TweakDBID;
  public persistent let time: Float;
  // Hidden until it would not spoil anything (a survival stays hidden until he turns up again).
  public persistent let revealed: Bool;
  // Extra: a rank, an epithet, a record id, by kind.
  public persistent let other: Int32;
}

public abstract class RNStoryKind {
  // V beat him and left him alive (cause: how).
  public static func Beaten() -> Int32 { return 1; }
  // V "killed" him and didn't make sure; he lived (hidden until he turns up).
  public static func Survived() -> Int32 { return 2; }
  // He came back for V.
  public static func Returned() -> Int32 { return 3; }
  // He ran from a fight with V and got away.
  public static func Escaped() -> Int32 { return 4; }
  // He climbed to rank other.
  public static func Promoted() -> Int32 { return 5; }
  // He earned a title (other: epithet).
  public static func Titled() -> Int32 { return 6; }
  // V killed him and made sure.
  public static func Killed() -> Int32 { return 7; }
  // V "killed" him and didn't make sure (shown for every unconfirmed kill, survived or not).
  public static func Unconfirmed() -> Int32 { return 8; }
  // He joined at the bottom as heir to a nemesis V killed (other: their id; cause: what killed them).
  public static func Inherited() -> Int32 { return 9; }
  // He swore his grudge (cause: how V beat him the first time).
  public static func Swore() -> Int32 { return 10; }
  // V handed them, V's own crew, back to the gang they had left.
  public static func HandedOver() -> Int32 { return 11; }
}

// How V brought someone down, from V's last hit (Hooks/HitHook.reds).
public abstract class RNCause {
  public static func Unknown() -> Int32 { return 0; }
  public static func Gun() -> Int32 { return 1; }
  public static func Blade() -> Int32 { return 2; }
  public static func Blunt() -> Int32 { return 3; }
  public static func Fire() -> Int32 { return 4; }
  public static func Shock() -> Int32 { return 5; }
  public static func Toxin() -> Int32 { return 6; }
  public static func Hack() -> Int32 { return 7; }
  public static func Explosion() -> Int32 { return 8; }
  public static func Headshot() -> Int32 { return 9; }
  // A jack-in that burned the ganger's synapses out (owner 16:10). Not a cause V hits with, so it has no titles of
  // its own (Count stays at the causes that do; TitleCause maps it to the quickhack's).
  public static func Burnout() -> Int32 { return 10; }
  public static func Count() -> Int32 { return 10; }

  public static func TitleCause(cause: Int32) -> Int32 {
    return cause == RNCause.Burnout() ? RNCause.Hack() : cause;
  }

  // A kill V can be sure of without checking the body.
  public static func IsCertain(cause: Int32) -> Bool {
    return cause == RNCause.Explosion() || cause == RNCause.Headshot();
  }

  // "shot", "cut down", ...: what V did, for stories.
  public static func Verb(cause: Int32) -> String {
    switch cause {
      case 1: return "shot";
      case 2: return "cut down";
      case 3: return "beaten down";
      case 4: return "burned";
      case 5: return "shocked";
      case 6: return "poisoned";
      case 7: return "fried with a quickhack";
      case 8: return "blown up";
      case 9: return "shot in the head";
      case 10: return "burned out through a jack";
    }
    return "put down";
  }

  // What a comeback after this adds: shown in the dossier.
  public static func Adaptation(cause: Int32) -> String {
    switch cause {
      case 1: return "subdermal armour";
      case 2: return "blade-proof plating";
      case 3: return "a reinforced skeleton";
      case 4: return "heat-resistant chrome";
      case 5: return "insulated chrome";
      case 6: return "toxin filters";
      case 7: return "new ICE";
      case 8: return "blast plating";
      case 9: return "a rebuilt skull";
      case 10: return "shielded synapses";
    }
    return "new chrome";
  }
}

public abstract class RNOrigin {
  public static func None() -> Int32 { return 0; }
  public static func Fought() -> Int32 { return 1; }
  public static func Revenge() -> Int32 { return 2; }
  public static func Bounty() -> Int32 { return 3; }
  public static func Contract() -> Int32 { return 4; }
}

public abstract class RNStoryRules {
  public static func MaxStory() -> Int32 { return 12; }
  // Game hours a seat stays empty after a confirmed death (or any off-screen loss) before the ladder moves up.
  public static func VacancyHours() -> Float { return 12.0; }
  // Game hours a presumed-dead member's seat waits for them. Longer than any return (ReturnDelayHours at most 12,
  // plus LateHours), so a seat is never filled while its holder is alive.
  public static func PresumedHoldHours() -> Float { return 24.0; }
  // A survivor who can't come hunting this long after their return time turns up off-screen instead.
  public static func LateHours() -> Float { return 6.0; }
  // 2 to the power n (adaptation bits; no shift operators here).
  public static func Bit(n: Int32) -> Int32 {
    let b = 1;
    let i = 0;
    while i < n {
      b *= 2;
      i += 1;
    }
    return b;
  }
  // V has this long (seconds) to walk up to an unconfirmed body before the survival roll is made.
  public static func CheckSeconds() -> Float { return 45.0; }
  // However long the fight goes on, the roll is made after this (seconds).
  public static func CheckCapSeconds() -> Float { return 240.0; }
  // Within this of the body counts as checking it (looting it does).
  public static func CheckDistance() -> Float { return 3.5; }
  // Further than this and V has left it.
  public static func LeaveDistance() -> Float { return 60.0; }
  // Percent a survivor earns a title: first survival, and each one after while he has none.
  public static func TitlePercent(survivals: Int32) -> Int32 {
    return survivals <= 1 ? 60 : 100;
  }
  // Escapes: below this health percent a named nemesis may run.
  public static func EscapeHealth() -> Float { return 25.0; }
  // Percent he tries, by temper (cold, calculating ones run; hot-heads fight to the end).
  public static func EscapePercent(temper: Int32, rank: Int32) -> Int32 {
    if RNRules.IsBossRank(rank) {
      return 20;
    }
    return temper <= 35 ? 45 : (temper >= 70 ? 10 : 25);
  }
  // How strongly an adaptation resists the cause it came from (stat bonus).
  public static func AdaptResist() -> Float { return 35.0; }
}

// Phase 3 minds: a member's character, from his id (no save cost).
public abstract class RNMind {
  // 0..100, spread fairly evenly, different for each of the three traits.
  public static func Trait(id: Int32, which: Int32) -> Int32 {
    let h = (id * 7919 + which * 104729) % 1000003;
    h = (h * 31337 + 12345) % 1000003;
    return Abs(h) % 101;
  }

  // How likely someone back from the dead comes for V rather than quietly taking their seat back (owner 19:30): hot
  // tempers and the disloyal hunt, the cold and the loyal go back to the ranks.
  public static func ReturnHuntPercent(temper: Int32, loyalty: Int32) -> Int32 {
    return (2 * temper + (100 - loyalty)) / 3;
  }

  // The choice itself: fixed for this person and this survival (their own roll, different for every return).
  public static func ReturnsHunting(id: Int32, survivals: Int32, temper: Int32, loyalty: Int32) -> Bool {
    return RNMind.Trait(id, 10 + survivals) < RNMind.ReturnHuntPercent(temper, loyalty);
  }

  public static func TemperLabel(v: Int32) -> String {
    return v >= 70 ? "hot-headed" : (v <= 30 ? "cold" : "steady");
  }

  public static func LoyaltyLabel(v: Int32) -> String {
    return v >= 70 ? "loyal" : (v <= 30 ? "disloyal" : "dependable");
  }

  public static func AmbitionLabel(v: Int32) -> String {
    return v >= 70 ? "ambitious" : (v <= 30 ? "content" : "eager");
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    let i = 1;
    let hi = 0;
    let lo = 0;
    while i <= 200 {
      let t = RNMind.Trait(i, 3);
      if t < 0 || t > 100 { failed += 1; }
      if t >= 70 { hi += 1; }
      if t <= 30 { lo += 1; }
      i += 1;
    }
    // Roughly a third each side.
    if hi < 30 || lo < 30 { failed += 1; }
    if RNMind.Trait(5, 1) == RNMind.Trait(5, 2) && RNMind.Trait(5, 2) == RNMind.Trait(5, 3) { failed += 1; }
    return failed;
  }
}

// Phase 3 ties between members.
public abstract class RNTie {
  public static func None() -> Int32 { return 0; }
  public static func Kin() -> Int32 { return 1; }
  public static func Friend() -> Int32 { return 2; }
  public static func Rival() -> Int32 { return 3; }

  public static func Label(kind: Int32) -> String {
    switch kind {
      case 1: return "kin";
      case 2: return "friend";
      case 3: return "rival";
    }
    return "";
  }
}

// How a member left his faction's hierarchy. Int32 constants, like RNState.
public abstract class RNFate {
  public static func Alive() -> Int32 { return 0; }
  public static func KilledByV() -> Int32 { return 1; }
  public static func KilledInFeud() -> Int32 { return 2; }
  public static func Arrested() -> Int32 { return 3; }
  public static func DiedOffscreen() -> Int32 { return 4; }
  public static func JoinedV() -> Int32 { return 5; }
  // Phase 3.
  public static func Betrayed() -> Int32 { return 6; }

  public static func Label(f: Int32) -> String {
    switch f {
      case 1: return "killed by V";
      case 2: return "killed in a feud";
      case 3: return "arrested by NCPD";
      case 4: return "died off-screen";
      case 5: return "joined V's crew";
      case 6: return "betrayed by his own";
      case 7: return "went over to a rival";
    }
    return "alive";
  }
}

// Something that happened off-screen, for the gang screen's news. Saved; no Strings (text is built when shown).
public class RNEvent {
  public persistent let kind: Int32;
  public persistent let time: Float;
  public persistent let gang: CName;
  public persistent let other: CName;
  public persistent let recId: Int32;
  public persistent let otherRecId: Int32;
  public persistent let rank: Int32;
  // Extra detail for some kinds (see RNEventKind). 0 in saves from before it existed.
  public persistent let detail: Int32;
  // Headline only: the district the headline named (invalid: Night City). Empty in older saves.
  public persistent let place: TweakDBID;
}

// Kinds of RNEvent.
public abstract class RNEventKind {
  // recId (gang) beat otherRecId (other) in a street fight; otherRecId got away.
  public static func FeudWon() -> Int32 { return 1; }
  // recId (gang) killed otherRecId (other).
  public static func FeudKill() -> Int32 { return 2; }
  // NCPD took recId (gang) off the street.
  public static func Arrest() -> Int32 { return 3; }
  // recId stepped up to rank.
  public static func StepUp() -> Int32 { return 4; }
  // recId died, cause unknown.
  public static func Died() -> Int32 { return 5; }
  // recId joined at rank 1 as a new recruit.
  public static func Recruit() -> Int32 { return 6; }
  // V killed recId (gang); detail 1: V made sure after leaving them for dead.
  public static func KilledByV() -> Int32 { return 7; }
  // recId (gang) survived a fight with V and swore revenge (cheated death).
  public static func CheatedDeath() -> Int32 { return 8; }
  // Phase 2. recId (gang) talked under interrogation and gave up otherRecId.
  public static func Interrogated() -> Int32 { return 9; }
  // recId left gang to work for V.
  public static func JoinedCrew() -> Int32 { return 10; }
  // V paid gang tribute; a truce holds for a while.
  public static func Truce() -> Int32 { return 11; }
  // V paid off recId's grudge.
  public static func PaidOff() -> Int32 { return 12; }
  // An informant warned V about recId (gang) or gave up a lead on him.
  public static func Tip() -> Int32 { return 13; }
  // V's crew member recId fought beside V against otherRecId.
  public static func CrewFought() -> Int32 { return 14; }
  // Every on-screen message goes into the WORLD feed too (owner, 00:08). Hidden survivals stay hidden.
  // recId (gang) survived V's first fight and holds a grudge.
  public static func Swore() -> Int32 { return 15; }
  // V beat recId (gang) and left him alive; detail 1 if he climbed a rank since.
  public static func BeatenByV() -> Int32 { return 16; }
  // V tracks recId, who comes out at heat stage rank.
  public static func Tracked() -> Int32 { return 17; }
  // A tracked lead, recId, surfaced near V and is on the map.
  public static func LeadSurfaced() -> Int32 { return 18; }
  // recId (gang) was seen out in the world.
  public static func Sighting() -> Int32 { return 19; }
  // Interrogation that gave nothing: otherRecId the one questioned (0 for a plain ganger), rank the rank they
  // protected; detail 1 won't talk, 2 knows nothing new, 3 won't give up the head.
  public static func NoTalk() -> Int32 { return 20; }
  // A text message to V: recId about whom, otherRecId the person who sent it, rank the text's variant,
  // detail its RNTextKind.
  public static func Message() -> Int32 { return 21; }
  // recId (gang) came hunting V; detail 1 if it was the reveal of a hidden survival.
  public static func Hunting() -> Int32 { return 22; }
  // Phase 3 off-screen world.
  // gang and other went to war.
  public static func WarDeclared() -> Int32 { return 23; }
  // gang and other made peace.
  public static func Peace() -> Int32 { return 24; }
  // gang took a hideout from other; detail the hideout id, recId who led it (0 if nobody known).
  public static func HideoutTaken() -> Int32 { return 25; }
  // V cleared gang's hideout (detail the hideout id); recId who held it.
  public static func HideoutCleared() -> Int32 { return 26; }
  // recId (gang) turned on otherRecId, his superior, and took his seat (rank).
  public static func Betrayal() -> Int32 { return 27; }
  // recId left gang for other.
  public static func Defection() -> Int32 { return 28; }
  // recId (gang) swore revenge for otherRecId (his kin or friend, detail the tie kind); other is who he blames
  // (n"" for V).
  public static func Revenge() -> Int32 { return 29; }
  // gang moved into an empty hideout (detail the hideout id).
  public static func HideoutSettled() -> Int32 { return 30; }
  // Full heat (Core/Heat.reds).
  // gang put a contract on V (detail 1) or lifted it (detail 0).
  public static func Contract() -> Int32 { return 31; }
  // A person V knows sold V out to gang (otherRecId the person id).
  public static func SoldOut() -> Int32 { return 32; }
  // recId (his own faction) went after the price other put on V.
  public static func Bounty() -> Int32 { return 33; }
  // gang took recId (V's crew) hostage; otherRecId the captor; detail 0 taken, 1 rescued, 2 ransomed, 3 killed.
  public static func Hostage() -> Int32 { return 34; }
  // V did a job for gang against other (detail: jobs so far).
  public static func Job() -> Int32 { return 35; }
  // V gave up recId (other) to gang; detail 1 if they killed him.
  public static func GaveUp() -> Int32 { return 36; }
  // V handed recId (V's crew) back to gang, the gang they had left.
  public static func SentBack() -> Int32 { return 37; }
  // V sat down with gang through a fixer (rank: the heat stage after).
  public static func SitDown() -> Int32 { return 38; }
  // V downed recId and didn't make sure (detail: RNCause). Shown whether or not he lived: V can't tell.
  public static func LeftForDead() -> Int32 { return 39; }
  // recId joined at the bottom as heir to otherRecId, whom V killed (detail: RNCause adapted to).
  public static func Inherited() -> Int32 { return 40; }
  // recId ran from a fight with V and got away (detail: RNCause of V's last hit).
  public static func Escaped() -> Int32 { return 41; }
  // recId, presumed dead, turned up alive off-screen and took their seat back (otherRecId moved down).
  public static func Resurfaced() -> Int32 { return 42; }
  // recId, presumed dead, never came back: the gang buried them and the seat is filled (V never made sure).
  public static func Buried() -> Int32 { return 43; }
  // V saw gang beat other in the street (owner 17:08); recId a member who led the winning side (0 if nobody known),
  // detail 1 if V got a lead out of it.
  public static func Brawl() -> Int32 { return 44; }
  // Infighting inside a gang (owner 19:34): recId the winner, otherRecId the loser, rank the rank they fought at,
  // detail 1 if the loser dropped a rank (0: rank 1, nowhere to drop).
  public static func Infight() -> Int32 { return 45; }
  // Living City (docs/LIVING_CITY.md). A crew held a wake for recId (gang); detail 0 it was held, 1 V broke it up.
  public static func Wake() -> Int32 { return 46; }
  // NCPD raided gang's hideout (detail the hideout id); rank 1 if a member (recId) was taken; detail2 via other: n"NCPD".
  public static func Raid() -> Int32 { return 47; }
  // A corp (gang) sent security after other (detail 0), or other's crackdown ended (detail 1).
  public static func Crackdown() -> Int32 { return 48; }
  // V tipped NCPD off about gang (a hideout, detail its id).
  public static func TipOff() -> Int32 { return 49; }
  // A private contract: recId the member offering, otherRecId the target; detail 0 offered, 1 accepted, 2 done unseen,
  // 3 done but seen (denied), 4 expired.
  public static func PrivateContract() -> Int32 { return 50; }
  // gang called backup against V.
  public static func BackupCalled() -> Int32 { return 51; }
  // NCPD turned up at a street brawl V saw: gang the winner, other the loser, detail 1 if officers and gangers fought.
  public static func CopsBreakUp() -> Int32 { return 52; }
  // An N54 NEWS headline V saw on screen (owner 2026-12-10: the full headline goes into the WORLD feed too).
  // gang/other as in the headline, recId who it is about (0 for none), rank the rank used for their title,
  // otherRecId 1 if the headline named V, detail the line: pool * 1000 + index, place the district named.
  public static func Headline() -> Int32 { return 53; }
}

// Where a nemesis is in the loop. Int32 constants rather than an enum, so saves stay readable if values are added.
public abstract class RNState {
  // Licking his wounds; comes back after returnAt.
  public static func Waiting() -> Int32 { return 0; }
  // Spawned and hunting V right now.
  public static func Hunting() -> Int32 { return 1; }
  // Gone for good.
  public static func Dead() -> Int32 { return 2; }

  public static func Label(s: Int32) -> String {
    switch s {
      case 0: return "waiting";
      case 1: return "hunting";
      case 2: return "dead";
    }
    return "unknown(" + ToString(s) + ")";
  }
}

public abstract class RNNameplate {
  // e.g. "Razorwire" Mori | Enforcer | scarred x1 (the game shows it in capitals)
  public static func Text(rec: ref<NemesisRecord>) -> String {
    let s = rec.Name() + "  |  " + RNRules.Title(rec.gang, rec.rank);
    if rec.scars > 0 {
      s += "  |  scarred x" + ToString(rec.scars);
    }
    return s;
  }

  // A frame of four thin edges, filling the name's wrapper with a little room around the text. Hidden until shown.
  public static func MakeFrame(wrapper: ref<inkCompoundWidget>) -> ref<inkCanvas> {
    if !IsDefined(wrapper) {
      RNLog("nameplate frame: no name wrapper");
      return null;
    }
    let frame = new inkCanvas();
    frame.SetName(n"rn_rank_frame");
    frame.SetMargin(new inkMargin(-14.0, -4.0, -14.0, -4.0));
    frame.SetVisible(false);
    RNNameplate.Edge(frame, inkEAnchor.TopFillHorizontaly);
    RNNameplate.Edge(frame, inkEAnchor.BottomFillHorizontaly);
    RNNameplate.Edge(frame, inkEAnchor.LeftFillVerticaly);
    RNNameplate.Edge(frame, inkEAnchor.RightFillVerticaly);
    frame.Reparent(wrapper);
    return frame;
  }

  private static func Edge(frame: ref<inkCanvas>, anchor: inkEAnchor) -> Void {
    let e = new inkRectangle();
    e.SetAnchor(anchor);
    e.SetSize(new Vector2(3.0, 3.0));
    e.Reparent(frame);
  }

  public static func ShowFrame(frame: wref<inkCanvas>, colour: Color) -> Void {
    if !IsDefined(frame) {
      return;
    }
    let i = 0;
    while i < frame.GetNumChildren() {
      frame.GetWidgetByIndex(i).SetTintColor(colour);
      i += 1;
    }
    frame.SetVisible(true);
  }

  public static func LogFrame(frame: wref<inkCanvas>) -> Void {
    if !IsDefined(frame) {
      RNLog("nameplate frame: not made");
      return;
    }
    let size = frame.GetSize();
    RNLog("nameplate frame: made, size " + FloatToStringPrec(size.X, 0) + "x" + FloatToStringPrec(size.Y, 0)
      + " visible=" + ToString(frame.IsVisible()));
  }

  private static func Describe(w: wref<inkWidget>) -> String {
    let m = w.GetMargin();
    let size = w.GetSize();
    return NameToString(w.GetName()) + "(" + NameToString(w.GetClassName()) + " " + FloatToStringPrec(size.X, 0) + "x"
      + FloatToStringPrec(size.Y, 0) + " margin " + FloatToStringPrec(m.left, 0) + "," + FloatToStringPrec(m.top, 0) + ","
      + FloatToStringPrec(m.right, 0) + "," + FloatToStringPrec(m.bottom, 0) + " h=" + ToString(EnumInt(w.GetHAlign()))
      + " v=" + ToString(EnumInt(w.GetVAlign())) + " anchor=" + ToString(EnumInt(w.GetAnchor()))
      + (w.IsVisible() ? "" : " hidden") + ")";
  }

  // Once per session: the nameplate widgets around the health bar, so a layout fix can be aimed from the log.
  public static func LogLayout(bar: wref<inkWidget>) -> Void {
    if !IsDefined(bar) {
      RNLog("nameplate layout: no bar widget");
      return;
    }
    let row = bar.GetParentWidget() as inkCompoundWidget;
    let line = "nameplate layout: bar=" + NameToString(bar.GetName());
    if IsDefined(row) {
      line += " row=" + NameToString(row.GetName()) + " [";
      let i = 0;
      while i < row.GetNumChildren() {
        let c = row.GetWidgetByIndex(i);
        line += RNNameplate.Describe(c) + " ";
        i += 1;
      }
      line += "]";
      let up = row.GetParentWidget();
      line += " row is " + RNNameplate.Describe(row);
      if IsDefined(up) {
        line += " rowParent=" + RNNameplate.Describe(up);
      }
      let barBox = bar as inkCompoundWidget;
      if IsDefined(barBox) {
        line += " bar children [";
        let j = 0;
        while j < barBox.GetNumChildren() {
          line += RNNameplate.Describe(barBox.GetWidgetByIndex(j)) + " ";
          j += 1;
        }
        line += "]";
      }
    }
    RNLog(line);
  }
}
