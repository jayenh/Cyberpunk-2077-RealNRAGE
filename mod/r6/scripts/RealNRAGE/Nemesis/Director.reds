module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// The nemesis loop, for every gang in RNRules.NemesisFactions():
//   V puts a ganger down without killing him  -> he becomes a named nemesis and swears revenge;
//   V kills a ganger                          -> small chance he lived anyway and becomes a nemesis;
//   after some game hours                     -> he comes hunting V, with backup, stronger each time;
//   V beats him again                         -> promoted, hates V more, comes back sooner;
//   V kills him                               -> he may cheat death again (less likely each time), else he's gone.
// Every gang has a full hierarchy from the start (a pyramid, RNRules.Seats). Surviving V earns a step up only if a
// seat above is empty; when a member dies, the best of the rank below takes his seat, and so on down the ladder.
public class NemesisDirector extends ScriptableSystem {
  // The hunt in progress (not saved: spawns never survive a reload, see RealNRAGESystem.OnRestored).
  private let m_huntRecId: Int32;
  private let m_huntNemesisId: EntityID;
  private let m_huntIds: array<EntityID>;
  // Where the last hunt ended, so its leftovers are cleaned up once V has moved on.
  private let m_leftoverAt: Vector4;
  private let m_hasLeftovers: Bool;

  private let m_tickRunning: Bool;
  // Hunt entities already set up (buffs, hostility).
  private let m_setUp: array<EntityID>;
  // Dev key: the next hunter fights as a boss whatever his rank (not saved).
  private let m_bossTest: Bool;
  private let m_bossTestIdx: Int32;

  private func FirstAttach(id: EntityID) -> Bool {
    for done in this.m_setUp {
      if Equals(done, id) {
        return false;
      }
    }
    ArrayPush(this.m_setUp, id);
    if ArraySize(this.m_setUp) > 64 {
      ArrayErase(this.m_setUp, 0);
    }
    return true;
  }

