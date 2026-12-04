import os
import json
d=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'chrome.json')))
d["TygerClaws"]={
 "1m":["lch_tyger_claws_biker1_melee1_baseball_ma","lch_tyger_claws_biker1_melee1_tireiron_ma","lch_tyger_claws_biker1_ranged1_nue_ma","lch_tyger_claws_biker1_ranged1_saratoga_ma"],
 "1f":["lch_tyger_claws_biker1_ranged1_saratoga_wa","lch_tyger_claws_gangster1_ranged1_nue_wa","lch_tyger_claws_gangster1_ranged1_copperhead_wa"],
 "2m":["jpn_tyger_claws_gangster2_ranged2_shingen_ma","jpn_tyger_claws_biker2_ranged2_copperhead_ma","jpn_tyger_claws_biker2_melee2_baseball_ma"],
 "2f":["jpn_tyger_claws_gangster2_ranged2_sidewinder_wa","jpn_tyger_claws_biker2_ranged2_copperhead_wa","jpn_tyger_claws_gangster2_ranged2_shingen_wa"],
 "3m":["jpn_tyger_claws_gangster3_ranged3_sidewinder_ma","jpn_tyger_claws_martial_fmelee2_katana_ma_rare"],
 "3f":["jpn_tyger_claws_biker3_shotgun2_tactician_wa"],
 "4m":["jpn_tyger_claws_kunoichi_fmelee3_fists_ma_elite","nid_tyger_claws_biker3_shotgun3_zhuo_ma_elite"],
 "4f":["jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"],
 "5m":["jpn_tyger_claws_ozeki_hmelee3_kanabo_mb","nid_tyger_claws_biker3_shotgun3_zhuo_ma_elite"],
 "5f":["jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"],
}
order=["TygerClaws","Maelstrom","Valentinos","SixthStreet","Animals","VoodooBoys","Scavengers","TheMox","Wraiths","Barghest"]
o=['''module RealNRAGE.Core

// "New chrome": the game's own character records per gang, by tier (1 plain ganger .. 4 elite; Tyger Claws also 5)
// and body (female records end in _wa/_wba). Picked from the game's record names by their tier markers
// (grunt1/grunt2, _rare, _elite). The director checks each record exists before using one.
public abstract class RNChrome {
  public static func Tier(gang: CName, tier: Int32, female: Bool) -> array<TweakDBID> {''']
for f in order:
    for t in range(1,6):
        for b in "mf":
            lst=d[f].get(f"{t}{b}",[])
            if not lst: continue
            ids=", ".join('t"Character.%s"'%x for x in lst)
            o.append('    if Equals(gang, n"%s") && tier == %d && %sfemale {\n      return [%s];\n    }'%(f,t,"" if b=="f" else "!",ids))
o.append('''    return [];
  }

  // Records for a rank: the tier for that rank, or the nearest lower tier above plain gangers that has one.
  // Rank 1 keeps the record he was met with (empty list).
  public static func ForRank(gang: CName, rank: Int32, female: Bool) -> array<TweakDBID> {
    if rank <= 1 {
      return [];
    }
    let t = rank;
    while t >= 2 {
      let list = RNChrome.Tier(gang, t, female);
      if ArraySize(list) > 0 {
        return list;
      }
      t -= 1;
    }
    return [];
  }

  // Plain gangers of his gang and body, for backup. Empty: backup uses the nemesis's own record.
  public static func Backup(gang: CName, female: Bool) -> array<TweakDBID> {
    let list = RNChrome.Tier(gang, 1, female);
    if ArraySize(list) == 0 {
      list = RNChrome.Tier(gang, 1, !female);
    }
    return list;
  }

  // One record that exists in this game version for a generated member of this rank and body
  // (rank 1: a plain ganger). False if the gang has none at all for that body.
  public static func PickRecord(gang: CName, rank: Int32, female: Bool, out id: TweakDBID) -> Bool {
    let list = rank <= 1 ? RNChrome.Tier(gang, 1, female) : RNChrome.ForRank(gang, rank, female);
    // Some gangs have no records for the low tiers (the Mox have none below tier 3): use the lowest tier they have.
    let t = 1;
    while ArraySize(list) == 0 && t <= 5 {
      list = RNChrome.Tier(gang, t, female);
      t += 1;
    }
    let valid: array<TweakDBID>;
    for r in list {
      if IsDefined(TweakDBInterface.GetCharacterRecord(r)) {
        ArrayPush(valid, r);
      }
    }
    if ArraySize(valid) == 0 {
      return false;
    }
    id = valid[RandRange(0, ArraySize(valid))];
    return true;
  }
}
''')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','mod')+'/r6/scripts/RealNRAGE/Core/Chrome.reds','w').write("\n".join(o))
