module RealNRAGE.UI
import RealNRAGE.Core.*

// Story lines for the GANGS dossier (HISTORY) and the WORLD page's FALLEN list (owner, 05:01: the player can follow
// each character's history with V). Only revealed entries are shown: a survival stays hidden until he turns up.
public abstract class RNStoryText {
  public static func Where(s: ref<RNStory>) -> String {
    return TDBID.IsValid(s.district) ? RNStreetSystem.DistrictName(s.district) : "the city";
  }

  public static func Line(core: ref<RealNRAGESystem>, r: ref<NemesisRecord>, s: ref<RNStory>) -> String {
    let where = RNStoryText.Where(s);
    let verb = RNCause.Verb(s.cause);
    switch s.kind {
      case RNStoryKind.Beaten():
        return "Lost to V in " + where + " (" + verb + "), and lived to hate it.";
      case RNStoryKind.Survived():
        return "Survived being " + verb + " by V in " + where + "."
          + (s.cause > 0 && r.Adapted(s.cause) ? " Came back with " + RNCause.Adaptation(s.cause)
            + (s.cause == RNCause.Burnout() && s.other > 0 ? " and " + RNCause.Adaptation(s.other) : "") + "." : "");
      case RNStoryKind.Returned():
        return s.other == 1 ? "Turned up alive and took their seat back." : "Came back for V in " + where + ".";
      case RNStoryKind.Escaped():
        return "Ran from V in " + where + ", badly hurt, and got away.";
      case RNStoryKind.Promoted():
        return "Rose to " + RNRules.Title(r.gang, s.other) + ".";
      case RNStoryKind.Titled():
        return "Earned a name on the street: " + RNEpithets.Text(s.other) + ".";
      case RNStoryKind.Killed():
        return "Killed by V in " + where + " (" + verb + ")." + (s.other == 1 ? " V made sure." : "");
      case RNStoryKind.Unconfirmed():
        return "Left for dead by V in " + where + " (" + verb + ").";
      case RNStoryKind.Inherited():
        let dead = core.FindRecord(s.other);
        return "Joined to avenge " + (IsDefined(dead) ? dead.Name() : "their kin") + ", killed by V in " + where + "."
          + (s.cause > 0 ? " Came prepared: " + RNCause.Adaptation(s.cause) + "." : "");
      case RNStoryKind.HandedOver():
        return "Ran with V, until V handed them back to the " + RNRules.FactionName(r.gang) + ". They will never forgive it.";
      case RNStoryKind.Swore():
        return "Walked away from V in " + where + " (" + verb + "), swearing revenge.";
    }
    return "";
  }

  // Revealed lines, newest first, at most max.
  public static func Newest(core: ref<RealNRAGESystem>, r: ref<NemesisRecord>, max: Int32) -> array<String> {
    let out: array<String>;
    let i = ArraySize(r.story) - 1;
    while i >= 0 && ArraySize(out) < max {
      let s = r.story[i];
      if s.revealed {
        let t = RNStoryText.Line(core, r, s);
        if NotEquals(t, "") {
          ArrayPush(out, t);
        }
      }
      i -= 1;
    }
    return out;
  }

  // The last few revealed lines in order, as one paragraph.
  public static func Summary(core: ref<RealNRAGESystem>, r: ref<NemesisRecord>, max: Int32) -> String {
    let lines = RNStoryText.Newest(core, r, max);
    let text = "";
    let i = ArraySize(lines) - 1;
    while i >= 0 {
      text += (StrLen(text) > 0 ? " " : "") + lines[i];
      i -= 1;
    }
    return text;
  }

  // V's fallen enemies: gone (or presumed gone), with a story with V. Crew are not enemies.
  public static func IsFallenEnemy(r: ref<NemesisRecord>) -> Bool {
    return !r.Active() && !r.IsSpike() && !r.crew && ArraySize(r.story) > 0 && r.Visible();
  }
}
