import 'dart:async';

import 'package:flutter/material.dart';

import '../hud_motion.dart';
import 'hud_tokens.dart';

/// The HUD's tooltip: a small dark label that names an icon after a short
/// hover, beside it. The HUD's own, not Material's: it unmounts cleanly
/// when what it names goes away under the mouse (the sidebar gathering into
/// its button, for one).
///
/// **HUD only, never inside the phone.**
class HudTooltip extends StatefulWidget {
  /// Creates the tooltip.
  const HudTooltip({
    required this.message,
    required this.child,
    this.side = AxisDirection.right,
    super.key,
  });

  /// What it says.
  final String message;

  /// What it names.
  final Widget child;

  /// Which side of [child] it shows on.
  final AxisDirection side;

  @override
  State<HudTooltip> createState() => _HudTooltipState();
}

class _HudTooltipState extends State<HudTooltip> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  Timer? _wait;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _enter() {
    _wait?.cancel();
    _wait = Timer(HudDuration.slow, () {
      if (mounted) _portal.show();
    });
  }

  void _exit() {
    _wait?.cancel();
    if (_portal.isShowing) _portal.hide();
  }

  @override
  Widget build(BuildContext context) {
    var (target, follower, offset) = switch (widget.side) {
      AxisDirection.right => (
        Alignment.centerRight,
        Alignment.centerLeft,
        const Offset(HudSpace.s12, 0),
      ),
      AxisDirection.left => (
        Alignment.centerLeft,
        Alignment.centerRight,
        const Offset(-HudSpace.s12, 0),
      ),
      AxisDirection.down => (
        Alignment.bottomCenter,
        Alignment.topCenter,
        const Offset(0, HudSpace.s8),
      ),
      AxisDirection.up => (
        Alignment.topCenter,
        Alignment.bottomCenter,
        const Offset(0, -HudSpace.s8),
      ),
    };
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => CompositedTransformFollower(
        link: _link,
        targetAnchor: target,
        followerAnchor: follower,
        offset: offset,
        child: Align(
          alignment: follower,
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: HudDuration.normal,
              curve: HudMotion.flow,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: HudSpace.s8,
                  vertical: HudSpace.s8,
                ),
                decoration: BoxDecoration(
                  color: HudColors.chrome,
                  borderRadius: BorderRadius.circular(HudSpace.s8),
                  border: Border.all(color: HudColors.glassEdge),
                ),
                child: Text(
                  widget.message,
                  style: HudType.meta.copyWith(color: HudColors.text),
                ),
              ),
            ),
          ),
        ),
      ),
      child: CompositedTransformTarget(
        link: _link,
        // A press closes it at once: what it names may be about to go
        // away (Hide gathers the sidebar into its button).
        child: Listener(
          onPointerDown: (_) => _exit(),
          child: MouseRegion(
            onEnter: (_) => _enter(),
            onExit: (_) => _exit(),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
