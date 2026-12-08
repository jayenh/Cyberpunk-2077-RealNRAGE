module RealNRAGE.Core

// Phase 3 groundwork: where the factions are (hideouts) and how they stand with each other (relations, wars).
//
// Hideouts are learned, not hand-placed: wherever the game itself puts a faction's gangers (their turf), the spot is
// remembered as one of that faction's hideouts. Tracked leads hole up at a hideout and wait there (James, 00:16: a
// location like the RDR2 camps, not a spawn on V); rivals at war raid each other's hideouts and they change hands;
// V can clear one by beating the member who holds it.

public class RNHideout {
  public persistent let id: Int32;
  // Who holds it now (n"" while it lies empty after V cleared it).
  public persistent let gang: CName;
  // Who it was first seen with.
  public persistent let founder: CName;
  public persistent let district: TweakDBID;
  public persistent let x: Float;
  public persistent let y: Float;
  public persistent let z: Float;
  // Game time it last changed hands (or was found).
  public persistent let changedAt: Float;
  // The member who runs it, if V has a lead on them (0 if none).
  public persistent let holderRecId: Int32;

  public func Position() -> Vector4 {
    return new Vector4(this.x, this.y, this.z, 1.0);
  }
}

// How two factions stand. a < b by name, one entry per pair; made on first use.
public class RNRelation {
  public persistent let a: CName;
  public persistent let b: CName;
  // -100 (blood feud) .. 100 (allies).
  public persistent let value: Int32;
  public persistent let war: Bool;
  public persistent let since: Float;
}

// Arrival at a tracked lead's hideout (Director.CampPoll; rules.yaml Camp.*).
public abstract class RNCampRules {
  // V within this of the hideout: they may be placed.
  public static func SpawnDistance() -> Float { return RNData.Float("Camp.SpawnDistance", 150.0); }
  // Closer than this with the spot in V's view: wait for it to be out of sight or behind V...
  public static func InViewMinDistance() -> Float { return RNData.Float("Camp.InViewMinDistance", 100.0); }
  // ...for at most this many real seconds, then place them anyway.
  public static func WaitSeconds() -> Float { return RNData.Float("Camp.WaitSeconds", 20.0); }
  // Never closer than this to V, behind V or out of sight or not (play test 2026-12-08: placed 7 m off).
  public static func MinDistance() -> Float { return RNData.Float("Camp.MinDistance", 60.0); }
}

// Pure rules, no game calls (self-tested).
public abstract class RNTurfRules {
  // Two hideouts closer than this are the same place.
  public static func Spacing() -> Float { return 150.0; }
  public static func MaxPerGang() -> Int32 { return 10; }
  public static func MaxHideouts() -> Int32 { return 130; }
  // A lead's hideout is at least this far from V when it is chosen, so V has somewhere to go.
  public static func LeadMinDistance() -> Float { return 200.0; }
  // V within this distance of a pinned hideout: the lead and their people are placed there.
  public static func CampSpawnDistance() -> Float { return 110.0; }
  // V further than this from the hideout: they are taken out of the world again (they stay there).
  public static func CampDespawnDistance() -> Float { return 380.0; }
  // A hideout V cleared lies empty this long before someone moves in.
  public static func EmptyHours() -> Float { return 48.0; }

  // Where each pair starts: the rivalries of RNRules.Rivals are -45, the corps and NCPD against the street -20,
  // everyone else -10.
  public static func StartValue(a: CName, b: CName) -> Int32 {
    let ra = RNRules.Rivals(a);
    let rb = RNRules.Rivals(b);
    if ArrayContains(ra, b) || ArrayContains(rb, a) {
      return -45;
    }
    if NotEquals(RNTurfRules.IsAuthority(a), RNTurfRules.IsAuthority(b)) {
      return -20;
    }
    return -10;
  }

  public static func IsAuthority(f: CName) -> Bool {
    return Equals(f, n"NCPD") || Equals(f, n"Arasaka") || Equals(f, n"Militech");
  }

