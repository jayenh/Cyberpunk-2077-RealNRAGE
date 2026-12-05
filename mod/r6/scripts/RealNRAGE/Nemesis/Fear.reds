module RealNRAGE.Nemesis
import RealNRAGE.Core.*

// The panel shown while V has a downed ganger in reach (James 14:01): name, a fear meter, one word for how likely
// they are to talk, and what V can do. Drawn on the HUD layer in the game's own colours, bottom left above V's
// quick-slot icons, found again by name like the vendor subtitle.
public class RNFearPanel extends inkLogicController {
  private let m_root: wref<inkCanvas>;
  private let m_name: wref<inkText>;
  private let m_fill: wref<inkRectangle>;
  private let m_word: wref<inkText>;
  private let m_hint: wref<inkText>;

  public static func BarWidth() -> Float { return 560.0; }

  private static func Label(size: Int32, colour: Color, x: Float, y: Float) -> ref<inkText> {
    let t = new inkText();
    t.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    t.SetFontStyle(n"Medium");
    t.SetFontSize(size);
    t.SetTintColor(colour);
    t.SetFitToContent(true);
    t.SetAnchor(inkEAnchor.TopLeft);
    t.SetMargin(new inkMargin(x, y, 0.0, 0.0));
    return t;
  }

  private static func Block(x: Float, y: Float, w: Float, h: Float, colour: Color, alpha: Float) -> ref<inkRectangle> {
    let r = new inkRectangle();
    r.SetAnchor(inkEAnchor.TopLeft);
    r.SetMargin(new inkMargin(x, y, 0.0, 0.0));
    r.SetSize(new Vector2(w, h));
    r.SetTintColor(colour);
    r.SetOpacity(alpha);
    return r;
  }

  public static func Create(parent: ref<inkCompoundWidget>) -> ref<RNFearPanel> {
    let root = new inkCanvas();
    root.SetName(n"rn_fear");
    root.SetAnchor(inkEAnchor.BottomLeft);
    root.SetAnchorPoint(new Vector2(0.0, 1.0));
    root.SetMargin(new inkMargin(120.0, 0.0, 0.0, 520.0));
    root.SetSize(new Vector2(620.0, 230.0));
    root.SetVisible(false);
    root.Reparent(parent);
    let back = RNFearPanel.Block(0.0, 0.0, 620.0, 230.0, new Color(Cast<Uint8>(10), Cast<Uint8>(8), Cast<Uint8>(10), Cast<Uint8>(255)), 0.62);
    back.Reparent(root);
    let edge = RNFearPanel.Block(0.0, 0.0, 4.0, 230.0, new Color(Cast<Uint8>(94), Cast<Uint8>(246), Cast<Uint8>(255), Cast<Uint8>(255)), 1.0);
    edge.Reparent(root);
    let name = RNFearPanel.Label(36, new Color(Cast<Uint8>(236), Cast<Uint8>(236), Cast<Uint8>(236), Cast<Uint8>(255)), 28.0, 16.0);
    name.Reparent(root);
    let fear = RNFearPanel.Label(26, new Color(Cast<Uint8>(150), Cast<Uint8>(150), Cast<Uint8>(150), Cast<Uint8>(255)), 28.0, 66.0);
    fear.SetText("FEAR");
    fear.Reparent(root);
    let track = RNFearPanel.Block(30.0, 100.0, RNFearPanel.BarWidth(), 14.0, new Color(Cast<Uint8>(60), Cast<Uint8>(60), Cast<Uint8>(66), Cast<Uint8>(255)), 1.0);
    track.Reparent(root);
    let fill = RNFearPanel.Block(30.0, 100.0, 1.0, 14.0, new Color(Cast<Uint8>(255), Cast<Uint8>(220), Cast<Uint8>(90), Cast<Uint8>(255)), 1.0);
    fill.Reparent(root);
    let word = RNFearPanel.Label(40, new Color(Cast<Uint8>(255), Cast<Uint8>(220), Cast<Uint8>(90), Cast<Uint8>(255)), 28.0, 126.0);
    word.Reparent(root);
    let hint = RNFearPanel.Label(26, new Color(Cast<Uint8>(190), Cast<Uint8>(190), Cast<Uint8>(190), Cast<Uint8>(255)), 28.0, 184.0);
    hint.Reparent(root);
    let c = new RNFearPanel();
    c.m_root = root;
    c.m_name = name;
    c.m_fill = fill;
    c.m_word = word;
    c.m_hint = hint;
    root.AttachController(c);
    return c;
  }

