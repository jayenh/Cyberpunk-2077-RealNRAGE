// A different look for a spawned ganger (James 15:18: three identical gangers in one group). A character's entity
// template holds its set of appearances; we pick one from the same family as the record's own (same name up to its
// last "__", for example gang__animals_mb_grunt__lvl1_01 -> gang__animals_mb_grunt__), one not used yet if we can.
// Templates load in the background through Codeware's ResourceDepot: the first time a record is asked for, the
// default look is used and the template is loaded for next time.
public class RNLooks {
  private let m_tokens: array<ref<ResourceToken>>;
  private let m_records: array<TweakDBID>;

  // Most templates held loaded at once; the oldest is let go first (it loads again if it is needed). Without a cap every
  // gang's templates stayed in memory once V had crossed the city.
  public static func MaxLoaded() -> Int32 { return 96; }

  private func Remember(record: TweakDBID, token: ref<ResourceToken>) -> Void {
    ArrayPush(this.m_records, record);
    ArrayPush(this.m_tokens, token);
    while ArraySize(this.m_records) > RNLooks.MaxLoaded() {
      ArrayErase(this.m_records, 0);
      ArrayErase(this.m_tokens, 0);
    }
  }

  // Start loading a record's template so its looks are ready by the time a group is spawned.
  public func Preload(record: TweakDBID) -> Void {
    if ArrayContains(this.m_records, record) {
      return;
    }
    let rec = TweakDBInterface.GetCharacterRecord(record);
    if !IsDefined(rec) {
      return;
    }
    this.Remember(record, GameInstance.GetResourceDepot().LoadResource(rec.EntityTemplatePath()));
  }

  public func Pick(record: TweakDBID, used: array<CName>) -> CName {
    let rec = TweakDBInterface.GetCharacterRecord(record);
    if !IsDefined(rec) {
      return n"";
    }
    let i = ArrayFindFirst(this.m_records, record);
    if i < 0 {
      this.Remember(record, GameInstance.GetResourceDepot().LoadResource(rec.EntityTemplatePath()));
      i = ArraySize(this.m_records) - 1;
    }
    let token = this.m_tokens[i];
    if !IsDefined(token) || !token.IsLoaded() {
      return n"";
    }
    let template = token.GetResource() as entEntityTemplate;
    if !IsDefined(template) {
      return n"";
    }
    let own = NameToString(rec.AppearanceName());
    let family = RNLooks.Family(own);
    let fresh: array<CName>;
    let any: array<CName>;
    for a in template.appearances {
      let name = NameToString(a.name);
      if NotEquals(family, "") && StrBeginsWith(name, family) {
        ArrayPush(any, a.name);
        if !ArrayContains(used, a.name) {
          ArrayPush(fresh, a.name);
        }
      }
    }
    if ArraySize(fresh) > 0 {
      return fresh[RandRange(0, ArraySize(fresh))];
    }
    if ArraySize(any) > 0 {
      return any[RandRange(0, ArraySize(any))];
    }
    return n"";
  }

  // "gang__animals_mb_grunt__lvl1_01" -> "gang__animals_mb_grunt__"; "" when the name has no "__" in it.
  public static func Family(name: String) -> String {
    let at = StrFindLast(name, "__");
    if at <= 0 {
      return "";
    }
    return StrLeft(name, at + 2);
  }
}