  // War breaks out at -70 or below and holds until relations climb back above -40.
  public static func WarAt() -> Int32 { return -70; }
  public static func PeaceAt() -> Int32 { return -40; }
  public static func IsWar(value: Int32, wasWar: Bool) -> Bool {
    return wasWar ? value <= RNTurfRules.PeaceAt() : value <= RNTurfRules.WarAt();
  }

  // Each world tick relations drift 1 back toward where they started.
  public static func Drift(value: Int32, start: Int32) -> Int32 {
    if value < start {
      return Min(start, value + 1);
    }
    if value > start {
      return Max(start, value - 1);
    }
    return value;
  }

  // What a street fight does to the pair: a kill hurts more.
  public static func FeudShift(killed: Bool) -> Int32 {
    return killed ? -15 : -8;
  }

  // Old rivals flare up now and then (percent per world tick, and by how much), so wars break out within a few
  // in-game days of play rather than never.
  public static func FlarePercent() -> Int32 { return 6; }
  public static func FlareShift() -> Int32 { return -15; }

  // Strength of a faction for a raid: its living members weighted by rank (rank 5 counts 5).
  // Chance in percent that an attacker of strength s takes a hideout from a defender of strength d.
  public static func RaidPercent(s: Int32, d: Int32) -> Int32 {
    if s + d <= 0 {
      return 0;
    }
    return RNRules.Clamp(15 + 50 * s / (s + d), 15, 75);
  }

  // Percent per world tick that two warring factions fight over a hideout.
  public static func RaidChance() -> Int32 { return 35; }

  // Rumours: when V frightens one faction, the others on the same streets hear a share of it.
  public static func RumourShare(delta: Int32) -> Int32 {
    return delta / 4;
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    if RNTurfRules.StartValue(n"TygerClaws", n"Maelstrom") != -45 { failed += 1; }
    if RNTurfRules.StartValue(n"NCPD", n"TheMox") != -20 { failed += 1; }
    if RNTurfRules.StartValue(n"TheMox", n"Wraiths") != -10 { failed += 1; }
    if !RNTurfRules.IsWar(-70, false) || RNTurfRules.IsWar(-69, false) { failed += 1; }
    if !RNTurfRules.IsWar(-41, true) || RNTurfRules.IsWar(-39, true) { failed += 1; }
    if RNTurfRules.Drift(-50, -45) != -49 || RNTurfRules.Drift(-44, -45) != -45 { failed += 1; }
    if RNTurfRules.RaidPercent(0, 0) != 0 || RNTurfRules.RaidPercent(10, 10) != 40 || RNTurfRules.RaidPercent(100, 0) != 65 { failed += 1; }
    if RNTurfRules.RumourShare(10) != 2 || RNTurfRules.RumourShare(-8) != -2 { failed += 1; }
    if failed > 0 {
      RNLog("turf rules self-test: " + ToString(failed) + " FAILED");
    }
    return failed;
  }
}

public class RNTurfSystem extends ScriptableSystem {
  private persistent let m_hideouts: array<ref<RNHideout>>;
  private persistent let m_nextHideoutId: Int32;
  private persistent let m_relations: array<ref<RNRelation>>;

