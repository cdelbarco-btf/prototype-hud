import 'dart:math' as math;

import 'package:aura_ds/aura_ds.dart';
import 'package:aura_ds/foundation/base/colors.dart' show AuraBaseColors;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'device_stage.dart';
import 'ds/hud_glass.dart';
import 'ds/hud_tokens.dart';
import 'hud_devices.dart';
import 'hud_code_view.dart';
import 'hud_content.dart';
import 'hud_controls.dart';
import 'hud_inspector.dart';
import 'hud_landing.dart';
import 'hud_motion.dart';
import 'hud_prototype.dart';
import 'hud_rail.dart' show HudRail;
import 'hud_sidebar.dart';
import 'hud_steps.dart';
import 'layout_spec.dart';

/// The prototype page's chrome: a header band across the top, the HUD rail
/// down one side, and the phone on the stage that is left.
///
/// A prototype gives it its name, what goes in the HUD ([content]) and how
/// to build the screen for each view and state ([screen]). Everything else,
/// the rail, the inspector, the code viewer and the phone swap, is the HUD's.
/// Every measure comes from a [LayoutSpec], which can be changed while the
/// app runs.
///
/// Deep links: `?view=<id>&state=<id>` opens the phone on that view and
/// state, and `?device=<id>` on that phone (see [HudDevice]).
class PrototypeShell extends StatefulWidget {
  /// Creates the shell.
  const PrototypeShell({
    required this.title,
    required this.author,
    required this.lastUpdated,
    required this.content,
    required this.screen,
    this.device = HudDevice.pro,
    this.sources = const [],
    this.spec = const LayoutSpec(),
    this.initialView,
    this.initialState,
    this.versions = const [],
    super.key,
  });

  /// The feature's name, beside the wordmark.
  final String title;

  /// Who designed the prototype, at the right of the header.
  final String author;

  /// When the prototype last changed, in the header: month and year.
  ///
  /// Stamped by `tool/stamp_last_update.py` from when the prototype's code
  /// last changed, never from today's date: a build nobody touched in three
  /// months must still look three months old.
  final String lastUpdated;

  /// What goes in the HUD.
  final HudContent content;

  /// The screen on the phone for what the prototype state says: its view,
  /// its state. Rebuilt from scratch on every pick, so animated screens
  /// replay.
  final Widget Function(BuildContext context, HudPrototype prototype) screen;

  /// The phone it opens on, unless the link names one. The header's picker
  /// changes it.
  final HudDevice device;

  /// Source files bundled as assets, for the code viewer.
  final List<String> sources;

  /// The page's starting layout.
  final LayoutSpec spec;

  /// Where the phone opens when the link names no view: for prototypes
  /// with links of their own from before the HUD. Defaults to the first.
  final String? initialView;

  /// The state it opens in when the link names none.
  final String? initialState;

  /// The prototype's versions, as its designer defines them, newest first.
  /// With two or more, a picker shows at the sidebar's foot and the screen
  /// reads the picked one in [HudPrototype.version]; `?version=<id>` opens
  /// on one. A version with its own content swaps [content] for it. See
  /// *Versions* in GUIDE.md.
  final List<HudVersion> versions;

  @override
  State<PrototypeShell> createState() => _PrototypeShellState();
}

class _PrototypeShellState extends State<PrototypeShell> {
  late LayoutSpec _spec = widget.spec;

  /// The version on the phone: the link's, else the first listed. Null
  /// when the prototype declares none.
  late String? _versionId = () {
    var ids = widget.versions.map((v) => v.id);
    var linked = Uri.base.queryParameters['version'];
    return ids.contains(linked) ? linked : ids.firstOrNull;
  }();

  /// What the HUD shows: the picked version's own content, else the
  /// shell's.
  HudContent get _content =>
      widget.versions.where((v) => v.id == _versionId).firstOrNull?.content ??
      widget.content;

  /// Puts another version on the phone.
  void _pickVersion(String id) {
    if (id == _versionId) return;
    setState(() => _versionId = id);
    _settleOnVersion();
  }

