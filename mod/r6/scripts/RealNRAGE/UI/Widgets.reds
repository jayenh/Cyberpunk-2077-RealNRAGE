module RealNRAGE.UI
import RealNRAGE.Core.*

// Small builders for the GANGS and WORLD screens, styled after the game's own menus: the game's font, its colour
// styles (bound by name, with a close fallback tint first in case a style name is missing) and its framed shapes
// from atlas_shapes_sync (the same parts the hub buttons use).
public abstract class RNUi {
  public static func Font() -> String { return "base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily"; }
  public static func Colors() -> ResRef { return r"base\\gameplay\\gui\\fullscreen\\fullscreen_main_colors.inkstyle"; }
  public static func Shapes() -> ResRef { return r"base\\gameplay\\gui\\common\\shapes\\atlas_shapes_sync.inkatlas"; }

  public static func Rgb(r: Int32, g: Int32, b: Int32) -> Color {
    return new Color(Cast<Uint8>(r), Cast<Uint8>(g), Cast<Uint8>(b), Cast<Uint8>(255));
  }

  // The game's menu red (inactive tabs, labels), cyan (active, selected), and panel colours.
  public static func Red() -> Color { return RNUi.Rgb(255, 97, 89); }
  public static func DimRed() -> Color { return RNUi.Rgb(150, 50, 48); }
  public static func Cyan() -> Color { return RNUi.Rgb(94, 246, 255); }
  public static func White() -> Color { return RNUi.Rgb(225, 225, 225); }
  public static func Grey() -> Color { return RNUi.Rgb(140, 140, 140); }
  public static func PanelRed() -> Color { return RNUi.Rgb(60, 18, 20); }
  public static func Dark() -> Color { return RNUi.Rgb(10, 7, 9); }

  // Tint with a game style colour; the fallback stays if the style has no such entry.
  public static func Bind(w: ref<inkWidget>, fallback: Color, styleColor: CName) -> Void {
    w.SetTintColor(fallback);
    if NotEquals(styleColor, n"") {
      w.SetStyle(RNUi.Colors());
      w.BindProperty(n"tintColor", styleColor);
    }
  }

  public static func Text(s: String, size: Int32, style: CName, colour: Color) -> ref<inkText> {
    let t = new inkText();
    t.SetFontFamily(RNUi.Font());
    t.SetFontStyle(style);
    t.SetFontSize(size);
    t.SetTintColor(colour);
    t.SetText(s);
    return t;
  }

  public static func Rect(parent: ref<inkCompoundWidget>, colour: Color, opacity: Float) -> ref<inkRectangle> {
    let r = new inkRectangle();
    r.SetAnchor(inkEAnchor.Fill);
    r.SetTintColor(colour);
    r.SetOpacity(opacity);
    r.Reparent(parent);
    return r;
  }

  // One of the game's nine-slice shapes (e.g. button_big2_bg / button_big2_fg, the hub buttons' fill and frame),
  // stretched over its parent.
  public static func Shape(parent: ref<inkCompoundWidget>, part: CName, colour: Color, opacity: Float) -> ref<inkImage> {
    let img = new inkImage();
    img.SetAtlasResource(RNUi.Shapes());
    img.SetTexturePart(part);
    img.SetNineSliceScale(true);
    img.SetAnchor(inkEAnchor.Fill);
    img.SetTintColor(colour);
    img.SetOpacity(opacity);
    img.Reparent(parent);
    return img;
  }

  // A framed panel like the game's: dark fill, red nine-slice frame, small red caption on top.
  public static func Panel(parent: ref<inkCompoundWidget>, caption: String, x: Float, y: Float, w: Float, h: Float) -> ref<inkCanvas> {
    let p = new inkCanvas();
    p.SetAnchor(inkEAnchor.TopLeft);
    p.SetMargin(new inkMargin(x, y, 0.0, 0.0));
    p.SetSize(new Vector2(w, h));
    p.Reparent(parent);
    RNUi.Shape(p, n"button_big2_bg", RNUi.PanelRed(), 0.35);
    RNUi.Shape(p, n"button_big2_fg", RNUi.Red(), 0.35);
    if NotEquals(caption, "") {
      let c = RNUi.Text(caption, 32, n"Medium", RNUi.Red());
      c.SetMargin(new inkMargin(36.0, -46.0, 0.0, 0.0));
      c.Reparent(p);
    }
    return p;
  }

  // A thin horizontal line (header separators).
  public static func Line(parent: ref<inkCompoundWidget>, x: Float, y: Float, w: Float, colour: Color, opacity: Float) -> ref<inkRectangle> {
    let r = new inkRectangle();
    r.SetAnchor(inkEAnchor.TopLeft);
    r.SetMargin(new inkMargin(x, y, 0.0, 0.0));
    r.SetSize(new Vector2(w, 2.0));
    r.SetTintColor(colour);
    r.SetOpacity(opacity);
    r.Reparent(parent);
    return r;
  }
}

// The heat meter for one faction (RNStreetRules stages): one segment per stage, from its threshold to the next,
// each in the rank colour of the rank that stage lets out into the world (grey recruits, then green, blue, purple,
// gold for the head; the nameplate frame colours, James 23:47). Reached segments are filled bright, the rest dim.
public abstract class RNMeter {
  public static func StageColor(stage: Int32) -> Color {
    return RNRules.RankColor(stage);
  }

