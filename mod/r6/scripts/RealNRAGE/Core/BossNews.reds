module RealNRAGE.Core

// Boss fight news (owner 2026-12-10). About 30 game minutes after a gang head's boss fight with V ends, an N54 NEWS
// headline tells the city what happened, where (sub-district and district), and whether the head lived or died.
// If the head died, a second headline comes when the heir takes the seat, naming the new leader: the one kind of
// step-up that is news (other step-ups stay in the WORLD feed only).
//
// Weighed: script only. The lines live with the other headlines (tools/gen/dialogue.py, pools BossSurvived<Gang>,
// BossKilled<Gang>, BossHeir<Gang>, 5 each), shown through the same pop-up and WORLD feed entry as every N54 headline
// (RNLivingCity.PublishBossNews), so they look like the rest of the news. The data layer (records, ArchiveXL
// localisation, the game's own TV news) would add nothing the player sees here, and the game's TV can't be fed
// new stories without scene work. What is waiting is saved (RNLivingCity), so a save and reload doesn't lose it.
public abstract class RNBossNews {
  public static func Survived() -> Int32 { return 1; }
  public static func Killed() -> Int32 { return 2; }
  public static func Heir() -> Int32 { return 3; }

  // The gang order of the pools in Core/Dialogue.reds (13 survived, then 13 killed, then 13 heir). Never reorder:
  // headline events save the pool number.
  public static func Order() -> array<CName> {
    return [n"TygerClaws", n"Maelstrom", n"Valentinos", n"SixthStreet", n"Animals", n"VoodooBoys", n"Scavengers",
      n"TheMox", n"Wraiths", n"Barghest", n"Arasaka", n"Militech", n"NCPD"];
  }

  // The line pool for this kind and gang, 0 for none.
  public static func Cat(kind: Int32, gang: CName) -> Int32 {
    let order = RNBossNews.Order();
    let slot = ArrayFindFirst(order, gang);
    if slot < 0 || kind < RNBossNews.Survived() || kind > RNBossNews.Heir() {
      return 0;
    }
    return RNLines.BossSurvivedTygerClaws() + (kind - 1) * 13 + slot;
  }

  public static func IsBossCat(cat: Int32) -> Bool {
    return cat >= RNLines.BossSurvivedTygerClaws() && cat <= RNLines.BossHeirNCPD();
  }

  // The boss title as the headlines use it: "Oyabun", "Prophet of Chrome", "Patrona".
  public static func ShortTitle(gang: CName, female: Bool) -> String {
    let t = RNBosses.Title(gang, female);
    if StrBeginsWith(t, "The ") || StrBeginsWith(t, "El ") || StrBeginsWith(t, "La ") {
      return StrAfterFirst(t, " ");
    }
    return t;
  }

  // Game hours from the end of the fight to the headline (rules.yaml Boss.NewsDelayGameHours, 0.5 = 30 minutes).
  public static func DelayHours() -> Float {
    return MaxF(0.0, RNData.Float("Boss.NewsDelayGameHours", 0.5));
  }

  // A kill V never confirmed is settled within minutes; past this many game hours the headline is dropped.
  public static func WaitHours() -> Float {
    return 12.0;
  }

  // "Kabuki, Watson" for a sub-district, "Watson" for a district, "Night City" for none.
  public static func PlaceName(id: TweakDBID) -> String {
    if !TDBID.IsValid(id) {
      return "Night City";
    }
    let r = TweakDBInterface.GetDistrictRecord(id);
    if !IsDefined(r) {
      return "Night City";
    }
    let n = GetLocalizedText(r.LocalizedName());
    // Below a district: name the district too (the top named area above it; the city itself doesn't count).
    let top = RNBossNews.TopDistrict(r);
    if IsDefined(top) && top != r {
      let tn = GetLocalizedText(top.LocalizedName());
      if NotEquals(n, "") && NotEquals(tn, "") && NotEquals(n, tn) {
        return n + ", " + tn;
      }
    }
    return NotEquals(n, "") ? n : "Night City";
  }

  // The district an area belongs to: its highest ancestor with a name of its own, not the city (the area itself
  // when it is a district).
  public static func TopDistrict(r: ref<District_Record>) -> ref<District_Record> {
    let top = r;
    let up = IsDefined(r) ? r.ParentDistrict() : null;
    let guard = 0;
    while IsDefined(up) && guard < 8 {
      let nm = GetLocalizedText(up.LocalizedName());
      if NotEquals(nm, "") && NotEquals(nm, "Night City") {
        top = up;
      }
      up = up.ParentDistrict();
      guard += 1;
    }
    return top;
  }

  public static func SelfTest() -> Int32 {
    let failed = 0;
    failed += RNRules.Expect("boss news: 39 pools", RNLines.BossHeirNCPD() - RNLines.BossSurvivedTygerClaws() + 1, 39);
    failed += RNRules.Expect("boss news: first pool", RNBossNews.Cat(RNBossNews.Survived(), n"TygerClaws"), RNLines.BossSurvivedTygerClaws());
    failed += RNRules.Expect("boss news: killed Militech", RNBossNews.Cat(RNBossNews.Killed(), n"Militech"), RNLines.BossKilledMilitech());
    failed += RNRules.Expect("boss news: heir NCPD", RNBossNews.Cat(RNBossNews.Heir(), n"NCPD"), RNLines.BossHeirNCPD());
    failed += RNRules.Expect("boss news: no pool for V's crew", RNBossNews.Cat(RNBossNews.Heir(), n"VCrew"), 0);
    let titles = Equals(RNBossNews.ShortTitle(n"Valentinos", true), "Patrona") && Equals(RNBossNews.ShortTitle(n"Maelstrom", false), "Prophet of Chrome");
    failed += RNRules.Expect("boss news: short titles", titles ? 1 : 0, 1);
    // Every pool has its 5 lines, and one of them names the gang.
    for g in RNBossNews.Order() {
      let k = RNBossNews.Survived();
      while k <= RNBossNews.Heir() {
        let lines = RNDialogue.Lines(RNBossNews.Cat(k, g));
        let named = false;
        for l in lines {
          if StrContains(l, RNRules.FactionName(g)) {
            named = true;
          }
        }
        if ArraySize(lines) != 5 || !named {
          RNLog("boss news self-test: pool " + ToString(k) + " of " + NameToString(g) + " is wrong");
          failed += 1;
        }
        k += 1;
      }
    }
    return failed;
  }
}
