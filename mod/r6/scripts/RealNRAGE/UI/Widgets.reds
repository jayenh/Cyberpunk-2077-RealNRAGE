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

// The heat meter for one faction (RNStreetRules stages): a bar filled to the faction's notoriety (0..100), a notch
// at each stage threshold, the reached part tinted from amber to red as the stages climb.
public abstract class RNMeter {
  public static func StageColor(stage: Int32) -> Color {
    switch stage {
      case 2: return RNUi.Rgb(255, 200, 80);
      case 3: return RNUi.Rgb(255, 150, 60);
      case 4: return RNUi.Rgb(255, 97, 89);
      case 5: return RNUi.Rgb(255, 40, 70);
    }
    return RNUi.Rgb(200, 200, 200);
  }

  public static func Create(parent: ref<inkCompoundWidget>, notoriety: Int32, width: Float, height: Float) -> ref<inkCanvas> {
    let c = new inkCanvas();
    c.SetSize(new Vector2(width, height));
    c.Reparent(parent);
    let bg = new inkRectangle();
    bg.SetAnchor(inkEAnchor.Fill);
    bg.SetTintColor(RNUi.PanelRed());
    bg.SetOpacity(0.8);
    bg.Reparent(c);
    let v = Clamp(notoriety, 0, 100);
    let stage = RNStreetRules.Stage(v);
    let fill = new inkRectangle();
    fill.SetAnchor(inkEAnchor.LeftFillVerticaly);
    fill.SetSize(new Vector2(width * Cast<Float>(v) / 100.0, height));
    fill.SetTintColor(RNMeter.StageColor(stage));
    fill.Reparent(c);
    let s = 2;
    while s <= 5 {
      let notch = new inkRectangle();
      notch.SetAnchor(inkEAnchor.TopLeft);
      notch.SetMargin(new inkMargin(width * Cast<Float>(RNStreetRules.StageThreshold(s)) / 100.0 - 1.0, 0.0, 0.0, 0.0));
      notch.SetSize(new Vector2(3.0, height));
      notch.SetTintColor(RNUi.White());
      notch.SetOpacity(0.7);
      notch.Reparent(c);
      s += 1;
    }
    return c;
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
