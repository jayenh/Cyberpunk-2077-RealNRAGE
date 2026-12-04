import RealNRAGE.Core.*

// A nemesis's nameplate (shown when V looks at him) carries his name and rank instead of the generic "Tyger Claw".
// One hook per file: if the signature breaks in a game update, delete this file alone.
//
// The nameplate is centred over the head and as wide as its widest line. Layout (logged 2026-12-04): a vertical
// panel name_health_horiz_panel holds the name (name_wrapper) and healthBar, a canvas that fills the panel's width.
// Inside healthBar the visible bar ("wrapper") is anchored bottom-left, so under a long nemesis name it sits at the
// left edge. For nemeses it is anchored bottom-centre instead; the controller is reused for other NPCs, so the
// original anchor, anchor point and margin are saved and put back for everyone else.
@addField(NameplateVisualsLogicController)
private let m_rnBarInner: wref<inkWidget>;

@addField(NameplateVisualsLogicController)
private let m_rnBarAnchor: inkEAnchor;

@addField(NameplateVisualsLogicController)
private let m_rnBarPivot: Vector2;

@addField(NameplateVisualsLogicController)
private let m_rnBarMargin: inkMargin;

@addField(NameplateVisualsLogicController)
private let m_rnBarSaved: Bool;

@addField(NameplateVisualsLogicController)
private let m_rnLayoutLogged: Bool;

// Rank colour (RNRules.RankColor): a thin frame we add inside the name's wrapper (name_wrapper, an inkFlex, so the
// frame fills the area around the name). Tinting the wrapper itself did nothing (play test 2026-12-04). The frame is
// hidden for everyone who isn't a nemesis.
@addField(NameplateVisualsLogicController)
private let m_rnFrame: wref<inkCanvas>;

@addField(NameplateVisualsLogicController)
private let m_rnFrameTried: Bool;

@wrapMethod(NameplateVisualsLogicController)
public final func SetVisualData(puppet: ref<GameObject>, const incomingData: script_ref<NPCNextToTheCrosshair>, opt isNewNpc: Bool) -> Void {
  wrappedMethod(puppet, incomingData, isNewNpc);
  if !this.m_rnBarSaved {
    this.m_rnBarSaved = true;
    let bar = inkWidgetRef.Get(this.m_healthbarWidget) as inkCompoundWidget;
    if IsDefined(bar) {
      let i = 0;
      while i < bar.GetNumChildren() {
        let c = bar.GetWidgetByIndex(i);
        if Equals(c.GetName(), n"wrapper") {
          this.m_rnBarInner = c;
          this.m_rnBarAnchor = c.GetAnchor();
          this.m_rnBarPivot = c.GetAnchorPoint();
          this.m_rnBarMargin = c.GetMargin();
        }
        i += 1;
      }
    }
  }
  if !this.m_rnFrameTried {
    this.m_rnFrameTried = true;
    this.m_rnFrame = RNNameplate.MakeFrame(inkWidgetRef.Get(this.m_nameFrame) as inkCompoundWidget);
  }
  let rec: ref<NemesisRecord>;
  if IsDefined(puppet) && !puppet.IsPlayer() {
    let core = RealNRAGESystem.Get(puppet.GetGame());
    if IsDefined(core) {
      rec = core.RecordForEntity(puppet.GetEntityID());
    }
  }
  if !IsDefined(rec) || rec.IsSpike() || !rec.alive {
    if IsDefined(this.m_rnFrame) {
      this.m_rnFrame.SetVisible(false);
    }
    if IsDefined(this.m_rnBarInner) {
      this.m_rnBarInner.SetAnchor(this.m_rnBarAnchor);
      this.m_rnBarInner.SetAnchorPoint(this.m_rnBarPivot);
      this.m_rnBarInner.SetMargin(this.m_rnBarMargin);
    }
    return;
  }
  inkTextRef.SetText(this.m_nameTextMain, RNNameplate.Text(rec));
  inkWidgetRef.SetVisible(this.m_nameTextMain, true);
  RNNameplate.ShowFrame(this.m_rnFrame, RNRules.RankColor(rec.rank));
  if IsDefined(this.m_rnBarInner) {
    this.m_rnBarInner.SetAnchor(inkEAnchor.BottomCenter);
    this.m_rnBarInner.SetAnchorPoint(new Vector2(0.5, this.m_rnBarPivot.Y));
    this.m_rnBarInner.SetMargin(new inkMargin(0.0, this.m_rnBarMargin.top, 0.0, this.m_rnBarMargin.bottom));
  }
  if !this.m_rnLayoutLogged {
    this.m_rnLayoutLogged = true;
    RNNameplate.LogLayout(inkWidgetRef.Get(this.m_healthbarWidget));
    RNNameplate.LogFrame(this.m_rnFrame);
    RNLog("nameplate bar: " + (IsDefined(this.m_rnBarInner) ? "centring wrapper, original pivot "
      + FloatToStringPrec(this.m_rnBarPivot.X, 2) + "," + FloatToStringPrec(this.m_rnBarPivot.Y, 2) : "wrapper not found"));
  }
}