  // The panel on the HUD layer; make: build it if it isn't there yet.
  public static func Find(make: Bool) -> ref<RNFearPanel> {
    let layer = GameInstance.GetInkSystem().GetLayer(n"inkHUDLayer");
    if !IsDefined(layer) {
      return null;
    }
    let window = layer.GetVirtualWindow();
    if !IsDefined(window) {
      return null;
    }
    let found = window.GetWidget(n"rn_fear");
    if IsDefined(found) {
      return found.GetController() as RNFearPanel;
    }
    if !make {
      return null;
    }
    return RNFearPanel.Create(window);
  }

  // band: 0 holding out, 1 wavering, 2 breaking.
  public func Update(name: String, fear: Float, band: Int32, canAsk: Bool, askAgain: Bool) -> Void {
    this.m_name.SetText(StrUpper(name));
    let w = MaxF(1.0, RNFearPanel.BarWidth() * ClampF(fear, 0.0, 100.0) / 100.0);
    this.m_fill.SetSize(new Vector2(w, 14.0));
    let colour = new Color(Cast<Uint8>(230), Cast<Uint8>(90), Cast<Uint8>(90), Cast<Uint8>(255));
    if band == 1 {
      colour = new Color(Cast<Uint8>(255), Cast<Uint8>(220), Cast<Uint8>(90), Cast<Uint8>(255));
    } else if band >= 2 {
      colour = new Color(Cast<Uint8>(94), Cast<Uint8>(246), Cast<Uint8>(255), Cast<Uint8>(255));
    }
    this.m_fill.SetTintColor(colour);
    this.m_word.SetTintColor(colour);
    this.m_word.SetText(RNFearRules.BandWord(band));
    if canAsk {
      this.m_hint.SetText("[F] Ask     [Hold F] Jack in     Aim at them or hit them to scare them");
    } else if askAgain {
      this.m_hint.SetText("[Hold F] Jack in     They won't talk yet: scare them more to ask again");
    } else {
      this.m_hint.SetText("[Hold F] Jack in");
    }
    this.m_root.SetVisible(true);
  }

  public func Hide() -> Void {
    this.m_root.SetVisible(false);
  }
}

// Fear of the captive V is dealing with, kept for the ones V has just left (so stepping back and returning doesn't
// reset it); not saved.
public class RNFearBook {
  private let m_hashes: array<Uint32>;
  private let m_fear: array<Float>;
  private let m_at: array<Float>;

  public func Get(hash: Uint32, now: Float, start: Float) -> Float {
    let i = ArrayFindFirst(this.m_hashes, hash);
    if i < 0 {
      return start;
    }
    // It cooled while V was away.
    return MaxF(0.0, this.m_fear[i] - RNFearRules.DecayPerSecond() * (now - this.m_at[i]));
  }

  public func Put(hash: Uint32, now: Float, fear: Float) -> Void {
    let i = ArrayFindFirst(this.m_hashes, hash);
    if i < 0 {
      ArrayPush(this.m_hashes, hash);
      ArrayPush(this.m_fear, fear);
      ArrayPush(this.m_at, now);
      if ArraySize(this.m_hashes) > 24 {
        ArrayErase(this.m_hashes, 0);
        ArrayErase(this.m_fear, 0);
        ArrayErase(this.m_at, 0);
      }
      return;
    }
    this.m_fear[i] = fear;
    this.m_at[i] = now;
  }
}

// What the fear rules need to know about a captive.
public class RNFearInfo {
  public let name: String;
  public let rank: Int32;
  public let hate: Int32;
  public let spared: Int32;
  public let beaten: Bool;
  public let factionFear: Int32;
}
