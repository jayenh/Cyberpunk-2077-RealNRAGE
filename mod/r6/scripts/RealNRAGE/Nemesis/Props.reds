module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// Props (Phase 5, data layer step 5): the game's own props, spawned by template path (spike D4), dress the places
// the mod makes. Script only: the props need no record or archive of ours, so there is nothing for the data layer to
// carry, and where they go depends on run-time spots.
//   - aftermath scenes (LC2c): NCPD holotape and crime-scene lights at a killing or an arrest; empties and cigarette
//     ends where a gang has just taken a hideout. They go with the scene.
//   - held hideouts (Turf shows on the street): litter at the door of a hideout a gang holds, while V is near.
//     Gone when V moves off or the hideout changes hands.
// None of it is saved (persistSpawn off); every prop carries the RealNRAGE tag. Graffiti was left out: the game's
// graffiti props are effect spawners with no effect of their own, so it would need assets of ours.

public abstract class RNPropRules {
  public static func Holotape() -> ResRef { return r"base\\quest\\main_quests\\prologue\\q001\\entities\\q001_police_holotape.ent"; }
  public static func HolotapeLook() -> CName { return n"q001_police_holotape_default"; }
  // Lights only (no mesh, not a GameObject: never cast it).
  public static func SceneLights() -> ResRef { return r"base\\fx\\quest\\q001\\crime_scene_holograms\\q001_holograms_lights.ent"; }
  public static func Beer() -> ResRef { return r"base\\environment\\decoration\\food\\drinks\\drink_bottle\\_destructible\\drink_bottle_e_beer_dst.ent"; }
  public static func Cigarette() -> ResRef { return r"base\\open_world\\props\\accessories_cigarette_a.ent"; }
  public static func Can() -> ResRef { return r"base\\open_world\\props\\synthetic_can_h_soda_trash.ent"; }
  public static func Wrapper() -> ResRef { return r"base\\open_world\\props\\trash_packaging_g.ent"; }

  // Litter at a held hideout: 0 beer, 1 cigarette, 2 can, 3 wrapper, for roll 0..99.
  public static func Litter(roll: Int32) -> Int32 {
    if roll < 40 { return 0; }
    if roll < 65 { return 1; }
    if roll < 85 { return 2; }
    return 3;
  }

  public static func LitterPath(kind: Int32) -> ResRef {
    switch kind {
      case 0: return RNPropRules.Beer();
      case 1: return RNPropRules.Cigarette();
      case 2: return RNPropRules.Can();
    }
    return RNPropRules.Wrapper();
  }

  // Held hideouts get their litter when V is this close, and lose it past the second distance.
  public static func HideoutNear() -> Float { return 70.0; }
  public static func HideoutFar() -> Float { return 140.0; }
  public static func MaxDressed() -> Int32 { return 3; }

  public static func SelfTest() -> Void {
    let failed = 0;
    failed += RNRules.Expect("props: litter ends", RNPropRules.Litter(0) * 10 + RNPropRules.Litter(99), 3);
    failed += RNRules.Expect("props: distances", RNPropRules.HideoutNear() < RNPropRules.HideoutFar() ? 1 : 0, 1);
    if failed == 0 {
      RNLog("props self-test passed");
    }
  }
}

public abstract class RNProps {
  // One prop on the ground near centre (on the walkable mesh when there is one), turned at random.
  public static func Drop(game: GameInstance, path: ResRef, look: CName, centre: Vector4, radius: Float, yaw: Float) -> EntityID {
    let a = RandRangeF(0.0, 6.2831);
    let p = new Vector4(centre.X + CosF(a) * radius, centre.Y + SinF(a) * radius, centre.Z, 1.0);
    let snap = GameInstance.GetNavigationSystem(game).FindPointInSphereOnlyHumanNavmesh(p, 1.5, NavGenAgentSize.Human, false);
    if Equals(snap.status, worldNavigationRequestStatus.OK) && AbsF(snap.point.Z - centre.Z) < 2.0 {
      p = snap.point;
    }
    return RNProps.At(game, path, look, p, yaw < 0.0 ? RandRangeF(0.0, 6.2831) : yaw);
  }

  public static func At(game: GameInstance, path: ResRef, look: CName, p: Vector4, yaw: Float) -> EntityID {
    let spec = new DynamicEntitySpec();
    spec.templatePath = path;
    if NotEquals(look, n"") {
      spec.appearanceName = look;
    }
    spec.position = p;
    spec.orientation = Quaternion.BuildFromDirectionVector(new Vector4(CosF(yaw), SinF(yaw), 0.0, 0.0), new Vector4(0.0, 0.0, 1.0, 0.0));
    spec.persistState = false;
    spec.persistSpawn = false;
    spec.tags = [n"RealNRAGE", n"RealNRAGE.Prop"];
    return GameInstance.GetDynamicEntitySystem().CreateEntity(spec);
  }

