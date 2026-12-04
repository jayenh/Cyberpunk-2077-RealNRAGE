module RealNRAGE.Spikes
import RealNRAGE.Core.*

// Spike C (game events). See docs/spikes/PHASE0.md.
//
// Question: can we tell, reliably, that V downed or killed a gang member, which gang he was in, and whether he
// was one of our nemeses? The hooks that feed this are in HitHook.reds, DeathHook.reds and DefeatHook.reds,
// one hook per file: if a game method's name or signature is wrong, the redscript error names the file,
// and deleting that one file lets everything else compile.
public abstract class DownedSpike {
  public static func Report(npc: ref<ScriptedPuppet>, kind: String) -> Void {
    if !IsDefined(npc) || npc.IsPlayer() {
      return;
    }
    let core = RealNRAGESystem.Get(npc.GetGame());
    if !IsDefined(core) {
      return;
    }
    let byV = core.WasHitByV(npc.GetEntityID());
    let recordID = npc.GetRecordID();
    let gang = TweakDBInterface.GetCharacterRecord(recordID).Affiliation().EnumName();

    let line = kind + ": " + TDBID.ToStringDEBUG(recordID) + " gang=" + NameToString(gang) + " byV=" + ToString(byV);

    let rec = core.RecordForEntity(npc.GetEntityID());
    if IsDefined(rec) && rec.IsSpike() {
      if Equals(kind, "death") {
        rec.alive = false;
      } else if byV {
        rec.timesBeatenByV += 1;
        rec.hate += 10;
      }
      line += " NEMESIS " + rec.Describe();
    }
    RNLog(line);
  }
}