  /// Moves the phone into the version on [_versionId]: it stays on its
  /// view and state when the version's flow has them; otherwise it goes to
  /// that flow's first step. A flow the version lacks gives way to its
  /// first flow, as picking a flow in the rail does.
  void _settleOnVersion() {
    var content = _content;
    var view = _prototype.view;
    var state = _prototype.state;
    var flow = content.userFlow(_prototype.userFlow);
    var lost = _prototype.userFlow != null && flow == null;
    if (lost) {
      flow = content.userFlows.firstOrNull;
      _prototype.userFlow = flow?.id;
    }
    var inFlow = flow == null
        ? content.allViews.any((v) => v.id == view)
        : flow.views.contains(view);
    if (lost || !inFlow) {
      var first = content.journeyOf(flow).firstOrNull;
      view = first?.view ?? content.allViews.first.id;
      state = first?.state ?? '';
    }
    var states = content.statesOf(view);
    var keep = states.any((st) => st.id == state);
    // A piece picked in Inspect may not exist in this version.
    _inspector.focus = null;
    _prototype.show(
      view,
      content.flowOf(view),
      state: keep ? state : states.firstOrNull?.id,
    );
    _prototype.version = _versionId;
  }

  @override
  void didUpdateWidget(PrototypeShell old) {
    super.didUpdateWidget(old);
    // The designer changed the versions (a hot reload while building
    // them): keep the one on the phone if it is still there, else the
    // first, and move the phone into it.
    var ids = widget.versions.map((v) => v.id).toList();
    var next = ids.contains(_versionId) ? _versionId : ids.firstOrNull;
    if (next != _versionId ||
        !_content.allViews.any((v) => v.id == _prototype.view)) {
      _versionId = next;
      _settleOnVersion();
    }
  }

  /// The phone on the stage, picked at the sidebar's foot.
  late HudDevice _device = HudDevice.fromLink(widget.device);

  void _pickDevice(HudDevice next) => setState(() => _device = next);

  /// Whether Summary's landing page has the stage, in place of the phone.
  /// It opens first, unless the link names where the phone should be.
  late bool _landing = !const [
    'view',
    'state',
    'flow',
  ].any(Uri.base.queryParameters.containsKey);

  /// Whether the open category's panel shows beside the sidebar. Closed
  /// under the landing; open on Prototype when a link skips it.
  late bool _railOpen = !_landing;

  /// The landing's way in: the phone, at [step] of [userFlow], or at the
  /// first step of the flow under review.
  void _openPrototype({HudJourneyStep? step, String? userFlow}) {
    var content = _content;
    if (userFlow != null) _prototype.userFlow = userFlow;
    step ??= content
        .journeyOf(content.userFlow(_prototype.userFlow))
        .firstOrNull;
    if (step != null) {
      var states = content.statesOf(step.view);
      _prototype.show(
        step.view,
        content.flowOf(step.view),
        state: step.state ?? states.firstOrNull?.id,
      );
    }
    setState(() {
      _landing = false;
      _railOpen = true;
    });
  }

  /// How much of the sidebar shows, and the mode its floating button
  /// brings back once hidden.
  HudSidebarMode _mode = HudSidebarMode.full;
  HudSidebarMode _lastVisible = HudSidebarMode.full;

  void _setMode(HudSidebarMode next) => setState(() {
    if (next != HudSidebarMode.hidden) _lastVisible = next;
    _mode = next;
  });

  /// How much of the steps sidebar shows, kept across views like the
  /// rail's mode, and the mode its button brings back once hidden.
  HudStepsMode _steps = HudStepsMode.expanded;
  HudStepsMode _stepsLast = HudStepsMode.expanded;

  void _setSteps(HudStepsMode next) => setState(() {
    if (next != HudStepsMode.hidden) _stepsLast = next;
    _steps = next;
  });

  /// Whether the view on the phone has the steps sidebar (opt-in, see
  /// [HudContent.hasSteps]).
  bool get _hasSteps =>
      !_landing &&
      _spec.showRail &&
      _content.hasSteps(_prototype.view, flow: _prototype.userFlow);

  /// Whether the view on the phone has no steps but has events: the same
  /// sidebar lists them instead.
  bool get _hasEvents =>
      !_landing &&
      _spec.showRail &&
      !_content.hasSteps(_prototype.view, flow: _prototype.userFlow) &&
      _content.actionsOn(_prototype.view).isNotEmpty;

  /// Whether the sidebar on the edge opposite the rail shows.
  bool get _hasSide => _hasSteps || _hasEvents;

