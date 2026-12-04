import 'package:flutter/material.dart';

import '../hud_motion.dart';
import 'hud_tokens.dart';
import 'hud_tooltip.dart';

/// A control you press: a pill with a label, an icon and label, or an icon
/// alone ([label] null); with a trailing chevron that turns while [open].
/// Sinks and bounces back on press.
///
/// The HUD's rule: **chips are things you press; information is text.**
///
/// **HUD only, never inside the phone.** Not exported from the package.
class HudChip extends StatefulWidget {
  /// Creates the chip.
  const HudChip({
    required this.semanticLabel,
    required this.onPressed,
    this.label,
    this.icon,
    this.chevron = false,
    this.open = false,
    this.onCard = false,
    this.target = false,
    super.key,
  }) : assert(label != null || icon != null, 'A chip needs a label or icon');

  /// What it says. Null for an icon-only chip.
  final String? label;

  /// The leading glyph.
  final IconData? icon;

  /// Whether it opens something (a trailing chevron).
  final bool chevron;

  /// Whether what it opens is open: the chevron turns.
  final bool open;

  /// Whether it sits on a card (layer 2, the chip's own colour): it rises
  /// to layer 3 so it reads as a chip at rest.
  final bool onCard;

  /// Whether it answers taps in a [HudSize.target] (48) band around its
  /// 32 pill, for chips that stand alone, such as Events.
  final bool target;

  /// What it does, for screen readers and an icon-only chip's tooltip.
  final String semanticLabel;

  /// What happens on press.
  final VoidCallback onPressed;

  @override
  State<HudChip> createState() => _HudChipState();
}

class _HudChipState extends State<HudChip> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    var label = widget.label;
    var iconOnly = label == null;
    Widget chip = Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _down ? 0.88 : 1,
            duration: HudDuration.slow,
            curve: HudMotion.wobble,
            child: AnimatedContainer(
              duration: HudDuration.slow,
              curve: HudMotion.flow,
              height: HudSize.chip,
              constraints: const BoxConstraints(minWidth: HudSize.chip),
              padding: iconOnly
                  ? EdgeInsets.zero
                  : EdgeInsets.only(
                      left: widget.icon != null ? HudSpace.s12 : HudSpace.s16,
                      right: widget.chevron ? HudSpace.s12 : HudSpace.s16,
                    ),
              decoration: BoxDecoration(
                color: widget.onCard
                    ? (_hover
                          ? HudColors.chipOnCardHover
                          : HudColors.chipOnCard)
                    : (_hover ? HudColors.chipHover : HudColors.chip),
                borderRadius: BorderRadius.circular(HudRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null)
                    Icon(
                      widget.icon,
                      size: HudSize.icon,
                      color: HudColors.text,
                    ),
                  if (widget.icon != null && !iconOnly)
                    const SizedBox(width: HudSpace.s8),
                  if (!iconOnly)
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HudType.control.copyWith(color: HudColors.text),
                      ),
                    ),
                  if (widget.chevron) ...[
                    const SizedBox(width: HudSpace.s4),
                    AnimatedRotation(
                      turns: widget.open ? 0.5 : 0,
                      duration: HudDuration.normal,
                      curve: HudMotion.flow,
                      child: const Icon(
                        Icons.expand_more_rounded,
                        size: HudSize.iconSm,
                        color: HudColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (widget.target) {
      chip = Padding(
        padding: const EdgeInsets.symmetric(
          vertical: (HudSize.target - HudSize.chip) / 2,
        ),
        child: chip,
      );
    }
    if (iconOnly) {
      chip = HudTooltip(message: widget.semanticLabel, child: chip);
    }
    return chip;
  }
}
