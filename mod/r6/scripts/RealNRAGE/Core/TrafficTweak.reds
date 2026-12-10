module RealNRAGE.Core

// Civilians never drive gang-liveried vehicles (owner 14:46, 2026-12-06). The game's civilian traffic mix lives in world
// data the mod cannot edit, and its vehicle records are shared with gang NPCs, so the livery itself is changed: at
// start-up (TweakXL runs this when it applies its tweaks) every vehicle record named like a gang livery of a plain one
// ("Vehicle.v_standard2_archer_quartz_tyger" next to "Vehicle.v_standard2_archer_quartz") takes the plain record's
// appearance, template, name, UI data, tags and affiliation. A friend's census listed Tyger Claws cars and bikes and a
// corpo car among civilian traffic. Switch it off with RealNRAGE.Traffic.CleanGangLivery: 0 in rules.yaml.
//
// Data layer (2026-12-07): before the liveries are made plain, each one is copied whole under our own name
// ("Vehicle.v_sportbike2_arch_tyger" -> "RealNRAGE.Livery.v_sportbike2_arch_tyger"). Civilian traffic keeps using the
// game's records (now plain); the mod's own gang cars and bikes spawn from the copies, so they keep the gang colours
// (RNData.Cars, RNData.Bike). Data route chosen over script: the engine draws the livery itself, nothing runs in play.

public abstract class RNTrafficRules {
  // Endings that mark a vehicle record as a gang's or corp's livery.
  public static func LiverySuffixes() -> array<String> {
    return [ "_tyger_claw", "_tyger", "_corpo", "_maelstrom", "_valentino", "_valentinos", "_6th_street", "_sixth_street", "_animals", "_voodoo", "_voodoo_boys", "_scavenger", "_scavengers", "_mox", "_wraith", "_wraiths", "_barghest", "_arasaka", "_militech" ];
  }

  // The earliest gang or corp word in a record name, standing alone between underscores (or at the end): the word
  // is returned ("_tyger_claw" over "_tyger" where both fit) and idx is where it starts; "" and -1 if none.
  public static func GangToken(name: String, out idx: Int32) -> String {
    let suffixes = RNTrafficRules.LiverySuffixes();
    let best = "";
    idx = -1;
    let i = 0;
    while i < ArraySize(suffixes) {
      let at = StrFindFirst(name, suffixes[i]);
      if at > 0 {
        let after = at + StrLen(suffixes[i]);
        if after == StrLen(name) || Equals(StrMid(name, after, 1), "_") {
          if idx < 0 || at < idx || (at == idx && StrLen(suffixes[i]) > StrLen(best)) {
            best = suffixes[i];
            idx = at;
          }
        }
      }
      i += 1;
    }
    return best;
  }

  // The plain record a liveried one is a copy of ("Vehicle.v_sportbike2_arch_tyger" -> "Vehicle.v_sportbike2_arch"), or ""
  // if the name is not a livery. The gang word may be followed by a variant tail, which goes too
  // ("..._shion_tyger_courier" -> "..._shion"); the standard "v_", the "hackable_" and the "cs_savable_" records
  // count (owner 13:17, 2026-12-08: courier cars and bikes slipped through). Quest ("q...") and named vans have no
  // plain twin and are left alone; the caller checks the plain record exists. Pure, so it can be self-tested.
  public static func PlainName(name: String) -> String {
    let prefixes = [ "Vehicle.v_", "Vehicle.hackable_", "Vehicle.cs_savable_" ];
    let ok = false;
    let pl = 0;
    for pre in prefixes {
      if StrBeginsWith(name, pre) {
        ok = true;
        pl = StrLen(pre);
      }
    }
    if !ok {
      return "";
    }
    let at: Int32;
    let word = RNTrafficRules.GangToken(name, at);
    if Equals(word, "") || at <= pl {
      return "";
    }
    // Only the known variant tails: "..._militech_behemoth" is a named vehicle, not a livery of "..._".
    let tail = StrMid(name, at + StrLen(word));
    if NotEquals(tail, "") && NotEquals(tail, "_courier") && NotEquals(tail, "_mws") && NotEquals(tail, "_expanded") && NotEquals(tail, "_courier_expanded") {
      return "";
    }
    return StrLeft(name, at);
  }

  // Our copy of a liveried record: "Vehicle.v_x_tyger" -> "RealNRAGE.Livery.v_x_tyger".
  public static func LiveryCopy(name: String) -> String {
    if !StrBeginsWith(name, "Vehicle.") {
      return "";
    }
    return "RealNRAGE.Livery." + StrAfterFirst(name, "Vehicle.");
  }

  // The faction whose colours a livery record carries, from its name (n"" for corpo or unknown ones).
  public static func LiveryGang(name: String) -> CName {
    if StrEndsWith(name, "_tyger") || StrEndsWith(name, "_tyger_claw") { return n"TygerClaws"; }
    if StrEndsWith(name, "_maelstrom") { return n"Maelstrom"; }
    if StrEndsWith(name, "_valentino") || StrEndsWith(name, "_valentinos") { return n"Valentinos"; }
    if StrEndsWith(name, "_6th_street") || StrEndsWith(name, "_sixth_street") { return n"SixthStreet"; }
    if StrEndsWith(name, "_animals") { return n"Animals"; }
    if StrEndsWith(name, "_voodoo") || StrEndsWith(name, "_voodoo_boys") { return n"VoodooBoys"; }
    if StrEndsWith(name, "_scavenger") || StrEndsWith(name, "_scavengers") { return n"Scavengers"; }
    if StrEndsWith(name, "_mox") { return n"TheMox"; }
    if StrEndsWith(name, "_wraith") || StrEndsWith(name, "_wraiths") { return n"Wraiths"; }
    if StrEndsWith(name, "_barghest") { return n"Barghest"; }
    if StrEndsWith(name, "_arasaka") { return n"Arasaka"; }
    if StrEndsWith(name, "_militech") { return n"Militech"; }
    return n"";
  }