  /// How the stage is shared on a window [width] wide, with [covered] taken
  /// by the rail on its edge: the steps sidebar's mode as drawn, its room,
  /// and the room the stage gives the rail. The stage keeps at least
  /// [HudSize.stageMin] for the phone: first the steps fold to their
  /// handle (the mode picked is kept for when there is room again), then
  /// the rail's panel overlaps the stage rather than push the phone off.
  ({HudStepsMode steps, double stepsRoom, double railRoom}) _share(
    double width,
    double covered,
  ) {
    double room(HudStepsMode m) =>
        _spec.headerPadH +
        (m == HudStepsMode.hidden ? HudSize.stepsHandle : HudSize.panel) +
        HudSpace.s12;
    var steps = _steps;
    if (!_hasSide) {
      return (steps: steps, stepsRoom: 0, railRoom: _fit(width, covered, 0));
    }
    if (steps != HudStepsMode.hidden &&
        width - covered - room(steps) < HudSize.stageMin) {
      steps = HudStepsMode.hidden;
    }
    var stepsRoom = room(steps);
    return (
      steps: steps,
      stepsRoom: stepsRoom,
      railRoom: _fit(width, covered, stepsRoom),
    );
  }

  /// How much of the stage the rail covers in [mode], with its panel open
  /// or not.
  double _covered(HudSidebarMode mode, {required bool panelOpen}) =>
      !_spec.showRail
      ? 0.0
      : _spec.headerPadH +
            switch (mode) {
              HudSidebarMode.full => HudSize.sidebarFull,
              HudSidebarMode.short => HudSize.sidebarShort,
              HudSidebarMode.hidden => HudSize.control,
            } +
            (panelOpen ? HudSpace.s12 + HudSize.panel : 0) +
            (panelOpen && _inspector.on && _inspector.focus != null
                ? HudSpace.s12 + HudCodeView.width
                : 0);

  /// The steps sidebar asked to [next]. Unfolding it on a window too
  /// narrow for it and the rail's panel makes room on the rail's side:
  /// first the panel closes, then the rail goes to icons. The phone keeps
  /// its [HudSize.stageMin] either way.
  void _showSteps(HudStepsMode next, double width) {
    if (next == HudStepsMode.hidden) return _setSteps(next);
    var room =
        _spec.headerPadH + HudSize.panel + HudSpace.s12 + HudSize.stageMin;
    var hidden = _mode == HudSidebarMode.hidden;
    setState(() {
      if (_railOpen &&
          !hidden &&
          width - _covered(_mode, panelOpen: true) < room) {
        _railOpen = false;
      }
      if (_mode == HudSidebarMode.full &&
          width - _covered(_mode, panelOpen: _railOpen) < room) {
        _mode = HudSidebarMode.short;
      }
      _stepsLast = next;
      _steps = next;
    });
  }

  static double _fit(double width, double covered, double other) =>
      math.max(0, math.min(covered, width - other - HudSize.stageMin));

  /// Shared by the rail and the phone: the rail turns it on and picks a
  /// piece, the phone draws the outlines.
  final HudInspector _inspector = HudInspector();

  /// What the phone shows, shared by the rail (which changes it) and the
  /// stage (which swaps the phone when the flow changes). Opens on the view
  /// and state the link names, or on the first of each.
  late final HudPrototype _prototype = _opening();

  HudPrototype _opening() {
    var content = _content;
    var q = Uri.base.queryParameters;
    var ids = content.allViews.map((v) => v.id);
    // The user flow in the link (`all` for every view), or the first one.
    // A link to a version that lacks the flow it names opens on that
    // version's first flow. It opens on the flow's first step, unless the
    // link also names a view.
    var named = q['flow'];
    var userFlow = q.containsKey('flow')
        ? content.userFlow(named) ??
              (q.containsKey('version') && named != 'all'
                  ? content.userFlows.firstOrNull
                  : null)
        : content.userFlows.firstOrNull;
    var first = userFlow?.journey.firstOrNull;
    var view = ids.contains(q['view'])
        ? q['view']!
        : first != null && ids.contains(first.view)
        ? first.view
        : ids.contains(widget.initialView)
        ? widget.initialView!
        : ids.first;
    var states = content.statesOf(view).map((st) => st.id);
    var state = states.contains(q['state'])
        ? q['state']!
        : first?.view == view && states.contains(first?.state)
        ? first!.state!
        : states.contains(widget.initialState)
        ? widget.initialState!
        : (states.isEmpty ? '' : states.first);
    return HudPrototype(
      view: view,
      flow: content.flowOf(view),
      state: state,
      userFlow: userFlow?.id,
      version: _versionId,
    );
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _inspector.dispose();
    _prototype.dispose();
    super.dispose();
  }

