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

  // The cars a faction parks: its own list, else the default list, else the built-in few.
  public static func Cars(gang: CName) -> array<TweakDBID> {
    let list = TweakDBInterface.GetForeignKeyArray(TDBID.Create("RealNRAGE.Cars." + NameToString(gang)));
    if ArraySize(list) == 0 {
      list = TweakDBInterface.GetForeignKeyArray(t"RealNRAGE.Cars.Default");
    }
    if ArraySize(list) == 0 {
      list = [t"Vehicle.v_standard2_archer_quartz", t"Vehicle.v_standard2_thorton_colby", t"Vehicle.v_standard2_villefort_cortes"];
    }
    return list;
  }

  // The faction's war band: an attitude group made by relations.yaml (a child of the game's own gang group). The name is
  // empty if the group does not exist (no TweakXL, or a faction without a game group).
  public static func WarBand(gang: CName) -> CName {
    let rec = TweakDBInterface.GetAttitudeGroupRecord(TDBID.Create("Attitudes.RN_War_" + NameToString(gang)));
    if !IsDefined(rec) {
      return n"";
    }
    return rec.Name();
  }
}
