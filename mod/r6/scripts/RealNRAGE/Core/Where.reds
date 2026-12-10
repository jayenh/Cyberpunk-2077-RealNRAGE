// Distance and compass direction from V, for lead texts (owner 14:38: "Night City" alone told him nothing).
// World X is east, Y is north.
public abstract class RNWhere {
  public static func FromV(v: Vector4, at: Vector4) -> String {
    let dx = at.X - v.X;
    let dy = at.Y - v.Y;
    let d = SqrtF(dx * dx + dy * dy);
    if d < 25.0 {
      return "right where V is";
    }
    return "about " + RNWhere.Distance(d) + " " + RNWhere.Compass(dx, dy) + " of V";
  }

  public static func Distance(d: Float) -> String {
    if d < 1000.0 {
      return ToString(Cast<Int32>(d / 50.0 + 0.5) * 50) + " m";
    }
    return FloatToStringPrec(d / 1000.0, 1) + " km";
  }

  // Eight points; dx east, dy north. Sectors split at tan(22.5 deg) without trig.
  public static func Compass(dx: Float, dy: Float) -> String {
    let ax = AbsF(dx);
    let ay = AbsF(dy);
    let ns = dy >= 0.0 ? "north" : "south";
    let ew = dx >= 0.0 ? "east" : "west";
    if ax <= ay * 0.4142 {
      return ns;
    }
    if ay <= ax * 0.4142 {
      return ew;
    }
    return ns + "-" + ew;
  }
}
