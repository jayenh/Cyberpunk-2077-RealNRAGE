import os
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'names.py')).read().replace('print(','(lambda *a:0)('))
order=["TygerClaws","Maelstrom","Valentinos","SixthStreet","Animals","VoodooBoys","Scavengers","TheMox","Wraiths","Barghest","Arasaka","Militech","NCPD"]
def arr(lst, ind="      "):
    out=[]; line=ind
    for x in lst:
        tok='"'+x.replace('"','\\"')+'", '
        if len(line)+len(tok)>118: out.append(line.rstrip()); line=ind
        line+=tok
    out.append(line.rstrip().rstrip(','))
    return "\n".join(out)
o=[]
o.append('''module RealNRAGE.Core

// Names for nemeses, per faction. Written for this mod.
//
// A name is a combination: given name (by body type), nickname and family name, in one of a few styles, e.g.
//   Kenji "Razorwire" Mori  |  "Razorwire" Mori  |  Kenji "Razorwire"
// Each faction has 25 + 25 given names, about 25 family names and 50 or more nicknames: thousands of combinations.
//
// SAVES STORE INDICES INTO THESE LISTS. Only ever append to a list. Reordering, removing or editing an entry renames
// every nemesis already saved with it. The first 32 Tyger Claws nicknames and 24 family names are the original
// Phase 1 lists (legacy records, nameVersion 0, index straight into them).
public abstract class RNNames {
  public static func Factions() -> array<CName> {
    return [''' + ", ".join('n"%s"'%f for f in order) + '''];
  }

  // Factions without their own lists borrow the Tyger Claws'.
  public static func Key(gang: CName) -> CName {
    for f in RNNames.Factions() {
      if Equals(f, gang) {
        return gang;
      }
    }
    return n"TygerClaws";
  }
''')
for part,fn in [("male","Male"),("female","Female"),("family","Family"),("nick","Nicks")]:
    o.append("  public static func %s(gang: CName) -> array<String> {\n    let k = RNNames.Key(gang);" % fn)
    for f in order:
        o.append('    if Equals(k, n"%s") {\n      return [\n%s\n      ];\n    }' % (f, arr(F[f][part], "        ")))
    o.append("    return [];\n  }\n")
o.append('''  public static func Pick(list: array<String>, i: Int32) -> String {
    if i < 0 || i >= ArraySize(list) {
      return "";
    }
    return list[i];
  }

  public static func Given(gang: CName, female: Bool, i: Int32) -> String {
    return RNNames.Pick(female ? RNNames.Female(gang) : RNNames.Male(gang), i);
  }

  // Styles: 0 = Given "Nick" Family, 1 = "Nick" Family, 2 = Given "Nick".
  public static func Format(gang: CName, female: Bool, style: Int32, given: Int32, nick: Int32, family: Int32) -> String {
    let g = RNNames.Given(gang, female, given);
    let n = "\\"" + RNNames.Pick(RNNames.Nicks(gang), nick) + "\\"";
    let f = RNNames.Pick(RNNames.Family(gang), family);
    switch style {
      case 1: return n + " " + f;
      case 2: return g + " " + n;
    }
    return g + " " + n + " " + f;
  }

  // Phase 1 slice 1 records (nameVersion 0): Tyger Claws lists, "Nick" Family.
  public static func LegacyNick(i: Int32) -> String {
    let s = RNNames.Pick(RNNames.Nicks(n"TygerClaws"), i);
    return StrLen(s) > 0 ? s : "Nameless";
  }

  public static func LegacyFull(nick: Int32, family: Int32) -> String {
    return "\\"" + RNNames.LegacyNick(nick) + "\\" " + RNNames.Pick(RNNames.Family(n"TygerClaws"), family);
  }
}
''')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','mod')+'/r6/scripts/RealNRAGE/Core/Names.reds','w').write("\n".join(o))
