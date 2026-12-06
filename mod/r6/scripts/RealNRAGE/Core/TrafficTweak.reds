module RealNRAGE.Core

// Civilians never drive gang-liveried vehicles (James 14:46, 2026-12-06). The game's civilian traffic mix lives in world
// data the mod cannot edit, and its vehicle records are shared with gang NPCs, so the livery itself is changed: at
// start-up (TweakXL runs this when it applies its tweaks) every vehicle record named like a gang livery of a plain one
// ("Vehicle.v_standard2_archer_quartz_tyger" next to "Vehicle.v_standard2_archer_quartz") takes the plain record's
// appearance, template, name, UI data, tags and affiliation. A friend's census listed Tyger Claws cars and bikes and a
// corpo car among civilian traffic. Switch it off with RealNRAGE.Traffic.CleanGangLivery: 0 in rules.yaml.

public abstract class RNTrafficRules {
  // Endings that mark a vehicle record as a gang's or corp's livery.
  public static func LiverySuffixes() -> array<String> {
    return [ "_tyger_claw", "_tyger", "_corpo", "_maelstrom", "_valentino", "_valentinos", "_6th_street", "_sixth_street", "_animals", "_voodoo", "_voodoo_boys", "_scavenger", "_scavengers", "_mox", "_wraith", "_wraiths", "_barghest", "_arasaka", "_militech" ];
  }

  // The plain record a liveried one is a copy of ("Vehicle.v_sportbike2_arch_tyger" -> "Vehicle.v_sportbike2_arch"), or ""
  // if the name is not a livery. Only the standard "v_" records: quest, saved and hackable copies are left alone.
  // Pure, so it can be self-tested.
  public static func PlainName(name: String) -> String {
    if !StrBeginsWith(name, "Vehicle.v_") {
      return "";
    }
    let suffixes = RNTrafficRules.LiverySuffixes();
    let i = 0;
    while i < ArraySize(suffixes) {
      if StrEndsWith(name, suffixes[i]) {
        let plain = StrLeft(name, StrLen(name) - StrLen(suffixes[i]));
        if StrLen(plain) > StrLen("Vehicle.v_") {
          return plain;
        }
      }
      i += 1;
    }
    return "";
  }

  public static func SelfTest() -> Bool {
    return Equals(RNTrafficRules.PlainName("Vehicle.v_standard2_archer_quartz_tyger"), "Vehicle.v_standard2_archer_quartz")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_sport1_quadra_turbo_tyger_claw"), "Vehicle.v_sport1_quadra_turbo")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_sportbike2_arch_tyger"), "Vehicle.v_sportbike2_arch")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard25_villefort_columbus_corpo"), "Vehicle.v_standard25_villefort_columbus")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard2_archer_quartz"), "")
      && Equals(RNTrafficRules.PlainName("Vehicle.cs_savable_quadra_turbo_tyger_claw"), "")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard2_archer_hella_police_prevention"), "");
  }
}

// Only compiled where TweakXL is installed.
@if(ModuleExists("TweakXL"))
public class RNTrafficTweak extends ScriptableTweak {
  protected cb func OnApply() -> Void {
    if TweakDBInterface.GetInt(t"RealNRAGE.Traffic.CleanGangLivery", 1) == 0 {
      return;
    }
    let flats = [ "appearanceName", "entityTemplatePath", "affiliation", "displayName", "vehicleUIData", "tags" ];
    let changed = 0;
    let records = TweakDBInterface.GetRecords(n"gamedataVehicle_Record");
    for record in records {
      let id = record.GetID();
      let name = TDBID.ToStringDEBUG(id);
      let plain = RNTrafficRules.PlainName(name);
      if NotEquals(plain, "") && IsDefined(TweakDBInterface.GetVehicleRecord(TDBID.Create(plain))) {
        let k = 0;
        while k < ArraySize(flats) {
          TweakDBManager.SetFlat(TDBID.Create(name + "." + flats[k]), TweakDBInterface.GetFlat(TDBID.Create(plain + "." + flats[k])));
          k += 1;
        }
        TweakDBManager.UpdateRecord(id);
        changed += 1;
      }
    }
    RNLog("traffic tweak: " + ToString(changed) + " gang-livery vehicle records now look like their plain versions");
  }
}
