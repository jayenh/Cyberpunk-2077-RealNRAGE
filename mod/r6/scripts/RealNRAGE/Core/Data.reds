module RealNRAGE.Core

// Phase 5, the data layer's reader. The numbers, car lists and war bands live in TweakXL files (r6/tweaks/RealNRAGE/*.yaml);
// the script reads them here, with built-in defaults for when TweakXL is not installed. Nothing here is saved.
public abstract class RNData {
  public static func Int(name: String, fallback: Int32) -> Int32 {
    return TweakDBInterface.GetInt(TDBID.Create("RealNRAGE." + name), fallback);
  }

  public static func Float(name: String, fallback: Float) -> Float {
    return TweakDBInterface.GetFloat(TDBID.Create("RealNRAGE." + name), fallback);
  }

  // The cars a faction drives and parks. With Cars.UseLiveries (default on), the faction's own livery copies come first
  // (Core/TrafficTweak.reds copies every gang livery before civilian traffic is made plain); else its list in
  // rules.yaml, else the default list, else the built-in few. A listed livery record is swapped for our copy, so it
  // keeps its colours.
  public static func Cars(gang: CName) -> array<TweakDBID> {
    if RNData.Int("Cars.UseLiveries", 1) != 0 {
      let own = RNData.Liveries(gang, false);
      if ArraySize(own) > 0 {
        return own;
      }
    }
    let list = TweakDBInterface.GetForeignKeyArray(TDBID.Create("RealNRAGE.Cars." + NameToString(gang)));
    if ArraySize(list) == 0 {
      list = TweakDBInterface.GetForeignKeyArray(t"RealNRAGE.Cars.Default");
    }
    if ArraySize(list) == 0 {
      list = [t"Vehicle.v_standard2_archer_quartz", t"Vehicle.v_standard2_thorton_colby", t"Vehicle.v_standard2_villefort_cortes"];
    }
    let out: array<TweakDBID>;
    for id in list {
      ArrayPush(out, RNData.Coloured(id));
    }
    return out;
  }

  // A bike for one rider: the faction's own livery bike if it has one, else a plain one.
  public static func Bike(gang: CName) -> TweakDBID {
    if RNData.Int("Cars.UseLiveries", 1) != 0 {
      let own = RNData.Liveries(gang, true);
      if ArraySize(own) > 0 {
        return own[RandRange(0, ArraySize(own))];
      }
    }
    return Equals(gang, n"TygerClaws") ? RNData.Coloured(t"Vehicle.v_sportbike2_arch_tyger") : t"Vehicle.v_sportbike3_brennan_apollo";
  }

  // Our coloured copy of a livery record, if TweakXL made one; else the record itself.
  public static func Coloured(id: TweakDBID) -> TweakDBID {
    let copy = RNTrafficRules.LiveryCopy(TDBID.ToStringDEBUG(id));
    if NotEquals(copy, "") {
      let cid = TDBID.Create(copy);
      if IsDefined(TweakDBInterface.GetVehicleRecord(cid)) {
        return cid;
      }
    }
    return id;
  }

  // The faction's livery copies (bikes or cars), found by name. Empty without TweakXL or for a faction with no livery.
  public static func Liveries(gang: CName, bikes: Bool) -> array<TweakDBID> {
    let out: array<TweakDBID>;
    for record in TweakDBInterface.GetRecords(n"gamedataVehicle_Record") {
      let name = TDBID.ToStringDEBUG(record.GetID());
      if StrBeginsWith(name, "RealNRAGE.Livery.") && Equals(RNTrafficRules.LiveryGang(name), gang) && Equals(RNTrafficRules.IsBike(name), bikes) {
        ArrayPush(out, record.GetID());
      }
    }
    return out;
  }

  // The faction's war band: an attitude group made by relations.yaml (a child of the game's own gang group). The name is
  // empty if the group does not exist (no TweakXL, or a faction without a game group).
  public static func CopBand() -> CName {
    let rec = TweakDBInterface.GetAttitudeGroupRecord(t"Attitudes.RN_Cops");
    if !IsDefined(rec) {
      return n"";
    }
    return rec.Name();
  }

  public static func WarBand(gang: CName) -> CName {
    let rec = TweakDBInterface.GetAttitudeGroupRecord(TDBID.Create("Attitudes.RN_War_" + NameToString(gang)));
    if !IsDefined(rec) {
      return n"";
    }
    return rec.Name();
  }
}
