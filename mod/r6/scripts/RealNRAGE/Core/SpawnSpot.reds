module RealNRAGE.Core

// Where hunters, street groups and rivals may turn up (James 17:45: a hunter spawned in a building and was moved out
// into the air; things must never appear in plain sight). A spot is only used if it is on V's level, under the same
// kind of cover as V (open sky or a roof), and V cannot see it appear: a wall or building is in the way, or it is
// behind V, out of the camera's view; and V can be reached on foot without a long detour.
public abstract class RNSpawnSpot {
  // Highest it may be above or below V's feet (metres): a street, not a rooftop or a building's upper floor.
  public static func MaxHeightDifference() -> Float { return 2.5; }
  // Behind V: the angle between V's facing and the spot is wider than this (cosine, about 72 degrees).
  // How far above or below V a camp may stand (a street, not a rooftop; a little more than for hunters, as the hideout lies far off).
  public static func CampHeightDifference() -> Float { return 6.0; }
  public static func BehindCos() -> Float { return 0.3; }
  // How high a roof check looks (metres).
  public static func RoofCheckHeight() -> Float { return 14.0; }

  // V is somewhere safe: in a zone the game calls safe (Lizzie's Bar, the Afterlife, clinics...: PSM zone 2), or in a
  // small area the game names as a home or a refuge. Log 23:06: V's default apartment reports zone 1 (public), so the
  // area's own name is checked too (the game's District records go down to places like LittleChina_VApartment).
  // An indoors check was tried and dropped (James 13:15: covered walkways counted).
  public static func SafeHere(game: GameInstance, player: ref<PlayerPuppet>) -> Bool {
    let bb = GameInstance.GetBlackboardSystem(game).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    if IsDefined(bb) && bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Zones) == EnumInt(gamePSMZones.Safe) {
      return true;
    }
    return RNSpawnSpot.SafePlace(RNSpawnSpot.Place(game)) || RNSpawnSpot.InSafeInterior(game, player) || RNSpawnSpot.InTower(game, player);
  }

  // V is inside a tower (a megablock reached by elevator, an office block): in the game's interior area AND far above
  // the last place V stood outdoors (James 13:27: Maelstrom spawned in the Megabuilding H10 gym). Covered walkways and
  // ground-floor shops are interiors too but not high, so they do not count (the dropped indoors check did). When no
  // outdoor spot is known yet (a load inside the tower) the nearest road's height stands in for it.
  public static func TowerHeight() -> Float { return 8.0; }
  // A vehicle the mod puts on a road appears at least this far from V, in view or not (James 13:59: a Maelstrom car
  // appeared close when V looked away).
  // Hunts on foot (the hunter, backup, squad mate, specialists, escort; boss hunts too) never appear closer to V than
  // this, out of sight, the same as a lead's camp (James' standing goal 2026-12-08: hidden and at a distance, not just
  // "out of sight because V's back was turned"). No spot that far: the hunt waits and tries again, never closer.
  public static func HuntMinDistance() -> Float { return MaxF(20.0, RNData.Float("Spawn.HuntMinDistance", 60.0)); }
  public static func HuntMaxDistance() -> Float { return MaxF(RNSpawnSpot.HuntMinDistance() + 15.0, RNData.Float("Spawn.HuntMaxDistance", 90.0)); }
  public static func CarSpawnDistance() -> Float { return Cast<Float>(Max(40, RNData.Int("Spawn.CarMinDistanceFromV", 80))); }
  public static func InTower(game: GameInstance, player: ref<PlayerPuppet>) -> Bool {
    if !IsEntityInInteriorArea(player) {
      return false;
    }
    let pos = player.GetWorldPosition();
    let z = pos.Z;
    let core = RealNRAGESystem.Get(game);
    if IsDefined(core) && core.HaveOutdoorZ() {
      return z - core.OutdoorZ() >= RNSpawnSpot.TowerHeight();
    }
    let sys = GameInstance.GetPreventionSpawnSystem(game);
    if IsDefined(sys) {
      let road: NearestRoadFromPlayerInfo;
      sys.GetNearestRoadFromPlayerInfo(road);
      if !Vector4.IsXYZZero(road.point) {
        return z - road.point.Z >= RNSpawnSpot.TowerHeight();
      }
    }
    return false;
  }

  // The game's own "safe interior area": the check its crowd AI uses to leave NPCs alone indoors (apartments, bars and
  // the like). Log 17:27 (James): V's default apartment in the Megabuilding H10 reported zone 1 and the plain area
  // "LittleChina", so a hunt spawned outside the door and walked in; this is the check that should catch it.
  public static func InSafeInterior(game: GameInstance, player: ref<PlayerPuppet>) -> Bool {
    return GameInstance.GetSafeAreaManager(game).IsPointInSafeArea(player.GetWorldPosition()) && IsEntityInInteriorArea(player);
  }

  // The smallest area the game puts V in, by its enum name (e.g. "LittleChina_VApartment"), or "" if unknown.
  public static func Place(game: GameInstance) -> String {
    let prevention = GameInstance.GetScriptableSystemsContainer(game).Get(n"PreventionSystem") as PreventionSystem;
    if !IsDefined(prevention) {
      return "";
    }
    let d = prevention.GetCurrentDistrict();
    if !IsDefined(d) || !IsDefined(d.GetDistrictRecord()) {
      return "";
    }
    return d.GetDistrictRecord().EnumName();
  }

  // Area names that are homes or refuges. Pure, so it can be self-tested.
  public static func SafePlace(name: String) -> Bool {
    return StrContains(name, "Apartment") || StrContains(name, "Afterlife") || StrContains(name, "Clinic")
      || StrContains(name, "Lizzie") || StrContains(name, "Hideout") || StrContains(name, "Motel");
  }

  // Shops and the like: a named area with a counter, where a hunt must not come (James 20:33: a hunter spawned in
  // Misty's shop during a tarot reading, and the crew who came to help got stuck inside). Pure, so it can be self-tested.
  public static func ShopPlace(name: String) -> Bool {
    return StrContains(name, "Shop") || StrContains(name, "Store") || StrContains(name, "Clinic") || StrContains(name, "Vendor");
  }

  // V is busy: in a dialogue or scene (the game raises the scene tier), a vendor screen, or inside a shop. Nothing
  // new is sent after V while this holds, and not for a short while after (Director.m_calmAt).
  public static func Busy(game: GameInstance, player: ref<PlayerPuppet>) -> Bool {
    return PlayerPuppet.GetSceneTier(player) >= 2 || RNSpawnSpot.ShopPlace(RNSpawnSpot.Place(game));
  }

  // The zone the game reports for V (PSM Zones): 0 default/not yet set (right after a load), 1 public, 2 safe, 3 restricted, 4 dangerous.
  public static func Zone(game: GameInstance, player: ref<PlayerPuppet>) -> Int32 {
    let bb = GameInstance.GetBlackboardSystem(game).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    return IsDefined(bb) ? bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Zones) : 0;
  }

  private static func Blocked(game: GameInstance, from: Vector4, to: Vector4) -> Bool {
    let hit: TraceResult;
    return GameInstance.GetSpatialQueriesSystem(game).SyncRaycastByCollisionGroup(from, to, n"Static", hit, true, false);
  }

  // On a road (James 23:58: people were spawning on roads and just standing there): a short path through the point
  // meets one of the game's traffic lanes, the same probe Director.RoadNear uses to find lanes. Unverified in game:
  // spawn and arrival logs say how many spots were turned down.
  public static func OnRoad(game: GameInstance, p: Vector4) -> Bool {
    let traffic = GameInstance.GetTrafficSystem(game);
    if !IsDefined(traffic) {
      return false;
    }
    let hit: Vector4;
    let a: array<Vector4>;
    ArrayPush(a, new Vector4(p.X - 2.0, p.Y, p.Z, 1.0));
    ArrayPush(a, new Vector4(p.X + 2.0, p.Y, p.Z, 1.0));
    if traffic.IsPathIntersectingWithTraffic(a, 3.0, hit) && !Vector4.IsXYZZero(hit) {
      return true;
    }
    let b: array<Vector4>;
    ArrayPush(b, new Vector4(p.X, p.Y - 2.0, p.Z, 1.0));
    ArrayPush(b, new Vector4(p.X, p.Y + 2.0, p.Z, 1.0));
    return traffic.IsPathIntersectingWithTraffic(b, 3.0, hit) && !Vector4.IsXYZZero(hit);
  }

  // The nearest walkable point that is not on a road, searched in rings round p (false if there is none within 14 m).
  public static func OffRoadPoint(game: GameInstance, p: Vector4, out pt: Vector4) -> Bool {
    let nav = GameInstance.GetNavigationSystem(game);
    let radii = [3.0, 5.0, 7.0, 10.0, 14.0];
    for r in radii {
      let start = RandRangeF(0.0, 6.2831);
      let k = 0;
      while k < 8 {
        let ang = start + 0.7854 * Cast<Float>(k);
        let c = new Vector4(p.X + CosF(ang) * r, p.Y + SinF(ang) * r, p.Z, 1.0);
        let s = nav.FindPointInSphereOnlyHumanNavmesh(c, 1.5, NavGenAgentSize.Human, false);
        if Equals(s.status, worldNavigationRequestStatus.OK) && AbsF(s.point.Z - p.Z) < 2.0 && !RNSpawnSpot.OnRoad(game, s.point) {
          pt = s.point;
          return true;
        }
        k += 1;
      }
    }
    return false;
  }

  // Something solid within 14 m straight above: indoors, under a bridge or a roof.
  public static func Covered(game: GameInstance, p: Vector4) -> Bool {
    return RNSpawnSpot.Blocked(game, p + new Vector4(0.0, 0.0, 1.0, 0.0), p + new Vector4(0.0, 0.0, RNSpawnSpot.RoofCheckHeight(), 0.0));
  }

  public static func Behind(player: ref<PlayerPuppet>, p: Vector4) -> Bool {
    let v = player.GetWorldPosition();
    let f = player.GetWorldForward();
    let dx = p.X - v.X;
    let dy = p.Y - v.Y;
    let len = SqrtF(dx * dx + dy * dy);
    if len < 0.01 {
      return false;
    }
    return (dx * f.X + dy * f.Y) / len < RNSpawnSpot.BehindCos();
  }

  // A place a camp can stand: open sky above (not inside a building or under a roof) and no more than maxDz above or
  // below V's feet (not a rooftop or an upper floor). Log 16:54 (a friend's test): a camp snapped to the nearest walkable
  // point of a made-up hideout stood inside or on top of a building and V found nobody there.
  public static func StreetLevel(game: GameInstance, player: ref<PlayerPuppet>, p: Vector4, maxDz: Float) -> Bool {
    let v = player.GetWorldPosition();
    return AbsF(p.Z - v.Z) <= maxDz && !RNSpawnSpot.Covered(game, p) && !RNSpawnSpot.OnRoad(game, p);
  }

  // On V's level, under the same cover as V.
  public static func Fits(game: GameInstance, player: ref<PlayerPuppet>, p: Vector4) -> Bool {
    let v = player.GetWorldPosition();
    if AbsF(p.Z - v.Z) > RNSpawnSpot.MaxHeightDifference() {
      return false;
    }
    return Equals(RNSpawnSpot.Covered(game, v), RNSpawnSpot.Covered(game, p));
  }

  // V's eyes cannot reach the spot: something solid is in between.
  public static func OutOfSight(game: GameInstance, player: ref<PlayerPuppet>, p: Vector4) -> Bool {
    let eye = player.GetWorldPosition() + new Vector4(0.0, 0.0, 1.7, 0.0);
    return RNSpawnSpot.Blocked(game, eye, p + new Vector4(0.0, 0.0, 1.5, 0.0));
  }

  // For the log: could V see the spot when it was used ("out of sight", "behind V", or "IN VIEW").
  public static func SightWord(game: GameInstance, player: ref<PlayerPuppet>, p: Vector4) -> String {
    if RNSpawnSpot.OutOfSight(game, player, p) {
      return "out of sight";
    }
    return RNSpawnSpot.Behind(player, p) ? "behind V" : "IN VIEW";
  }

  // A walkable way from the spot to V that is not much longer than the straight line (James 17:47: a hunter ended up
  // on a container in a yard of containers, facing a wall, with no way to V).
  public static func Reachable(game: GameInstance, player: ref<PlayerPuppet>, p: Vector4) -> Bool {
    let v = player.GetWorldPosition();
    let path = GameInstance.GetNavigationSystem(game).CalculatePathOnlyHumanNavmesh(p, v, NavGenAgentSize.Human, 2.0);
    if !IsDefined(path) || ArraySize(path.path) < 2 {
      return false;
    }
    let straight = Vector4.Distance(p, v);
    if Vector4.Distance(path.path[ArraySize(path.path) - 1], v) > 5.0 {
      return false;
    }
    return path.CalculateLength() <= straight * 2.0 + 15.0;
  }

  // strict: only hidden behind a wall. Otherwise out of the camera's view (behind V) is enough.
  public static func Ok(game: GameInstance, player: ref<PlayerPuppet>, p: Vector4, strict: Bool) -> Bool {
    if !RNSpawnSpot.Fits(game, player, p) {
      return false;
    }
    if RNSpawnSpot.OutOfSight(game, player, p) {
      return true;
    }
    return !strict && RNSpawnSpot.Behind(player, p);
  }

  // A navmesh point between minDist and maxDist from V that is Ok, hidden behind walls if there is such a place,
  // otherwise behind V. False if there is none: the caller tries again later.
  public static func Find(game: GameInstance, player: ref<PlayerPuppet>, minDist: Float, maxDist: Float, out spot: Vector4) -> Bool {
    if RNSpawnSpot.SafeHere(game, player) {
      return false;
    }
    let nav = GameInstance.GetNavigationSystem(game);
    let pos = player.GetWorldPosition();
    let pass = 0;
    while pass < 2 {
      let tries = 0;
      while tries < 14 {
        let angle = RandRangeF(0.0, 6.2831);
        let dist = RandRangeF(minDist, maxDist);
        let c = new Vector4(pos.X + CosF(angle) * dist, pos.Y + SinF(angle) * dist, pos.Z, 1.0);
        let r = nav.FindPointInSphereOnlyHumanNavmesh(c, 5.0, NavGenAgentSize.Human, false);
        // The snap can move the point up to 5 m: the distance is checked again on the snapped point.
        if Equals(r.status, worldNavigationRequestStatus.OK) && Vector4.Distance(r.point, pos) >= minDist
          && RNSpawnSpot.Ok(game, player, r.point, pass == 0) && RNSpawnSpot.Reachable(game, player, r.point)
          && !RNSpawnSpot.OnRoad(game, r.point) {
          spot = r.point;
          return true;
        }
        tries += 1;
      }
      pass += 1;
    }
    return false;
  }
}