  void _update(LayoutSpec next) => setState(() => _spec = next);

  /// `[`: full and short in turn; from hidden, back to the last of them.
  void _cycleSidebar() => _setMode(switch (_mode) {
    HudSidebarMode.full => HudSidebarMode.short,
    HudSidebarMode.short => HudSidebarMode.full,
    HudSidebarMode.hidden => _lastVisible,
  });

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  /// `[` switches the sidebar between full and short, unless someone is
  /// typing on the phone.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || event.character != '[') return false;
    var focus = FocusManager.instance.primaryFocus?.context;
    if (focus?.findAncestorWidgetOfExactType<EditableText>() != null ||
        focus?.widget is EditableText) {
      return false;
    }
    _cycleSidebar();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    var stageBody = ListenableBuilder(
      listenable: _prototype,
      builder: (context, _) => HudPhoneSwap(
        flow: _prototype.flow,
        direction: _prototype.direction,
        // Another phone picked in the header: the old one fades and
        // shrinks a touch as the new one settles in, on the HUD's flow.
        child: AnimatedSwitcher(
          duration: HudDuration.settle,
          switchInCurve: HudMotion.flow,
          switchOutCurve: HudMotion.flow,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: _content.view(_prototype.view).page
              // A page view: no phone, the screen fills the stage.
              ? KeyedSubtree(
                  key: ValueKey('page-${_prototype.view}-${_prototype.run}'),
                  child: ClipRect(child: widget.screen(context, _prototype)),
                )
              : DeviceStage(
                  key: ValueKey(_device),
                  device: _device.info,
                  spec: _spec,
                  child: HudDeviceScope(
                    device: _device,
                    child: KeyedSubtree(
                      key: ValueKey(_prototype.run),
                      child: widget.screen(context, _prototype),
                    ),
                  ),
                ),
        ),
      ),
    );

    var mirrored = _spec.railSide == RailSide.right;
    var hidden = _mode == HudSidebarMode.hidden;
    var width = MediaQuery.sizeOf(context).width;
    var panelOpen = _railOpen && !hidden;

