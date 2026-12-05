module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// Phase 3: the off-screen world. Run once per world tick (every RNRules.WorldTickHours game hours) after each
// faction's own turn (Director.FactionTurn: feuds, arrests, deaths):
//   relations drift back toward where they started; war breaks out or ends (RNTurfRules);
//   factions at war raid each other's hideouts, which change hands; hideouts V cleared are settled again;
//   ambitious, disloyal members betray the one above them, or go over to an enemy at war;
//   members form ties (kin, friend, rival); when one dies, kin and friends swear revenge on whoever did it.
// Pure rules live in Core/Turf.reds (RNTurfRules) and Core/Records.reds (RNMind, RNTie).
public abstract class RNWorldSim {
  public static func BetrayalPercent() -> Int32 { return 4; }
  // Chance per world turn that two members of a rank fall out: the lower the rank, the likelier (James 19:34).
  public static func InfightPercent(rank: Int32) -> Int32 { return rank <= 1 ? 12 : (rank == 2 ? 8 : (rank == 3 ? 4 : 2)); }
  public static func DefectionPercent() -> Int32 { return 3; }
  public static func TiesPerTurn() -> Int32 { return 3; }

  // slow: the once-per-SlowHours part (relations drift, resettling, ties). slices: how many ticks one "old" tick is spread over,
  // dividing every chance of something happening (James 20:40).
  public static func Turn(director: ref<NemesisDirector>, core: ref<RealNRAGESystem>, game: GameInstance, slow: Bool, slices: Int32) -> Void {
    let turf = RNTurfSystem.Get(game);
    if !IsDefined(turf) {
      return;
    }
    if slow {
      RNWorldSim.Relations(core, turf, game);
      RNWorldSim.Resettle(core, turf);
    }
    RNWorldSim.Raids(core, turf, slices);
    for f in RNRules.NemesisFactions() {
      if slow {
        RNWorldSim.FormTies(core, f);
      }
      RNWorldSim.Betrayal(director, core, f, slices);
      RNWorldSim.Infighting(director, core, f, slices);
    }
    RNWorldSim.Defections(director, core, turf, slices);
  }

  // ---- relations and wars ----

  private static func Relations(core: ref<RealNRAGESystem>, turf: ref<RNTurfSystem>, game: GameInstance) -> Void {
    let factions = RNRules.NemesisFactions();
    let i = 0;
    while i < ArraySize(factions) {
      let j = i + 1;
      while j < ArraySize(factions) {
        let r = turf.Relation(factions[i], factions[j]);
        let start = RNTurfRules.StartValue(r.a, r.b);
        // A war keeps itself going: no drift toward peace while it lasts, only the slow cooling below.
        if !r.war {
          r.value = RNTurfRules.Drift(r.value, start);
          if start <= -45 && RandRange(0, 100) < RNTurfRules.FlarePercent() {
            r.value = RNRules.Clamp(r.value + RNTurfRules.FlareShift(), -100, 100);
          }
        } else {
          r.value = Min(r.value + 1, 0);
        }
        let war = RNTurfRules.IsWar(r.value, r.war);
        if war && !r.war {
          r.war = true;
          r.since = core.Now();
          core.AddEvent(RNEventKind.WarDeclared(), r.a, r.b, 0, 0, 0);
          RNNotify(game, "War on the streets: the " + RNRules.FactionName(r.a) + " and the " + RNRules.FactionName(r.b) + ".");
        } else if !war && r.war {
          r.war = false;
          r.since = core.Now();
          core.AddEvent(RNEventKind.Peace(), r.a, r.b, 0, 0, 0);
          RNNotify(game, "The " + RNRules.FactionName(r.a) + " and the " + RNRules.FactionName(r.b) + " have stopped fighting.");
        }
        j += 1;
      }
      i += 1;
    }
  }

  // A street fight between two factions sours them (Director.Feud calls this).
  public static func OnFeud(turf: ref<RNTurfSystem>, a: CName, b: CName, killed: Bool) -> Void {
    if !IsDefined(turf) {
      return;
    }
    let r = turf.Relation(a, b);
    r.value = RNRules.Clamp(r.value + RNTurfRules.FeudShift(killed), -100, 100);
  }