  // A two-wheeler, by record name.
  public static func IsBike(name: String) -> Bool {
    return StrContains(name, "bike") || StrContains(name, "_moto");
  }

  public static func SelfTest() -> Bool {
    return Equals(RNTrafficRules.PlainName("Vehicle.v_standard2_archer_quartz_tyger"), "Vehicle.v_standard2_archer_quartz")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_sport1_quadra_turbo_tyger_claw"), "Vehicle.v_sport1_quadra_turbo")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_sportbike2_arch_tyger"), "Vehicle.v_sportbike2_arch")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard25_villefort_columbus_corpo"), "Vehicle.v_standard25_villefort_columbus")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard2_archer_quartz"), "")
      && Equals(RNTrafficRules.PlainName("Vehicle.cs_savable_quadra_turbo_tyger_claw"), "Vehicle.cs_savable_quadra_turbo")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_sport2_mizutani_shion_tyger_courier"), "Vehicle.v_sport2_mizutani_shion")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_sportbike2_arch_tyger_courier"), "Vehicle.v_sportbike2_arch")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard2_archer_hella_sixth_street_mws"), "Vehicle.v_standard2_archer_hella")
      && Equals(RNTrafficRules.PlainName("Vehicle.hackable_quadra_turbo_tyger_claw"), "Vehicle.hackable_quadra_turbo")
      && Equals(RNTrafficRules.PlainName("Vehicle.hackable_thorton_colby_valentinos"), "Vehicle.hackable_thorton_colby")
      && Equals(RNTrafficRules.PlainName("Vehicle.cs_savable_chevalier_thrax_maelstrom"), "Vehicle.cs_savable_chevalier_thrax")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard25_villefort_columbus_sixth_street_courier"), "Vehicle.v_standard25_villefort_columbus")
      && Equals(RNTrafficRules.PlainName("Vehicle.q108_arasaka_car"), "")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_utility4_militech_behemoth"), "")
      && Equals(RNTrafficRules.PlainName("Vehicle.v_standard2_archer_hella_police_prevention"), "")
      && Equals(RNTrafficRules.LiveryCopy("Vehicle.v_sportbike2_arch_tyger"), "RealNRAGE.Livery.v_sportbike2_arch_tyger")
      && Equals(RNTrafficRules.LiveryGang("RealNRAGE.Livery.v_sportbike2_arch_tyger"), n"TygerClaws")
      && Equals(RNTrafficRules.LiveryGang("Vehicle.v_standard25_villefort_columbus_arasaka"), n"Arasaka")
      && Equals(RNTrafficRules.LiveryGang("Vehicle.v_standard25_villefort_columbus_corpo"), n"")
      && RNTrafficRules.IsBike("Vehicle.v_sportbike2_arch_tyger") && !RNTrafficRules.IsBike("Vehicle.v_standard2_archer_quartz");
  }
}

// Only compiled where TweakXL is installed.
@if(ModuleExists("TweakXL"))
public class RNTrafficTweak extends ScriptableTweak {
  protected cb func OnApply() -> Void {
    this.CopyLiveries();
    if TweakDBInterface.GetInt(t"RealNRAGE.Traffic.CleanGangLivery", 1) == 0 {
      return;
    }
    let flats = [ "appearanceName", "entityTemplatePath", "affiliation", "displayName", "vehicleUIData", "tags" ];
    let changed = 0;
    let left = "";
    let nLeft = 0;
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
      } else if !StrBeginsWith(name, "RealNRAGE.") {
        // A gang word in the name but not made plain (no plain twin, quest or story vehicle): listed for the log.
        let at: Int32;
        if NotEquals(RNTrafficRules.GangToken(name, at), "") {
          nLeft += 1;
          if nLeft <= 40 {
            left += " " + StrAfterFirst(name, "Vehicle.");
          }
        }
      }
    }
    RNLog("traffic tweak: " + ToString(changed) + " gang-livery vehicle records now look like their plain versions");
    RNLog("traffic tweak: " + ToString(nLeft) + " gang-word vehicle records left as they are (no plain twin):" + left);
  }

  // Our own copies of every gang livery, made before the originals are made plain (see the note at the top).
  private func CopyLiveries() -> Void {
    let copied = 0;
    for record in TweakDBInterface.GetRecords(n"gamedataVehicle_Record") {
      let name = TDBID.ToStringDEBUG(record.GetID());
      if NotEquals(RNTrafficRules.PlainName(name), "") {
        let copy = RNTrafficRules.LiveryCopy(name);
        if !IsDefined(TweakDBInterface.GetVehicleRecord(TDBID.Create(copy))) && TweakDBManager.CloneRecord(StringToName(copy), record.GetID()) {
          copied += 1;
        }
      }
    }
    RNLog("traffic tweak: " + ToString(copied) + " gang liveries copied for the mod's own gang vehicles");
  }
}
