import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'hud_tokens.dart';

/// The HUD's glass: a surface that floats over the stage and lets it show
/// through, blurred and tinted dark. The HUD's own, not Aura's glass.
///
/// Its [radius] animates, so a glass shape can morph (the sidebar into its
/// floating button) on the HUD's liquid curves.
///
/// **HUD only, never inside the phone.**
class HudGlass extends StatelessWidget {
  /// Creates a glass surface.
  const HudGlass({
    required this.child,
    this.radius = HudRadius.panel,
    this.tint,
    super.key,
  });

  /// What sits on the glass.
  final Widget child;

  /// The corner radius.
  final double radius;

  /// The glass's colour; [HudColors.glass] when null. The header passes
  /// [HudColors.chrome], a solid, darker tint.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    var shape = BorderRadius.circular(radius);
    return DecoratedBox(
      // The shadow sits outside the clip, so the glass lifts off the stage.
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: HudColors.glassShadow,
            blurRadius: HudSpace.s32,
            offset: const Offset(0, HudSpace.s8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: HudGlassSpec.blur,
            sigmaY: HudGlassSpec.blur,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tint ?? HudColors.glass,
              borderRadius: shape,
              border: Border.all(color: HudColors.glassEdge),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