  // Who a faction picks a fight with: an enemy at war first, then whoever its members hold a vendetta against, then
  // one of its usual rivals.
  public static func FeudTarget(core: ref<RealNRAGESystem>, f: CName, game: GameInstance) -> CName {
    let turf = RNTurfSystem.Get(game);
    if IsDefined(turf) {
      let enemies = turf.Enemies(f);
      if ArraySize(enemies) > 0 && RandRange(0, 100) < 70 {
        return enemies[RandRange(0, ArraySize(enemies))];
      }
    }
    let grudges: array<CName>;
    for r in core.Records() {
      if r.Active() && Equals(r.gang, f) && NotEquals(r.vendetta, n"") && RNRules.IsNemesisFaction(r.vendetta) {
        ArrayPush(grudges, r.vendetta);
      }
    }
    if ArraySize(grudges) > 0 && RandRange(0, 100) < 50 {
      return grudges[RandRange(0, ArraySize(grudges))];
    }
    let rivals = RNRules.Rivals(f);
    if ArraySize(rivals) == 0 {
      return n"";
    }
    return rivals[RandRange(0, ArraySize(rivals))];
  }

  // ---- turf ----

  // Living members weighted by rank.
  public static func Strength(core: ref<RealNRAGESystem>, f: CName) -> Int32 {
    let s = 0;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && Equals(r.gang, f) {
        s += r.rank;
      }
    }
    return s;
  }

  private static func Raids(core: ref<RealNRAGESystem>, turf: ref<RNTurfSystem>, slices: Int32) -> Void {
    for war in turf.Wars() {
      if RandRange(0, 100 * slices) < RNTurfRules.RaidChance() {
        RNWorldSim.Raid(core, turf, war);
      }
    }
  }

  private static func Raid(core: ref<RealNRAGESystem>, turf: ref<RNTurfSystem>, war: ref<RNRelation>) -> Void {
    let attacker = RandRange(0, 2) == 0 ? war.a : war.b;
    let defender = Equals(attacker, war.a) ? war.b : war.a;
    let target = RNWorldSim.RaidTarget(turf, attacker, defender);
    if !IsDefined(target) {
      return;
    }
    let leader = RNWorldSim.Leader(core, attacker);
    let p = RNTurfRules.RaidPercent(RNWorldSim.Strength(core, attacker), RNWorldSim.Strength(core, defender));
    if RandRange(0, 100) < p {
      target.gang = attacker;
      target.changedAt = core.Now();
      if IsDefined(leader) {
        leader.renown += 2;
      }
      core.AddEvent(RNEventKind.HideoutTaken(), attacker, defender, IsDefined(leader) ? leader.id : 0, 0, 0, target.id);
      RNLog("turf: " + RNRules.FactionName(attacker) + " took hideout #" + ToString(target.id) + " from the " + RNRules.FactionName(defender));
      // Anyone V had a lead on there has to find somewhere else.
      for r in core.Records() {
        if r.hideout == target.id && Equals(r.gang, defender) {
          r.hideout = 0;
        }
      }
      let rel = turf.Relation(attacker, defender);
      rel.value = RNRules.Clamp(rel.value - 6, -100, 100);
    } else {
      let rel = turf.Relation(attacker, defender);
      rel.value = RNRules.Clamp(rel.value - 3, -100, 100);
    }
  }

  // A defender's hideout, in a district where the attacker already holds one if there is such a place.
  private static func RaidTarget(turf: ref<RNTurfSystem>, attacker: CName, defender: CName) -> ref<RNHideout> {
    let mine = turf.Districts(attacker);
    let near: array<ref<RNHideout>>;
    let any: array<ref<RNHideout>>;
    for h in turf.Hideouts() {
      if Equals(h.gang, defender) {
        ArrayPush(any, h);
        if ArrayContains(mine, h.district) {
          ArrayPush(near, h);
        }
      }
    }
    // A faction never loses its last hideout to a raid: it holes up there.
    if ArraySize(any) <= 1 {
      return null;
    }
    if ArraySize(near) > 0 {
      return near[RandRange(0, ArraySize(near))];
    }
    return any[RandRange(0, ArraySize(any))];
  }

  // A hideout V cleared lies empty for RNTurfRules.EmptyHours, then whoever founded it moves back in, unless a
  // faction at war with them gets there first.
  private static func Resettle(core: ref<RealNRAGESystem>, turf: ref<RNTurfSystem>) -> Void {
    for h in turf.Hideouts() {
      if Equals(h.gang, n"") && core.Now() - h.changedAt >= RNTurfRules.EmptyHours() * RNRules.Hour() {
        let who = h.founder;
        let enemies = turf.Enemies(h.founder);
        if ArraySize(enemies) > 0 && RandRange(0, 100) < 40 {
          who = enemies[RandRange(0, ArraySize(enemies))];
        }
        h.gang = who;
        h.changedAt = core.Now();
        core.AddEvent(RNEventKind.HideoutSettled(), who, n"", 0, 0, 0, h.id);
      }
    }
  }

  private static func Leader(core: ref<RealNRAGESystem>, f: CName) -> ref<NemesisRecord> {
    let best: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && Equals(r.gang, f) && r.rank >= 2 && r.rank <= 4 && r.state != RNState.Hunting() {
        if !IsDefined(best) || r.rank > best.rank || (r.rank == best.rank && r.Temper() > best.Temper()) {
          best = r;
        }
      }
    }
    return best;
  }

  // ---- minds and ties ----

  // A few members each turn settle who they are close to: kin, a friend, a rival in the same faction, or nobody.
  private static func FormTies(core: ref<RealNRAGESystem>, f: CName) -> Void {
    let done = 0;
    for r in core.Records() {
      if done >= RNWorldSim.TiesPerTurn() {
        return;
      }
      if r.Active() && !r.IsSpike() && !r.crew && Equals(r.gang, f) && r.tieKind == 0 {
        done += 1;
        let roll = RandRange(0, 100);
        let kind = roll < 15 ? RNTie.Kin() : (roll < 35 ? RNTie.Friend() : (roll < 50 ? RNTie.Rival() : -1));
        let other: ref<NemesisRecord>;
        if kind > 0 {
          other = RNWorldSim.Untied(core, f, r.id);
        }
        if !IsDefined(other) {
          r.tieKind = -1;
        } else {
          r.tieKind = kind;
          r.tieId = other.id;
          other.tieKind = kind;
          other.tieId = r.id;
          RNLog("ties: " + r.Name() + " and " + other.Name() + " are " + RNTie.Label(kind));
        }
      }
    }
  }

  private static func Untied(core: ref<RealNRAGESystem>, f: CName, notId: Int32) -> ref<NemesisRecord> {
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && !r.crew && Equals(r.gang, f) && r.id != notId && r.tieKind <= 0 {
        ArrayPush(pool, r);
      }
    }
    if ArraySize(pool) == 0 {
      return null;
    }
    return pool[RandRange(0, ArraySize(pool))];
  }

  // Someone died: their kin or friend swears revenge on whoever did it (killer n"" for V). A rival is not sorry.
  public static func OnDeath(core: ref<RealNRAGESystem>, dead: ref<NemesisRecord>, killer: CName, game: GameInstance) -> Void {
    if dead.tieId == 0 || dead.tieKind <= 0 {
      return;
    }
    let other = core.FindRecord(dead.tieId);
    if !IsDefined(other) || !other.Active() || other.crew {
      return;
    }
    if dead.tieKind == RNTie.Rival() {
      other.renown += 1;
      other.Nudge(0, 0, 3);
      return;
    }
    // Grief hardens the one left behind: angrier, and closer to their own.
    other.Nudge(4, 3, 0);
    if Equals(killer, n"") {
      // V did it: a new nemesis, and soon.
      let was = other.hate;
      other.hate = Max(other.hate, dead.tieKind == RNTie.Kin() ? 45 : 30);
      if other.origin == RNOrigin.None() {
        other.origin = RNOrigin.Revenge();
      }
      if was == 0 {
        other.returnAt = core.Now() + 6.0 * RNRules.Hour();
        other.state = RNState.Waiting();
      }
      core.AddEvent(RNEventKind.Revenge(), other.gang, n"", other.id, dead.id, other.rank, dead.tieKind);
      RNNotify(game, other.Nick() + RNRules.FactionOf(other.gang) + " swore revenge on V for " + dead.Nick() + ", their " + RNTie.Label(dead.tieKind) + ".");
    } else if NotEquals(killer, other.gang) {
      other.vendetta = killer;
      let turf = RNTurfSystem.Get(game);
      if IsDefined(turf) {
        let r = turf.Relation(other.gang, killer);
        r.value = RNRules.Clamp(r.value - 10, -100, 100);
      }
      core.AddEvent(RNEventKind.Revenge(), other.gang, killer, other.id, dead.id, other.rank, dead.tieKind);
    }
  }

  // ---- betrayal ----

  // Now and then an ambitious, disloyal member turns on someone in the rank above and takes their seat. A rival tie
  // makes it far more likely; a head has his usual chance to survive it, and then the traitor dies instead.
  private static func Betrayal(director: ref<NemesisDirector>, core: ref<RealNRAGESystem>, f: CName, slices: Int32) -> Void {
    if RandRange(0, 100 * slices) >= RNWorldSim.BetrayalPercent() * 3 {
      return;
    }
    let traitor: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && !r.crew && Equals(r.gang, f) && r.rank >= 1 && r.rank < RNRules.MaxRank() - 1
        && r.state != RNState.Hunting() && r.Ambition() >= 70 && r.Loyalty() <= 30 {
        if !IsDefined(traitor) || r.Ambition() - r.Loyalty() > traitor.Ambition() - traitor.Loyalty() {
          traitor = r;
        }
      }
    }
    if !IsDefined(traitor) {
      return;
    }
    let target: ref<NemesisRecord>;
    let above: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && Equals(r.gang, f) && r.rank == Max(traitor.rank, 1) + 1 && r.state != RNState.Hunting() {
        ArrayPush(above, r);
        if traitor.tieKind == RNTie.Rival() && r.id == traitor.tieId {
          target = r;
        }
      }
    }
    if ArraySize(above) == 0 {
      return;
    }
    let p = IsDefined(target) ? 100 : 100 / 3;
    if RandRange(0, 100) >= p {
      return;
    }
    if !IsDefined(target) {
      target = above[RandRange(0, ArraySize(above))];
    }
    if RNRules.IsBossRank(target.rank) && RandRange(0, 100) < RNRules.BossSurvivePercent() {
      core.AddEvent(RNEventKind.Betrayal(), f, n"", traitor.id, target.id, target.rank, 1);
      director.RemoveMember(core, traitor, RNFate.KilledInFeud());
      RNLog("betrayal: " + traitor.Name() + " turned on " + target.Name() + " and paid for it");
      return;
    }
    let seat = target.rank;
    traitor.Nudge(2, -5, 6);
    core.AddEvent(RNEventKind.Betrayal(), f, n"", traitor.id, target.id, seat, 0);
    RNLog("betrayal: " + traitor.Name() + " took " + target.Name() + "'s seat as " + RNRules.Title(f, seat));
    target.alive = false;
    target.state = RNState.Dead();
    target.fate = RNFate.Betrayed();
    let oldRank = traitor.rank;
    traitor.rank = seat;
    director.RechromeMember(traitor);
    RNWorldSim.OnDeath(core, target, f, director.Game());
    director.FillSeat(core, f, oldRank);
  }

  // ---- infighting ----

  // Two members of one rank fall out. Nobody dies of it: the loser (the one with less temper and ambition to bring,
  // plus the dice) drops a rank and someone from the rank below steps into the empty seat; at the bottom the loser
  // just stays put, with a grudge against the winner. Heads never fight this way.
  private static func Infighting(director: ref<NemesisDirector>, core: ref<RealNRAGESystem>, f: CName, slices: Int32) -> Void {
    let rank = 1;
    while rank <= RNRules.MaxRank() - 1 {
      if RandRange(0, 100 * slices) < RNWorldSim.InfightPercent(rank) {
        let pool: array<ref<NemesisRecord>>;
        for r in core.Records() {
          if r.Active() && !r.IsSpike() && !r.crew && Equals(r.gang, f) && r.rank == rank && r.state == RNState.Waiting() && !r.Pending() {
            ArrayPush(pool, r);
          }
        }
        if ArraySize(pool) >= 2 {
          let i = RandRange(0, ArraySize(pool));
          let j = RandRange(0, ArraySize(pool) - 1);
          if j >= i {
            j += 1;
          }
          let a = pool[i];
          let b = pool[j];
          let sa = a.Temper() + a.Ambition() + RandRange(0, 60);
          let sb = b.Temper() + b.Ambition() + RandRange(0, 60);
          let winner = sa >= sb ? a : b;
          let loser = sa >= sb ? b : a;
          RNWorldSim.SettleInfight(director, core, f, winner, loser, rank);
          return;
        }
      }
      rank += 1;
    }
  }

  public static func SettleInfight(director: ref<NemesisDirector>, core: ref<RealNRAGESystem>, f: CName, winner: ref<NemesisRecord>, loser: ref<NemesisRecord>, rank: Int32) -> Void {
    let dropped = rank >= 2;
    if loser.tieKind == RNTie.None() {
      loser.tieKind = RNTie.Rival();
      loser.tieId = winner.id;
    }
    // Winning feeds ambition; losing humbles, more so when it costs a rank, and breeds resentment (James 19:37).
    winner.Nudge(3, 0, 5);
    loser.Nudge(-4, -6, dropped ? -8 : -4);
    if dropped {
      loser.rank = rank - 1;
      director.RechromeMember(loser);
      director.FillSeat(core, f, rank, loser.id);
    }
    core.AddEvent(RNEventKind.Infight(), f, n"", winner.id, loser.id, rank, dropped ? 1 : 0);
    RNLog("infight: " + winner.Name() + " beat " + loser.Name() + " in the " + RNRules.FactionName(f) + (dropped ? ", who drops to " + RNRules.Title(f, rank - 1) : ""));
  }

  // A disloyal member of a faction at war goes over to the enemy, starting at the bottom there.
  private static func Defections(director: ref<NemesisDirector>, core: ref<RealNRAGESystem>, turf: ref<RNTurfSystem>, slices: Int32) -> Void {
    for war in turf.Wars() {
      if RandRange(0, 100 * slices) < RNWorldSim.DefectionPercent() {
        RNWorldSim.Defect(director, core, war);
      }
    }
  }

  private static func Defect(director: ref<NemesisDirector>, core: ref<RealNRAGESystem>, war: ref<RNRelation>) -> Void {
    let from = RandRange(0, 2) == 0 ? war.a : war.b;
    let to = Equals(from, war.a) ? war.b : war.a;
    let who: ref<NemesisRecord>;
    for r in core.Records() {
      if r.Active() && !r.IsSpike() && !r.crew && Equals(r.gang, from) && r.rank <= 3 && !r.exposed && r.hate == 0
        && r.state != RNState.Hunting() && r.Loyalty() <= 25 {
        if !IsDefined(who) || r.Loyalty() < who.Loyalty() {
          who = r;
        }
      }
    }
    if IsDefined(who) {
      let oldRank = who.rank;
      if Equals(who.formerGang, n"") {
        who.formerGang = from;
      }
      who.gang = to;
      who.rank = 1;
      who.tieKind = -1;
      who.tieId = 0;
      who.hideout = 0;
      core.AddEvent(RNEventKind.Defection(), from, to, who.id, 0, oldRank);
      RNLog("defection: " + who.Name() + " left the " + RNRules.FactionName(from) + " for the " + RNRules.FactionName(to));
      director.FillSeat(core, from, oldRank);
    }
  }
}