  public static func Get(game: GameInstance) -> ref<NemesisDirector> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Nemesis.NemesisDirector") as NemesisDirector;
  }

  public static func TickSeconds() -> Float { return 10.0; }

  public func OnAttach() -> Void {
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this, n"OnHuntAttached")
      .AddTarget(DynamicEntityTarget.Tag(n"RealNRAGE.Hunt"));
  }

  // Called from the death/defeat hooks and from the first tick; safe to call more than once.
  public func EnsureTicking() -> Void {
    if this.m_tickRunning {
      return;
    }
    this.m_tickRunning = true;
    this.ScheduleTick();
  }

  private func ScheduleTick() -> Void {
    let cb = new NemesisTick();
    cb.director = this;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, NemesisDirector.TickSeconds(), false);
  }

  // ---- game events (from Hooks/) ----

  public func OnNpcDown(npc: ref<ScriptedPuppet>, killed: Bool) -> Void {
    if !IsDefined(npc) || npc.IsPlayer() {
      return;
    }
    this.EnsureTicking();
    let core = RealNRAGESystem.Get(npc.GetGame());
    if !IsDefined(core) {
      return;
    }
    let byV = core.WasHitByV(npc.GetEntityID());
    let rec = core.RecordForEntity(npc.GetEntityID());

    if IsDefined(rec) && !rec.IsSpike() {
      this.OnNemesisDown(core, npc, rec, killed, byV);
      return;
    }
    if IsDefined(rec) {
      return; // Phase 0 spike records are handled by Spikes/DownedSpike.reds.
    }
    if !byV {
      return;
    }
    let gang = TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    if !RNRules.IsNemesisFaction(gang) {
      return;
    }
    if core.LivingNemeses() >= RNRules.MaxLivingNemeses() {
      return;
    }
    if killed {
      let roll = RandRange(0, 100);
      let need = RNRules.CheatDeathPercent(0, 0);
      RNLog(NameToString(gang) + " ganger killed by V: cheat-death roll " + ToString(roll) + " < " + ToString(need) + "?");
      if roll >= need {
        return;
      }
    }
    if killed {
      this.Promote(core, npc, gang, true);
      return;
    }
    // "Defeated" also fires as a ganger goes down on his way to dying. Wait a moment: if he's still alive then,
    // he was knocked out; if he died, his death event has already been handled as a kill.
    let check = new NemesisKnockoutCheck();
    check.director = this;
    check.npc = npc;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(check, 3.0, false);
  }

  public func ConfirmKnockout(npc: ref<ScriptedPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      RNLog("knockout not confirmed: he died");
      return;
    }
    let core = RealNRAGESystem.Get(npc.GetGame());
    if IsDefined(core.RecordForEntity(npc.GetEntityID())) || core.LivingNemeses() >= RNRules.MaxLivingNemeses() {
      return;
    }
    let gang = TweakDBInterface.GetCharacterRecord(npc.GetRecordID()).Affiliation().EnumName();
    this.Promote(core, npc, gang, false);
  }

  // A plain ganger becomes a nemesis.
  private func Promote(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, gang: CName, cheatedDeath: Bool) -> Void {
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(npc.GetRecordID()));
    let rec = core.NewNemesis(gang, npc.GetRecordID(), npc.GetCurrentAppearanceName(), female);
    if cheatedDeath {
      rec.scars = 1;
      rec.hate = RNRules.HateAfterCheatDeath(0);
    } else {
      rec.timesBeatenByV = 1;
      rec.hate = RNRules.HateAfterDefeat(0);
    }
    rec.returnAt = core.Now() + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
    core.LinkEntity(npc.GetEntityID(), rec.id);
    RNLog("new nemesis " + rec.Describe());
    if !cheatedDeath {
      // If V killed him, V shouldn't know yet: the surprise is when he turns up.
      RNNotify(npc.GetGame(), RNRules.FactionName(rec.gang) + ": " + rec.Nick() + " will remember you.");
    }
  }

  private func OnNemesisDown(core: ref<RealNRAGESystem>, npc: ref<ScriptedPuppet>, rec: ref<NemesisRecord>, killed: Bool, byV: Bool) -> Void {
    if !rec.alive {
      return;
    }
    let wasHunting = rec.id == this.m_huntRecId;
    let now = core.Now();
    if !killed {
      if !byV {
        return; // knocked down by someone else: he'll get up
      }
      rec.timesBeatenByV += 1;
      rec.hate = RNRules.HateAfterDefeat(rec.hate);
      rec.state = RNState.Waiting();
      rec.returnAt = now + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
      let climbed = this.ClimbIfSeat(core, rec);
      RNLog("nemesis beaten " + rec.Describe());
      if climbed {
        RNNotify(npc.GetGame(), rec.Nick() + " is down, not out. Now " + RNRules.Title(rec.gang, rec.rank) + ", with new chrome.");
      } else {
        RNNotify(npc.GetGame(), rec.Nick() + " is down, not out. Still " + RNRules.Title(rec.gang, rec.rank)
          + (rec.rank < RNRules.MaxRank() ? ": no seat above him yet." : "."));
      }
    } else {
      let roll = RandRange(0, 100);
      let need = byV || RNRules.IsBossRank(rec.rank) ? RNRules.CheatDeathPercent(rec.rank, rec.scars) : 0;
      RNLog("nemesis killed (byV=" + ToString(byV) + "): cheat-death roll " + ToString(roll) + " < " + ToString(need) + "?");
      if roll < need {
        rec.scars += 1;
        rec.hate = RNRules.HateAfterCheatDeath(rec.hate);
        rec.state = RNState.Waiting();
        rec.returnAt = now + Cast<Float>(RNRules.ReturnDelayHours(rec.hate)) * RNRules.Hour();
        this.ClimbIfSeat(core, rec);
        core.AddEvent(RNEventKind.CheatedDeath(), rec.gang, n"", rec.id, 0, rec.rank);
        RNLog("nemesis cheated death " + rec.Describe());
      } else {
        rec.alive = false;
        rec.state = RNState.Dead();
        rec.fate = RNFate.KilledByV();
        core.AddEvent(RNEventKind.KilledByV(), rec.gang, n"", rec.id, 0, rec.rank);
        RNLog("nemesis dead " + rec.Describe());
        RNNotify(npc.GetGame(), rec.Name() + " is dead.");
        this.FillSeat(core, rec.gang, rec.rank);
      }
    }
    if killed {
      core.UnlinkEntity(npc.GetEntityID());
    }
    // A beaten nemesis stays linked while he lies there, so finishing him off counts as killing him.
    if wasHunting {
      this.EndHunt(false);
    }
  }

  // ---- the hierarchy (a pyramid: no climbing without an empty seat) ----

  // He survived V: up one rank, with new chrome, if a seat there is empty.
  private func ClimbIfSeat(core: ref<RealNRAGESystem>, rec: ref<NemesisRecord>) -> Bool {
    if !RNRules.CanRankUp(rec.rank, core.CountAt(rec.gang, rec.rank + 1)) {
      if rec.rank < RNRules.MaxRank() {
        RNLog("hierarchy: " + rec.Name() + " stays " + RNRules.Title(rec.gang, rec.rank) + ", no seat above");
      }
      return false;
    }
    rec.rank += 1;
    this.Rechrome(rec);
    RNLog("hierarchy: " + rec.Name() + " climbs to " + RNRules.Title(rec.gang, rec.rank));
    return true;
  }

  // Who steps up into an empty seat: the member of the rank below with the most merit (RNRules.Merit: hatred for V
  // and renown from the gang's wars), then the longest-serving.
  private func BestBelow(core: ref<RealNRAGESystem>, gang: CName, rank: Int32) -> ref<NemesisRecord> {
    let best: ref<NemesisRecord>;
    for r in core.Records() {
      if r.alive && !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank - 1 && r.state != RNState.Hunting() {
        let m = RNRules.Merit(r.hate, r.renown);
        let bm = IsDefined(best) ? RNRules.Merit(best.hate, best.renown) : -1;
        if !IsDefined(best) || m > bm || (m == bm && r.id < best.id) {
          best = r;
        }
      }
    }
    return best;
  }

  // A seat at this rank is empty: the best of the rank below steps up, which empties his seat, and so on down.
  // Rank 1 is topped up with a new recruit by EnsureRoster.
  public func FillSeat(core: ref<RealNRAGESystem>, gang: CName, rank: Int32) -> Void {
    let r = rank;
    while r >= 2 && core.CountAt(gang, r) < RNRules.Seats(r) {
      let up = this.BestBelow(core, gang, r);
      if !IsDefined(up) {
        return;
      }
      up.rank = r;
      this.Rechrome(up);
      RNLog("hierarchy: " + up.Name() + " steps up to " + RNRules.Title(gang, r));
      core.AddEvent(RNEventKind.StepUp(), gang, n"", up.id, 0, r);
      if up.hate > 0 {
        RNNotify(this.GetGameInstance(), up.Nick() + " takes the empty seat: now " + RNRules.Title(gang, r) + ".");
      }
      r -= 1;
    }
  }

  // Every gang has a full hierarchy: generated the first time, kept full afterwards. Saves from before the pyramid
  // may have too many at a rank: the ones with the least quarrel with V go down a rank.
  // Public so the gang screen can run it on opening: the hierarchy is always full by the time the player looks.
  public func EnsureRoster(core: ref<RealNRAGESystem>) -> Void {
    for gang in RNRules.NemesisFactions() {
      let made = 0;
      let rank = RNRules.MaxRank();
      while rank >= 2 {
        while core.CountAt(gang, rank) > RNRules.Seats(rank) {
          let low: ref<NemesisRecord>;
          for r in core.Records() {
            if r.alive && !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank && r.state != RNState.Hunting() {
              if !IsDefined(low) || r.hate < low.hate {
                low = r;
              }
            }
          }
          if !IsDefined(low) {
            break;
          }
          low.rank -= 1;
          RNLog("hierarchy: " + low.Name() + " moved down to " + RNRules.Title(gang, low.rank) + " (too many at rank " + ToString(rank) + ")");
        }
        while core.CountAt(gang, rank) < RNRules.Seats(rank) {
          if !IsDefined(core.NewMember(gang, rank)) {
            break;
          }
          made += 1;
        }
        rank -= 1;
      }
      while core.CountAt(gang, 1) < RNRules.BaseRecruits() {
        if !IsDefined(core.NewMember(gang, 1)) {
          break;
        }
        made += 1;
      }
      if made > 0 {
        RNLog("hierarchy: " + RNRules.FactionName(gang) + " +" + ToString(made) + " members");
      }
    }
  }

  // ---- off-screen life (Phase 3) ----

  // Every RNRules.WorldTickHours game hours, each faction may feud with a rival, lose a member to an NCPD arrest
  // or lose one to other causes. Long absences are caught up a few ticks at a time.
  private func WorldTick(core: ref<RealNRAGESystem>) -> Void {
    let now = core.Now();
    let step = RNRules.WorldTickHours() * RNRules.Hour();
    if core.LastLossRoll() == 0.0 {
      core.SetLastLossRoll(now);
      return;
    }
    let ticks = 0;
    while now - core.LastLossRoll() >= step && ticks < 4 {
      core.SetLastLossRoll(core.LastLossRoll() + step);
      for f in RNRules.NemesisFactions() {
        this.FactionTurn(core, f);
      }
      ticks += 1;
    }
    if now - core.LastLossRoll() >= step {
      core.SetLastLossRoll(now);
    }
  }

  private func FactionTurn(core: ref<RealNRAGESystem>, f: CName) -> Void {
    let roll = RandRange(0, 100);
    if roll < RNRules.FeudPercent() {
      let rivals = RNRules.Rivals(f);
      if ArraySize(rivals) > 0 {
        this.Feud(core, f, rivals[RandRange(0, ArraySize(rivals))]);
      }
      return;
    }
    roll -= RNRules.FeudPercent();
    if roll < RNRules.ArrestPercent() && !Equals(f, n"NCPD") && !Equals(f, n"Arasaka") && !Equals(f, n"Militech") {
      let who = this.RandomMember(core, f, 1, false);
      if IsDefined(who) {
        this.Remove(core, who, RNFate.Arrested());
        core.AddEvent(RNEventKind.Arrest(), f, n"NCPD", who.id, 0, who.rank);
      }
      return;
    }
    roll -= RNRules.ArrestPercent();
    if roll < RNRules.OtherDeathPercent() {
      let who = this.RandomMember(core, f, 2, true);
      if IsDefined(who) {
        this.Remove(core, who, RNFate.DiedOffscreen());
        core.AddEvent(RNEventKind.Died(), f, n"", who.id, 0, who.rank);
      }
    }
  }

  // Two members of rival factions meet. The higher rank usually wins; the winner gains renown, the loser is beaten
  // or killed. Nemeses who are hunting V right now stay out of it.
  private func Feud(core: ref<RealNRAGESystem>, a: CName, b: CName) -> Void {
    let x = this.RandomMember(core, a, 1, false);
    let y = this.RandomMember(core, b, 1, false);
    if !IsDefined(x) || !IsDefined(y) {
      return;
    }
    let xWins = RandRange(0, 100) < 50 + 10 * (x.rank - y.rank);
    let winner = xWins ? x : y;
    let loser = xWins ? y : x;
    winner.renown += loser.rank;
    // A head who would die here still gets his survival roll, as he would against V.
    let killed = RandRange(0, 100) < RNRules.FeudKillPercent();
    if killed && RNRules.IsBossRank(loser.rank) && RandRange(0, 100) < RNRules.BossSurvivePercent() {
      killed = false;
      loser.scars += 1;
      RNLog("feud: " + loser.Name() + " should have died but survived (head's survival roll)");
    }
    if killed {
      core.AddEvent(RNEventKind.FeudKill(), winner.gang, loser.gang, winner.id, loser.id, loser.rank);
      this.Remove(core, loser, RNFate.KilledInFeud());
    } else {
      core.AddEvent(RNEventKind.FeudWon(), winner.gang, loser.gang, winner.id, loser.id, loser.rank);
    }
    RNLog("feud: " + winner.Name() + " (" + RNRules.FactionName(winner.gang) + ") beat " + loser.Name()
      + " (" + RNRules.FactionName(loser.gang) + ")" + (loser.alive ? "" : ", who died"));
    if winner.hate > 0 {
      RNNotify(this.GetGameInstance(), winner.Nick() + " is making a name: beat " + loser.Nick() + " of the " + RNRules.FactionName(loser.gang) + ".");
    } else if !loser.alive && loser.hate > 0 {
      RNNotify(this.GetGameInstance(), loser.Nick() + " is dead, killed by the " + RNRules.FactionName(winner.gang) + ".");
    }
  }

  // A living member of the faction at minRank or above who isn't hunting V (noGrudge: only those who never met V).
  private func RandomMember(core: ref<RealNRAGESystem>, f: CName, minRank: Int32, noGrudge: Bool) -> ref<NemesisRecord> {
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.alive && !r.IsSpike() && Equals(r.gang, f) && r.rank >= minRank && r.state != RNState.Hunting()
        && (!noGrudge || r.hate == 0) {
        ArrayPush(pool, r);
      }
    }
    if ArraySize(pool) == 0 {
      return null;
    }
    return pool[RandRange(0, ArraySize(pool))];
  }

  // He leaves the hierarchy; his seat opens and the rank below steps up.
  private func Remove(core: ref<RealNRAGESystem>, r: ref<NemesisRecord>, fate: Int32) -> Void {
    r.alive = false;
    r.state = RNState.Dead();
    r.fate = fate;
    RNLog("hierarchy: " + r.Name() + " (" + RNRules.Title(r.gang, r.rank) + ") " + RNFate.Label(fate));
    this.FillSeat(core, r.gang, r.rank);
  }

  // A ranked member with no quarrel with V dies off-screen (headOnly: the head of the gang, for the dev key).
  private func LoseOffscreen(core: ref<RealNRAGESystem>, gang: CName, headOnly: Bool) -> Bool {
    let pool: array<ref<NemesisRecord>>;
    for r in core.Records() {
      if r.alive && !r.IsSpike() && Equals(r.gang, gang) && r.rank >= 2 && r.state != RNState.Hunting()
        && (headOnly ? r.rank == RNRules.MaxRank() : r.hate == 0) {
        ArrayPush(pool, r);
      }
    }
    if ArraySize(pool) == 0 {
      return false;
    }
    let gone = pool[RandRange(0, ArraySize(pool))];
    core.AddEvent(RNEventKind.Died(), gang, n"", gone.id, 0, gone.rank);
    this.Remove(core, gone, RNFate.DiedOffscreen());
    return true;
  }

  // Dev key: a world tick right now (every faction rolls for feuds, arrests and deaths).
  public func WorldTickNow() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let evBefore = core.Events();
    let before = ArraySize(evBefore);
    for f in RNRules.NemesisFactions() {
      this.FactionTurn(core, f);
    }
    let evAfter = core.Events();
    let after = ArraySize(evAfter);
    RNNotify(this.GetGameInstance(), "RealNRAGE dev: the streets moved on (" + ToString(Max(0, after - before)) + " new events).");
  }

  // Dev key: the head of the gang of the angriest nemesis dies, so the seats open and everyone moves up.
  public func OpenSeat() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 && (!IsDefined(best) || rec.hate > best.hate) {
        best = rec;
      }
    }
    let gang = IsDefined(best) ? best.gang : n"TygerClaws";
    if this.LoseOffscreen(core, gang, true) {
      RNNotify(this.GetGameInstance(), "RealNRAGE dev: the " + RNRules.Title(gang, RNRules.MaxRank()) + " of the "
        + RNRules.FactionName(gang) + " is dead. Seats opened down the ladder.");
    }
  }

  // Dev key: the head of the next faction (in roster order, one faction per press) comes after V now, as a boss.
  // Needs V on foot, out of combat, and no hunt running.
  public func BossTest() -> Void {
    let game = this.GetGameInstance();
    let core = RealNRAGESystem.Get(game);
    let player = GetPlayer(game);
    if !IsDefined(core) || !IsDefined(player) {
      return;
    }
    if this.m_huntRecId != 0 {
      RNNotify(game, "RealNRAGE dev: a hunt is already running.");
      return;
    }
    this.EnsureRoster(core);
    let factions = RNRules.NemesisFactions();
    let tries = 0;
    while tries < ArraySize(factions) {
      let gang = factions[this.m_bossTestIdx % ArraySize(factions)];
      this.m_bossTestIdx += 1;
      tries += 1;
      for rec in core.Records() {
        if rec.alive && !rec.IsSpike() && Equals(rec.gang, gang) && RNRules.IsBossRank(rec.rank) {
          this.m_bossTest = true;
          RNLog("boss test: " + rec.Describe());
          this.StartHunt(core, player, rec);
          this.EnsureTicking();
          if this.m_huntRecId == 0 {
            this.m_bossTest = false;
            RNNotify(game, "RealNRAGE dev: no room to spawn here, try somewhere more open.");
          }
          return;
        }
      }
    }
    RNNotify(game, "RealNRAGE dev: no living faction head found.");
  }

  // Rows for the hierarchy screen (dev overlay), one per member of a gang, head first:
  //   rank|title|name|hate|beaten|scars|state|hours until he comes for V|alive
  public func HierarchyRows(faction: String) -> array<String> {
    let gang = StringToName(faction);
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let rows: array<String>;
    if !IsDefined(core) {
      return rows;
    }
    let now = core.Now();
    let rank = RNRules.MaxRank();
    while rank >= 1 {
      for r in core.Records() {
        if !r.IsSpike() && Equals(r.gang, gang) && r.rank == rank {
          let hours = r.alive && r.state == RNState.Waiting() ? MaxF(0.0, (r.returnAt - now) / RNRules.Hour()) : 0.0;
          ArrayPush(rows, ToString(r.rank) + "|" + RNRules.Title(r.gang, r.rank) + "|" + r.Name() + "|" + ToString(r.hate)
            + "|" + ToString(r.timesBeatenByV) + "|" + ToString(r.scars) + "|" + RNState.Label(r.state)
            + "|" + FloatToStringPrec(hours, 1) + "|" + ToString(r.alive));
        }
      }
      rank -= 1;
    }
    return rows;
  }

  public func FactionList() -> array<String> {
    let out: array<String>;
    for f in RNRules.NemesisFactions() {
      ArrayPush(out, NameToString(f) + "|" + RNRules.FactionName(f));
    }
    return out;
  }

  // Promotion: swap him to a tougher record for his new rank, same body type. His name stays; his look
  // changes (the old appearance belongs to the old record), and the new look is kept from his next spawn on.
  private func Rechrome(rec: ref<NemesisRecord>) -> Bool {
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(rec.recordID));
    let options = RNChrome.ForRank(rec.gang, rec.rank, female);
    let valid: array<TweakDBID>;
    for id in options {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(valid, id);
      } else {
        RNLog("chrome: record missing in this game version: " + TDBID.ToStringDEBUG(id));
      }
    }
    if ArraySize(valid) == 0 {
      return false;
    }
    let pick = valid[RandRange(0, ArraySize(valid))];
    RNLog("chrome: " + rec.Name() + " " + TDBID.ToStringDEBUG(rec.recordID) + " -> " + TDBID.ToStringDEBUG(pick));
    rec.recordID = pick;
    rec.appearance = n"";
    return true;
  }

  // ---- the hunt ----

  public func Tick() -> Void {
    let game = this.GetGameInstance();
    let player = GetPlayer(game);
    let core = RealNRAGESystem.Get(game);
    if IsDefined(player) && IsDefined(core) {
      this.EnsureRoster(core);
      this.WorldTick(core);
      this.TickHunt(core, player);
    }
    this.ScheduleTick();
  }

  private func TickHunt(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>) -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    let vPos = player.GetWorldPosition();

    if this.m_huntRecId != 0 {
      let rec = core.FindRecord(this.m_huntRecId);
      let gone = !des.IsSpawned(this.m_huntNemesisId) && !des.IsSpawning(this.m_huntNemesisId);
      let far = false;
      let him = des.GetEntity(this.m_huntNemesisId) as GameObject;
      if IsDefined(him) {
        far = Vector4.Distance(vPos, him.GetWorldPosition()) > 250.0;
      }
      if !IsDefined(rec) || gone || far {
        if IsDefined(rec) && rec.alive {
          rec.state = RNState.Waiting();
          rec.returnAt = core.Now() + 2.0 * RNRules.Hour();
          RNLog("hunt lost V: " + rec.Describe());
        }
        this.EndHunt(true);
      }
      return;
    }

    if this.m_hasLeftovers && Vector4.Distance(vPos, this.m_leftoverAt) > 120.0 {
      des.DeleteTagged(n"RealNRAGE.Hunt");
      this.m_hasLeftovers = false;
      RNLog("cleaned up hunt leftovers");
    }

    if player.IsInCombat() || VehicleComponent.IsMountedToVehicle(this.GetGameInstance(), player) {
      return;
    }
    let due = this.NextDue(core);
    if IsDefined(due) {
      this.StartHunt(core, player, due);
    }
  }

  // The waiting nemesis whose time has come and who hates V most.
  private func NextDue(core: ref<RealNRAGESystem>) -> ref<NemesisRecord> {
    let now = core.Now();
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 && rec.state == RNState.Waiting() && rec.returnAt <= now {
        if !IsDefined(best) || rec.hate > best.hate {
          best = rec;
        }
      }
    }
    return best;
  }

  // Dev key: bring the next nemesis now, whatever the clock says.
  public func HuntNow() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 && rec.state == RNState.Waiting() {
        if !IsDefined(best) || rec.hate > best.hate {
          best = rec;
        }
      }
    }
    if !IsDefined(best) {
      RNLog("hunt now: no waiting nemesis");
      RNNotify(this.GetGameInstance(), "RealNRAGE: no nemesis is waiting");
      return;
    }
    best.returnAt = 0.0;
    this.EnsureTicking();
    if this.m_huntRecId != 0 {
      RNNotify(this.GetGameInstance(), best.Nick() + " is next, once the current hunt is over.");
    }
    RNLog("hunt now: " + best.Describe() + " is due (hunts start out of combat and on foot)");
  }

  // Dev key: the angriest waiting nemesis climbs one rank (with new chrome) if a seat above is empty.
  public func PromoteNext() -> Void {
    let core = RealNRAGESystem.Get(this.GetGameInstance());
    let best: ref<NemesisRecord>;
    for rec in core.Records() {
      if rec.alive && !rec.IsSpike() && rec.hate > 0 && rec.state == RNState.Waiting() {
        if !IsDefined(best) || rec.hate > best.hate {
          best = rec;
        }
      }
    }
    if !IsDefined(best) {
      RNNotify(this.GetGameInstance(), "RealNRAGE: no nemesis is waiting");
      return;
    }
    if this.ClimbIfSeat(core, best) {
      RNLog("promote (dev): " + best.Describe());
      RNNotify(this.GetGameInstance(), best.Nick() + " is now " + RNRules.Title(best.gang, best.rank) + ".");
    } else {
      RNNotify(this.GetGameInstance(), best.Nick() + " stays " + RNRules.Title(best.gang, best.rank) + ": no empty seat above.");
    }
  }

  private func StartHunt(core: ref<RealNRAGESystem>, player: ref<PlayerPuppet>, rec: ref<NemesisRecord>) -> Void {
    let spot: Vector4;
    if !this.FindSpot(player, spot) {
      RNLog("hunt: no spot on the navmesh behind V, will try again");
      return;
    }
    // Nemeses promoted before chrome existed (or whose record vanished) catch up here.
    let female = RNRules.IsFemaleRecordName(TDBID.ToStringDEBUG(rec.recordID));
    let tier = RNChrome.ForRank(rec.gang, rec.rank, female);
    if rec.rank >= 2 && !ArrayContains(tier, rec.recordID) {
      this.Rechrome(rec);
    }
    let des = GameInstance.GetDynamicEntitySystem();
    let spec = new DynamicEntitySpec();
    spec.recordID = rec.recordID;
    if NotEquals(rec.appearance, n"") {
      spec.appearanceName = rec.appearance;
    }
    spec.position = spot;
    spec.orientation = player.GetWorldOrientation();
    spec.persistState = false;
    spec.persistSpawn = false;
    spec.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Nemesis"];
    // The head of a faction fights as a boss: boss rules and health bar always, and a borrowed boss body when his
    // gang has one for his body type. The borrowed record is not saved; his own stays for everything else.
    if RNRules.IsBossRank(rec.rank) || this.m_bossTest {
      ArrayPush(spec.tags, n"RealNRAGE.Boss");
      let boss: TweakDBID;
      if RNBosses.Pick(rec.gang, rec.female, rec.id, boss) {
        spec.recordID = boss;
        spec.appearanceName = n"";
        ArrayPush(spec.tags, n"RealNRAGE.BossBody");
        RNLog("boss: " + rec.Name() + " fights as " + TDBID.ToStringDEBUG(boss));
      } else {
        RNLog("boss: no boss body for " + NameToString(rec.gang) + (rec.female ? " (female)" : " (male)") + ", " + rec.Name() + " keeps his own record");
      }
    }
    this.m_bossTest = false;
    this.m_huntNemesisId = des.CreateEntity(spec);
    ArrayClear(this.m_huntIds);
    ArrayPush(this.m_huntIds, this.m_huntNemesisId);
    core.LinkEntity(this.m_huntNemesisId, rec.id);

    let backup = RNRules.BackupCount(rec.rank);
    let i = 0;
    while i < backup {
      let b = new DynamicEntitySpec();
      b.recordID = this.BackupRecord(rec, i);
      b.position = spot;
      b.position.X += RandRangeF(-3.0, 3.0);
      b.position.Y += RandRangeF(-3.0, 3.0);
      b.orientation = spec.orientation;
      b.persistState = false;
      b.persistSpawn = false;
      b.tags = [n"RealNRAGE", n"RealNRAGE.Hunt", n"RealNRAGE.Backup"];
      ArrayPush(this.m_huntIds, des.CreateEntity(b));
      i += 1;
    }

    this.m_huntRecId = rec.id;
    rec.state = RNState.Hunting();
    RNLog("hunt started: " + rec.Describe() + " with " + ToString(backup) + " backup");
    let line = rec.scars > 0 && rec.timesBeatenByV == 0
      ? rec.Nick() + " survived. And the " + RNRules.FactionName(rec.gang) + " want you dead."
      : RNRules.Title(rec.gang, rec.rank) + " " + rec.Name() + " is hunting you.";
    RNNotify(this.GetGameInstance(), line);
  }

  // Plain gangers of his own gang for backup, either body; his own record if the gang has none listed.
  private func BackupRecord(rec: ref<NemesisRecord>, i: Int32) -> TweakDBID {
    let list = RNChrome.Backup(rec.gang, i % 2 == 1);
    let valid: array<TweakDBID>;
    for id in list {
      if IsDefined(TweakDBInterface.GetCharacterRecord(id)) {
        ArrayPush(valid, id);
      }
    }
    if ArraySize(valid) == 0 {
      return rec.recordID;
    }
    return valid[RandRange(0, ArraySize(valid))];
  }

  // About 30 m behind V, on the human navmesh, so nobody spawns inside a wall.
  private func FindSpot(player: ref<PlayerPuppet>, out spot: Vector4) -> Bool {
    let nav = GameInstance.GetNavigationSystem(this.GetGameInstance());
    let pos = player.GetWorldPosition();
    let fwd = player.GetWorldForward();
    let tries: array<Float> = [30.0, 22.0, 15.0];
    for d in tries {
      let c = pos;
      c.X -= fwd.X * d;
      c.Y -= fwd.Y * d;
      let r = nav.FindPointInSphereOnlyHumanNavmesh(c, 6.0, NavGenAgentSize.Human, false);
      if Equals(r.status, worldNavigationRequestStatus.OK) {
        spot = r.point;
        return true;
      }
    }
    return false;
  }

  private func EndHunt(despawnNow: Bool) -> Void {
    if despawnNow {
      GameInstance.GetDynamicEntitySystem().DeleteTagged(n"RealNRAGE.Hunt");
      this.m_hasLeftovers = false;
    } else {
      // Leave the bodies where they fell; clean up once V walks away.
      let player = GetPlayer(this.GetGameInstance());
      if IsDefined(player) {
        this.m_leftoverAt = player.GetWorldPosition();
        this.m_hasLeftovers = true;
      }
    }
    this.m_huntRecId = 0;
    ArrayClear(this.m_huntIds);
  }

  private cb func OnHuntAttached(event: ref<EntityLifecycleEvent>) {
    let npc = event.GetEntity() as ScriptedPuppet;
    if !IsDefined(npc) {
      return;
    }
    let game = npc.GetGame();
    let player = GetPlayer(game);
    let core = RealNRAGESystem.Get(game);
    // Entity/Attached fires again whenever he streams back in (seen 27 times in one hunt): set him up once only,
    // or the stat modifiers stack.
    if !this.FirstAttach(npc.GetEntityID()) {
      return;
    }
    let rec = core.RecordForEntity(npc.GetEntityID());
    if IsDefined(rec) {
      let des = GameInstance.GetDynamicEntitySystem();
      let bossBody = des.IsTagged(npc.GetEntityID(), n"RealNRAGE.BossBody");
      // A borrowed boss body's look belongs to that boss's record, not his own: don't keep it.
      if Equals(rec.appearance, n"") && !bossBody {
        rec.appearance = npc.GetCurrentAppearanceName();
      }
      let health = bossBody ? RNRules.BossRecordHealthMultiplier() : RNRules.HealthMultiplier(rec.rank);
      if des.IsTagged(npc.GetEntityID(), n"RealNRAGE.Boss") && !bossBody {
        health = RNRules.HealthMultiplier(RNRules.MaxRank());
      }
      let stats = GameInstance.GetStatsSystem(game);
      let id = Cast<StatsObjectID>(npc.GetEntityID());
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, health));
      stats.AddModifier(id, RPGManager.CreateStatModifier(gamedataStatType.PowerLevel, gameStatModifierType.Additive, RNRules.LevelBonus(rec.rank)));
      RNLog("hunter attached: " + rec.Describe());
    }
    if IsDefined(player) {
      npc.GetAttitudeAgent().SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
      TargetTrackingExtension.InjectThreat(npc, player);
      // A head shows the boss health bar from the start of the fight, not only after V's first hit.
      let asNpc = npc as NPCPuppet;
      if IsDefined(asNpc) && asNpc.IsBoss() {
        BossHealthBarGameController.ReevaluateBossHealthBar(asNpc, player);
      }
    }
  }
}

public class NemesisTick extends DelayCallback {
  public let director: wref<NemesisDirector>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.Tick();
    }
  }
}

public class NemesisKnockoutCheck extends DelayCallback {
  public let director: wref<NemesisDirector>;
  public let npc: wref<ScriptedPuppet>;

  public func Call() -> Void {
    if IsDefined(this.director) {
      this.director.ConfirmKnockout(this.npc);
    }
  }
}