  public static func Create(parent: ref<inkCompoundWidget>, notoriety: Int32, width: Float, height: Float) -> ref<inkCanvas> {
    // The canvas is taller than the bar so the heat marker can stick out above and below it.
    let pad = MaxF(4.0, height * 0.4);
    let c = new inkCanvas();
    c.SetSize(new Vector2(width, height + 2.0 * pad));
    c.Reparent(parent);
    let bg = new inkRectangle();
    bg.SetAnchor(inkEAnchor.TopLeft);
    bg.SetMargin(new inkMargin(0.0, pad, 0.0, 0.0));
    bg.SetSize(new Vector2(width, height));
    bg.SetTintColor(RNUi.Dark());
    bg.SetOpacity(0.8);
    bg.Reparent(c);
    let v = Clamp(notoriety, 0, RNStreetRules.HeatMax());
    let s = 1;
    while s <= 5 {
      let from = RNStreetRules.StageThreshold(s);
      let to = s < 5 ? RNStreetRules.StageThreshold(s + 1) : RNStreetRules.HeatMax();
      let x = width * Cast<Float>(from) / Cast<Float>(RNStreetRules.HeatMax());
      let w = width * Cast<Float>(to - from) / Cast<Float>(RNStreetRules.HeatMax());
      // The whole segment, dim.
      let seg = new inkRectangle();
      seg.SetAnchor(inkEAnchor.TopLeft);
      seg.SetMargin(new inkMargin(x, pad, 0.0, 0.0));
      seg.SetSize(new Vector2(MaxF(0.0, w - 3.0), height));
      seg.SetTintColor(RNRules.RankColor(s));
      seg.SetOpacity(0.18);
      seg.Reparent(c);
      // The reached part, bright.
      if v > from {
        let fill = new inkRectangle();
        fill.SetAnchor(inkEAnchor.TopLeft);
        fill.SetMargin(new inkMargin(x, pad, 0.0, 0.0));
        fill.SetSize(new Vector2(MaxF(0.0, MinF(w - 3.0, width * Cast<Float>(Min(v, to) - from) / Cast<Float>(RNStreetRules.HeatMax()))), height));
        fill.SetTintColor(RNRules.RankColor(s));
        fill.Reparent(c);
      }
      s += 1;
    }
    // The marker: a thick yellow bar at the current heat, with a dark edge so it reads on any segment colour.
    let mw = MaxF(5.0, height * 0.36);
    let mx = MinF(width - mw, MaxF(0.0, width * Cast<Float>(v) / Cast<Float>(RNStreetRules.HeatMax()) - mw / 2.0));
    let edge = new inkRectangle();
    edge.SetAnchor(inkEAnchor.TopLeft);
    edge.SetMargin(new inkMargin(mx - 2.0, 0.0, 0.0, 0.0));
    edge.SetSize(new Vector2(mw + 4.0, height + 2.0 * pad));
    edge.SetTintColor(RNUi.Dark());
    edge.Reparent(c);
    let mark = new inkRectangle();
    mark.SetName(n"heat_marker");
    mark.SetAnchor(inkEAnchor.TopLeft);
    mark.SetMargin(new inkMargin(mx, 2.0, 0.0, 0.0));
    mark.SetSize(new Vector2(mw, height + 2.0 * pad - 4.0));
    mark.SetTintColor(RNMeter.MarkerColor());
    mark.Reparent(c);
    return c;
  }

  public static func MarkerColor() -> Color {
    return RNUi.Rgb(255, 225, 0);
  }
}

// A clickable text tab like the game's menu tabs: red when idle, brighter on hover, cyan with an underline when
// selected. The owner listens to the canvas (OnRelease / OnHoverOver / OnHoverOut) and finds the tab by name.
public class RNTab extends IScriptable {
  public let root: ref<inkCanvas>;
  public let label: ref<inkText>;
  public let underline: ref<inkRectangle>;
  public let selected: Bool;
  public let size: Int32;

  public static func Create(parent: ref<inkCompoundWidget>, name: CName, text: String, size: Int32, width: Float) -> ref<RNTab> {
    let t = new RNTab();
    t.size = size;
    let c = new inkCanvas();
    c.SetName(name);
    c.SetSize(new Vector2(width, Cast<Float>(size) + 34.0));
    c.SetInteractive(true);
    c.Reparent(parent);
    t.root = c;
    let hover = new inkRectangle();
    hover.SetName(n"hover");
    hover.SetAnchor(inkEAnchor.Fill);
    hover.SetTintColor(RNUi.PanelRed());
    hover.SetOpacity(0.0);
    hover.Reparent(c);
    let l = RNUi.Text(StrUpper(text), size, n"Semi-Bold", RNUi.Red());
    l.SetAnchor(inkEAnchor.Centered);
    l.SetAnchorPoint(new Vector2(0.5, 0.5));
    l.SetHorizontalAlignment(textHorizontalAlignment.Center);
    l.Reparent(c);
    t.label = l;
    let u = new inkRectangle();
    u.SetAnchor(inkEAnchor.BottomFillHorizontaly);
    u.SetSize(new Vector2(width, 4.0));
    u.SetTintColor(RNUi.Cyan());
    u.SetVisible(false);
    u.Reparent(c);
    t.underline = u;
    return t;
  }

  public func Select(on: Bool) -> Void {
    this.selected = on;
    this.label.SetTintColor(on ? RNUi.Cyan() : RNUi.Red());
    this.underline.SetVisible(on);
    this.Hover(false);
  }

  public func Hover(on: Bool) -> Void {
    let bg = this.root.GetWidgetByIndex(0);
    bg.SetOpacity(on ? 0.6 : 0.0);
    if !this.selected {
      this.label.SetTintColor(on ? RNUi.Rgb(255, 150, 140) : RNUi.Red());
    }
  }
}