  public static func Get(game: GameInstance) -> ref<RNTurfSystem> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"RealNRAGE.Core.RNTurfSystem") as RNTurfSystem;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    RNLog("turf: " + ToString(ArraySize(this.m_hideouts)) + " hideouts, " + ToString(ArraySize(this.m_relations)) + " relations, "
      + ToString(this.WarCount()) + " wars");
  }

  // ---- hideouts ----

  public func Hideouts() -> array<ref<RNHideout>> {
    return this.m_hideouts;
  }

  public func FindHideout(id: Int32) -> ref<RNHideout> {
    for h in this.m_hideouts {
      if h.id == id {
        return h;
      }
    }
    return null;
  }

  public func Nearest(pos: Vector4, out dist: Float) -> ref<RNHideout> {
    let best: ref<RNHideout>;
    dist = 1000000.0;
    for h in this.m_hideouts {
      let d = Vector4.Distance(pos, h.Position());
      if d < dist {
        dist = d;
        best = h;
      }
    }
    return best;
  }

  public func CountFor(gang: CName) -> Int32 {
    let n = 0;
    for h in this.m_hideouts {
      if Equals(h.gang, gang) {
        n += 1;
      }
    }
    return n;
  }

  // A faction's ganger stands here: remember the place as one of its hideouts, unless one is already close by.
  public func Learn(gang: CName, pos: Vector4, district: TweakDBID, now: Float) -> ref<RNHideout> {
    let d: Float;
    let near = this.Nearest(pos, d);
    if IsDefined(near) && d < RNTurfRules.Spacing() {
      return near;
    }
    let founded = 0;
    for h in this.m_hideouts {
      if Equals(h.founder, gang) {
        founded += 1;
      }
    }
    if founded >= RNTurfRules.MaxPerGang() || ArraySize(this.m_hideouts) >= RNTurfRules.MaxHideouts() {
      return null;
    }
    let h = new RNHideout();
    this.m_nextHideoutId += 1;
    h.id = this.m_nextHideoutId;
    h.gang = gang;
    h.founder = gang;
    h.district = district;
    h.x = pos.X;
    h.y = pos.Y;
    h.z = pos.Z;
    h.changedAt = now;
    ArrayPush(this.m_hideouts, h);
    RNLog("turf: new " + RNRules.FactionName(gang) + " hideout #" + ToString(h.id) + " in " + RNStreetSystem.DistrictName(district));
    return h;
  }

  // A hideout of gang for a lead to hole up in: in the given district if there is one, at least minDist from V,
  // nearest to V among those. Falls back to any of the gang's hideouts.
  public func PickFor(gang: CName, district: TweakDBID, vPos: Vector4, minDist: Float) -> ref<RNHideout> {
    let best: ref<RNHideout>;
    let bestScore = 100000000.0;
    for h in this.m_hideouts {
      if Equals(h.gang, gang) {
        let d = Vector4.Distance(vPos, h.Position());
        let score = d;
        // Never one on top of V (play test 14:38): a lead there leads nowhere.
        if d < minDist {
          score = 100000000.0;
        }
        if TDBID.IsValid(district) && h.district != district {
          score += 20000.0;
        }
        if score < bestScore && d >= minDist {
          bestScore = score;
          best = h;
        }
      }
    }
    return best;
  }

  public func Districts(gang: CName) -> array<TweakDBID> {
    let out: array<TweakDBID>;
    for h in this.m_hideouts {
      if Equals(h.gang, gang) && TDBID.IsValid(h.district) && !ArrayContains(out, h.district) {
        ArrayPush(out, h.district);
      }
    }
    return out;
  }

  // ---- relations ----

  public func Relation(a: CName, b: CName) -> ref<RNRelation> {
    let x = a;
    let y = b;
    if StrCmp(NameToString(a), NameToString(b)) > 0 {
      x = b;
      y = a;
    }
    for r in this.m_relations {
      if Equals(r.a, x) && Equals(r.b, y) {
        return r;
      }
    }
    let r = new RNRelation();
    r.a = x;
    r.b = y;
    r.value = RNTurfRules.StartValue(x, y);
    ArrayPush(this.m_relations, r);
    return r;
  }

  public func Relations() -> array<ref<RNRelation>> {
    return this.m_relations;
  }

  public func WarCount() -> Int32 {
    let n = 0;
    for r in this.m_relations {
      if r.war {
        n += 1;
      }
    }
    return n;
  }

  public func Wars() -> array<ref<RNRelation>> {
    let out: array<ref<RNRelation>>;
    for r in this.m_relations {
      if r.war {
        ArrayPush(out, r);
      }
    }
    return out;
  }

  public func AtWar(a: CName, b: CName) -> Bool {
    return this.Relation(a, b).war;
  }

  // The factions gang is at war with.
  public func Enemies(gang: CName) -> array<CName> {
    let out: array<CName>;
    for r in this.m_relations {
      if r.war {
        if Equals(r.a, gang) {
          ArrayPush(out, r.b);
        } else if Equals(r.b, gang) {
          ArrayPush(out, r.a);
        }
      }
    }
    return out;
  }
}