    // The code viewer floats beside the panel when a piece is picked in
    // the Inspect tree, and folds the way the panel does.
    var code = ListenableBuilder(
      listenable: _inspector,
      builder: (context, _) {
        var open = panelOpen && _inspector.on && _inspector.focus != null;
        return AnimatedContainer(
          duration: HudDuration.morph,
          curve: HudMotion.flow,
          width: open ? HudSpace.s12 + HudCodeView.width : 0,
          child: OverflowBox(
            alignment: mirrored ? Alignment.centerRight : Alignment.centerLeft,
            minWidth: HudSpace.s12 + HudCodeView.width,
            maxWidth: HudSpace.s12 + HudCodeView.width,
            child: AnimatedOpacity(
              opacity: open ? 1 : 0,
              duration: open ? HudDuration.morph : HudDuration.normal,
              curve: open
                  ? const Interval(0.3, 1, curve: HudMotion.flow)
                  : HudMotion.flow,
              child: IgnorePointer(
                ignoring: !open,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: mirrored ? 0 : HudSpace.s12,
                    right: mirrored ? HudSpace.s12 : 0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(HudRadius.panel),
                    child: ColoredBox(
                      color: AuraBaseColors.neutral950,
                      child: HudCodeView(sources: widget.sources),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    // How much of the stage the floating pieces cover, so the phone
    // centers in what is left. It travels with them, on the same curve.
    // On a narrow window the sidebar shows as icons while the phone needs
    // the room (the mode picked comes back when there is room).
    var mode = _mode;
    var stepsLeast = _hasSide
        ? _spec.headerPadH + HudSize.stepsHandle + HudSpace.s12
        : 0.0;
    if (mode == HudSidebarMode.full &&
        !_landing &&
        width - _covered(mode, panelOpen: panelOpen) - stepsLeast <
            HudSize.stageMin) {
      mode = HudSidebarMode.short;
    }
    var covered = _covered(mode, panelOpen: panelOpen);

    // Where the landing starts: beside the sidebar, in whatever mode.
    var beside =
        _spec.headerPadH +
        (_spec.showRail
            ? switch (mode) {
                    HudSidebarMode.full => HudSize.sidebarFull,
                    HudSidebarMode.short => HudSize.sidebarShort,
                    HudSidebarMode.hidden => HudSize.control,
                  } +
                  HudSpace.s12
            : 0);

    // Where the floating pieces under the header start.
    var top = _spec.showHeader
        ? HudSpace.s12 + HudSize.header + HudSpace.s12
        : HudSpace.s12;

    return HudPrototypeScope(
      prototype: _prototype,
      child: HudInspectorScope(
        inspector: _inspector,
        child: ColoredBox(
          color: _spec.background.color,
          child: SafeArea(
            child: Stack(
              children: [
                // The stage fills the page; the phone moves aside for what
                // floats over it.
                Positioned.fill(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([_inspector, _prototype]),
                    builder: (context, _) {
                      var share = _share(width, hidden ? 0 : covered);
                      return AnimatedPadding(
                        duration: HudDuration.morph,
                        curve: HudMotion.flow,
                        // The steps sidebar takes the other edge.
                        padding: EdgeInsets.only(
                          top: top,
                          left: mirrored ? share.stepsRoom : share.railRoom,
                          right: mirrored ? share.railRoom : share.stepsRoom,
                        ),
                        // Under the landing the phone steps back and away.
                        child: IgnorePointer(
                          ignoring: _landing,
                          child: AnimatedOpacity(
                            opacity: _landing ? 0 : 1,
                            duration: HudDuration.morph,
                            curve: HudMotion.flow,
                            child: AnimatedScale(
                              scale: _landing ? 0.96 : 1,
                              duration: HudDuration.morph,
                              curve: HudMotion.flow,
                              child: stageBody,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Summary's landing takes the stage beside the sidebar, and
                // rises into place on the HUD's liquid curve.
                AnimatedPositioned(
                  duration: HudDuration.morph,
                  curve: HudMotion.flow,
                  top: top,
                  bottom: HudSpace.s12,
                  left: mirrored ? _spec.headerPadH : beside,
                  right: mirrored ? beside : _spec.headerPadH,
                  child: IgnorePointer(
                    ignoring: !_landing,
                    child: AnimatedOpacity(
                      opacity: _landing ? 1 : 0,
                      duration: _landing
                          ? HudDuration.morph
                          : HudDuration.normal,
                      curve: HudMotion.flow,
                      child: AnimatedSlide(
                        offset: _landing ? Offset.zero : const Offset(0, 0.02),
                        duration: HudDuration.morph,
                        curve: HudMotion.flow,
                        child: HudLanding(
                          content: _content,
                          title: widget.title,
                          author: widget.author,
                          lastUpdated: widget.lastUpdated,
                          onOpen: _openPrototype,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_spec.showHeader)
                  Positioned(
                    top: HudSpace.s12,
                    left: _spec.headerPadH,
                    right: _spec.headerPadH,
                    child: _ShellHeader(
                      title: widget.title,
                      author: widget.author,
                      lastUpdated: widget.lastUpdated,
                    ),
                  ),
                // The steps of the view on the phone, on the other edge.
                if (_spec.showRail)
                  ListenableBuilder(
                    listenable: _prototype,
                    builder: (context, _) {
                      var on = _hasSide;
                      var share = _share(width, hidden ? 0 : covered);
                      return Positioned(
                        top: top,
                        bottom: HudSpace.s12,
                        left: mirrored ? _spec.headerPadH : null,
                        right: mirrored ? null : _spec.headerPadH,
                        width: HudSize.panel,
                        child: IgnorePointer(
                          ignoring: !on,
                          child: AnimatedOpacity(
                            opacity: on ? 1 : 0,
                            duration: HudDuration.normal,
                            curve: HudMotion.flow,
                            child: on && _hasEvents
                                ? HudEventsPanel(
                                    content: _content,
                                    mode: share.steps,
                                    restoreMode: _stepsLast,
                                    onModeChanged: (next) =>
                                        _showSteps(next, width),
                                    mirrored: mirrored,
                                  )
                                : on
                                ? HudStepsPanel(
                                    content: _content,
                                    mode: share.steps,
                                    restoreMode: _stepsLast,
                                    onModeChanged: (next) =>
                                        _showSteps(next, width),
                                    mirrored: mirrored,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      );
                    },
                  ),
                // The sidebar floats over the stage, its edge on the
                // same axis as the header's wordmark.
                if (_spec.showRail)
                  Positioned(
                    top: top,
                    bottom: HudSpace.s12,
                    left: mirrored ? null : _spec.headerPadH,
                    right: mirrored ? _spec.headerPadH : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (mirrored) code,
                        _LayoutRail(
                          spec: _spec,
                          content: _content,
                          open: _railOpen,
                          onOpenChanged: (open) =>
                              setState(() => _railOpen = open),
                          landing: _landing,
                          onLandingChanged: (on) =>
                              setState(() => _landing = on),
                          mode: mode,
                          restoreMode: _lastVisible,
                          onModeChanged: _setMode,
                          device: _device,
                          onDevice: _pickDevice,
                          onChanged: _update,
                          versions: widget.versions,
                          version: _versionId,
                          onVersion: _pickVersion,
                        ),
                        if (!mirrored) code,
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The HUD's header (see *HUD design system · Header* in GUIDE.md): one
/// row about the prototype and nothing else. Left: the wordmark, a
/// separator and the prototype's name. Right: who made it and when it last
/// changed, as text. The brand gradient runs along the bottom edge.
///
/// No controls: the rail folds from its own icon bar, and how the phone is
/// seen is picked outside the header.
class _ShellHeader extends StatelessWidget {
  const _ShellHeader({
    required this.title,
    required this.author,
    required this.lastUpdated,
  });

  final String title;
  final String author;
  final String lastUpdated;

  /// Window widths from which each piece fits. On a narrow window the
  /// header gives up the least needed first: the date, then the wordmark.
  /// The prototype's name and its author stay.
  static const double _dateFrom = 900;
  static const double _logoFrom = 600;

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.sizeOf(context).width;
    // Glass, like the sidebar: it floats over the stage and lets it show
    // through. The accent line runs along its bottom edge, inside the shape.
    return SizedBox(
      height: HudSize.header,
      // Darker than the rails (Chris, 4 Dec): the chrome tint, solid.
      child: HudGlass(
        tint: HudColors.chrome,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: HudSpace.s20),
              child: Row(
                children: [
                  if (width >= _logoFrom) ...[
                    // The wordmark is one flat color, so it is tinted to
                    // the inverse token rather than shipping a second asset.
                    Image.asset(
                      'assets/bf-logo-main.png',
                      package: 'prototype_hud',
                      height: HudSize.wordmark,
                      color: HudColors.text,
                      colorBlendMode: BlendMode.srcIn,
                      semanticLabel: 'Betterfly',
                    ),
                    const SizedBox(width: HudSpace.s16),
                    Container(
                      width: 1,
                      height: HudSize.separator,
                      color: HudColors.divider,
                    ),
                    const SizedBox(width: HudSpace.s16),
                  ],
                  // The only flexible slot: the first to give way.
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HudType.title.copyWith(color: HudColors.text),
                    ),
                  ),
                  const SizedBox(width: HudSpace.s16),
                  Text(
                    author,
                    style: HudType.author.copyWith(color: HudColors.text),
                  ),
                  if (width >= _dateFrom) ...[
                    const SizedBox(width: HudSpace.s16),
                    Text(
                      'Updated $lastUpdated',
                      style: HudType.meta.copyWith(color: HudColors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            // The accent line: the brand gradient along the bottom edge.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: HudSize.accentLine,
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: HudGradients.accentLine),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The rail. In a real prototype this drives the feature's scenario; here it
/// drives the layout itself, so the page can be reshaped without a rebuild.
class _LayoutRail extends StatelessWidget {
  const _LayoutRail({
    required this.spec,
    required this.content,
    required this.open,
    required this.onOpenChanged,
    required this.landing,
    required this.onLandingChanged,
    required this.mode,
    required this.restoreMode,
    required this.onModeChanged,
    required this.device,
    required this.onDevice,
    required this.onChanged,
    this.versions = const [],
    this.version,
    this.onVersion,
  });

  final List<HudVersion> versions;
  final String? version;
  final ValueChanged<String>? onVersion;

  final LayoutSpec spec;
  final HudContent content;
  final bool open;
  final ValueChanged<bool> onOpenChanged;
  final bool landing;
  final ValueChanged<bool> onLandingChanged;
  final HudSidebarMode mode;
  final HudSidebarMode restoreMode;
  final ValueChanged<HudSidebarMode> onModeChanged;
  final HudDevice device;
  final ValueChanged<HudDevice> onDevice;
  final ValueChanged<LayoutSpec> onChanged;

  @override
  Widget build(BuildContext context) => HudRail(
    versions: versions,
    version: version,
    onVersion: onVersion,
    content: content,
    landing: landing,
    onLandingChanged: onLandingChanged,
    open: open,
    onOpenChanged: onOpenChanged,
    mode: mode,
    restoreMode: restoreMode,
    onModeChanged: onModeChanged,
    device: device,
    onDevice: onDevice,
    mirrored: spec.railSide == RailSide.right,
    layoutControls: _controls(context),
  );

  Widget _controls(BuildContext context) => Padding(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Structure ──
        HudChoice<RailSide>(
          label: 'Rail side',
          value: spec.railSide,
          options: [for (final s in RailSide.values) (s, s.label)],
          onChanged: (s) => onChanged(spec.copyWith(railSide: s)),
        ),
        const SizedBox(height: HudSpace.s16),
        HudChoice<StageFit>(
          label: 'Phone fit',
          value: spec.stageFit,
          options: [for (final f in StageFit.values) (f, f.label)],
          onChanged: (f) => onChanged(spec.copyWith(stageFit: f)),
        ),
        const SizedBox(height: HudSpace.s16),
        HudChoice<StageBackground>(
          label: 'Stage background',
          value: spec.background,
          options: [for (final b in StageBackground.values) (b, b.label)],
          onChanged: (b) => onChanged(spec.copyWith(background: b)),
        ),

        const SizedBox(height: HudSpace.s20),
        const AuraDivider(color: AuraColors.borderInverseSubtle),

        // ── Dimensions ──
        // No rail width or padding: the sidebar and its panel have fixed
        // HUD sizes now (railWidth and railPad stay in the spec, unused).
        _SpecSlider(
          label: 'Stage padding · horizontal',
          value: spec.stagePadH,
          min: 0,
          max: 96,
          onChanged: (v) => onChanged(spec.copyWith(stagePadH: v)),
        ),
        _SpecSlider(
          label: 'Stage padding · vertical',
          value: spec.stagePadV,
          min: 0,
          max: 96,
          onChanged: (v) => onChanged(spec.copyWith(stagePadV: v)),
        ),

        const SizedBox(height: HudSpace.s8),
        const AuraDivider(color: AuraColors.borderInverseSubtle),
        const SizedBox(height: HudSpace.s8),

        // ── Header ──
        // No switch to hide it: without the header there is no way to pick
        // the phone or copy a link. Its height is fixed by the chips (see
        // HudSize), so only the side padding is tuned here.
        _SpecSlider(
          label: 'Header padding · horizontal',
          value: spec.headerPadH,
          min: 0,
          max: 64,
          onChanged: (v) => onChanged(spec.copyWith(headerPadH: v)),
        ),

        const SizedBox(height: HudSpace.s20),
        const AuraDivider(color: AuraColors.borderInverseSubtle),
        const SizedBox(height: HudSpace.s16),

        // The whole point of a sandbox: leaving with the numbers, not with
        // a screenshot someone has to measure.
        AuraText(
          'Current spec',
          style: AuraTextStyles.labelSm,
          color: AuraColors.textInverse,
        ),
        const SizedBox(height: HudSpace.s8),
        SelectableText(
          spec.toDartSource(),
          // The same mono face as the code viewer.
          style: GoogleFonts.jetBrainsMono(
            textStyle: AuraTextStyles.labelSmLight,
            color: AuraColors.textInverseSubtle,
          ),
        ),
      ],
    ),
  );
}

/// A labelled slider that reports whole pixels, with the value in the label so
/// a chosen number can be read off without opening dev tools.
class _SpecSlider extends StatelessWidget {
  const _SpecSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: HudSpace.s12),
    child: HudSlider(
      label: label,
      value: value,
      min: min,
      max: max,
      onChanged: onChanged,
    ),
  );
}