  // Props for an aftermath scene, added to its ids so they go with it. kind: 0 killing, 1 arrest, 2 hideout taken.
  public static func Scene(game: GameInstance, kind: Int32, centre: Vector4, out ids: array<EntityID>) -> Void {
    if kind == 0 || kind == 1 {
      // Tape on three sides, facing the middle, and the hologram lights over the spot.
      let turn = RandRangeF(0.0, 6.2831);
      let i = 0;
      while i < 3 {
        let a = turn + 2.0944 * Cast<Float>(i);
        let p = new Vector4(centre.X + CosF(a) * 3.5, centre.Y + SinF(a) * 3.5, centre.Z, 1.0);
        let snap = GameInstance.GetNavigationSystem(game).FindPointInSphereOnlyHumanNavmesh(p, 1.5, NavGenAgentSize.Human, false);
        if Equals(snap.status, worldNavigationRequestStatus.OK) && AbsF(snap.point.Z - centre.Z) < 2.0 {
          p = snap.point;
        }
        ArrayPush(ids, RNProps.At(game, RNPropRules.Holotape(), RNPropRules.HolotapeLook(), p, a + 1.5708));
        i += 1;
      }
      if kind == 0 {
        ArrayPush(ids, RNProps.At(game, RNPropRules.SceneLights(), n"", centre, 0.0));
      }
      ArrayPush(ids, RNProps.Drop(game, RNPropRules.Cigarette(), n"", centre, 1.5, -1.0));
    } else if kind == 2 {
      let n = RandRange(3, 6);
      let j = 0;
      while j < n {
        ArrayPush(ids, RNProps.Drop(game, RNPropRules.LitterPath(RNPropRules.Litter(RandRange(0, 100))), n"", centre, RandRangeF(1.0, 4.0), -1.0));
        j += 1;
      }
    }
  }
}

// Litter at the hideouts a gang holds near V. Not saved; checked on the Living City tick.
public class RNHideoutProps extends IScriptable {
  private let m_hideout: array<Int32>;
  private let m_gang: array<CName>;
  private let m_ids: array<array<EntityID>>;

  public func Tick(game: GameInstance, player: ref<PlayerPuppet>, on: Bool) -> Void {
    let turf = RNTurfSystem.Get(game);
    let vPos = player.GetWorldPosition();
    // Let go of litter V has left behind, that belongs to a gang no longer there, or when the feature is off.
    let i = ArraySize(this.m_hideout) - 1;
    while i >= 0 {
      let h = turf.FindHideout(this.m_hideout[i]);
      if !on || !IsDefined(h) || NotEquals(h.gang, this.m_gang[i]) || Vector4.Distance(vPos, h.Position()) > RNPropRules.HideoutFar() {
        this.Clear(i);
      }
      i -= 1;
    }
    if !on || ArraySize(this.m_hideout) >= RNPropRules.MaxDressed() {
      return;
    }
    for h in turf.Hideouts() {
      if NotEquals(h.gang, n"") && !ArrayContains(this.m_hideout, h.id) && ArraySize(this.m_hideout) < RNPropRules.MaxDressed()
        && Vector4.Distance(vPos, h.Position()) < RNPropRules.HideoutNear() && RNSpawnSpot.OutOfSight(game, player, h.Position()) {
        let ids: array<EntityID>;
        let n = RandRange(3, 6);
        let k = 0;
        while k < n {
          ArrayPush(ids, RNProps.Drop(game, RNPropRules.LitterPath(RNPropRules.Litter(RandRange(0, 100))), n"", h.Position(), RandRangeF(1.0, 4.5), -1.0));
          k += 1;
        }
        ArrayPush(this.m_hideout, h.id);
        ArrayPush(this.m_gang, h.gang);
        ArrayPush(this.m_ids, ids);
        RNLog("props: " + ToString(n) + " at the " + NameToString(h.gang) + " hideout #" + ToString(h.id));
      }
    }
  }

  private func Clear(i: Int32) -> Void {
    let des = GameInstance.GetDynamicEntitySystem();
    for id in this.m_ids[i] {
      des.DeleteEntity(id);
    }
    ArrayErase(this.m_hideout, i);
    ArrayErase(this.m_gang, i);
    ArrayErase(this.m_ids, i);
  }
}
