module RealNRAGE.Core

// Name tables for Tyger Claws nemeses. Written for this mod. Saves store indices into these arrays, so only ever
// append to them: reordering or removing an entry renames every nemesis already saved.
public abstract class RNNames {
  public static func Nicks() -> array<String> {
    return [
      "Razorwire", "Paper Tiger", "Katana Ken", "Neon Fang", "Static", "Glitch", "Overclock", "Lantern",
      "Two-Stroke", "Chopstick", "Ghost Ink", "Redline", "Koi", "Hollowpoint", "Sake Bomb", "Silk",
      "Monowire", "Pachinko", "Tin Can", "Hairline", "Firecracker", "Busted Halo", "Lucky Seven", "Smoke",
      "Throttle", "Ink Blot", "Whisper", "Chrome Lily", "Bonsai", "Kickstand", "Afterburn", "Copperhead"
    ];
  }

  public static func Families() -> array<String> {
    return [
      "Mori", "Tanaka", "Sato", "Kobayashi", "Watanabe", "Ito", "Yamada", "Nakamura", "Hayashi", "Shimizu",
      "Kato", "Ishikawa", "Ogawa", "Fujita", "Matsuda", "Endo", "Aoki", "Sakai", "Kondo", "Murata",
      "Kimura", "Inoue", "Hasegawa", "Okada"
    ];
  }

  public static func Nick(i: Int32) -> String {
    let all = RNNames.Nicks();
    if i < 0 || i >= ArraySize(all) {
      return "Nameless";
    }
    return all[i];
  }

  public static func Full(nick: Int32, family: Int32) -> String {
    let fams = RNNames.Families();
    let fam = family >= 0 && family < ArraySize(fams) ? fams[family] : "";
    return "\"" + RNNames.Nick(nick) + "\" " + fam;
  }
}
