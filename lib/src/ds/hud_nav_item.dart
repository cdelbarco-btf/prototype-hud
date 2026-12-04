import 'package:flutter/material.dart';

import '../hud_motion.dart';
import 'hud_tokens.dart';
import 'hud_tooltip.dart';

/// One item of the sidebar: an icon and its name. With [expanded] off (the
/// short sidebar) only the icon shows, and the name fades out as the sidebar
/// narrows; a tooltip names it instead.
///
/// The selected item's icon turns lime and grows a touch; the highlight
/// under it is drawn by the sidebar, as one drop that travels between
/// items.
///
/// **HUD only, never inside the phone.**
class HudNavItem extends StatefulWidget {
  /// Creates the item.
  const HudNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.expanded = true,
    this.selected = false,
    this.badge,
    this.trailing,
    super.key,
  });

  /// The glyph.
  final IconData icon;

  /// The name.
  final String label;

  /// What happens on tap.
  final VoidCallback onTap;

  /// Whether the name shows (the full sidebar).
  final bool expanded;

  /// Whether it is the open category.
  final bool selected;

  /// A count on the icon.
  final int? badge;

  /// Something after the name, in the full sidebar (a chevron).
  final Widget? trailing;

  @override
  State<HudNavItem> createState() => _HudNavItemState();
}

class _HudNavItemState extends State<HudNavItem> {
  /// What the name has beside the icon in the full sidebar.
  static const double _labelWidth =
      HudSize.sidebarFull - HudSpace.s8 * 2 - HudSize.control;

  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    var selected = widget.selected;
    Widget item = Semantics(
      button: true,
      selected: selected,
      label: widget.label,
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
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _down ? 0.94 : 1,
            duration: HudDuration.slow,
            curve: HudMotion.wobble,
            child: AnimatedContainer(
              duration: HudDuration.slow,
              curve: HudMotion.flow,
              height: HudSize.control,
              decoration: BoxDecoration(
                color: !selected && _hover
                    ? HudColors.hover
                    : HudColors.hover.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(HudRadius.item),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: HudSize.control,
                    height: HudSize.control,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedScale(
                          scale: selected ? 1.1 : 1,
                          duration: HudDuration.slow,
                          curve: HudMotion.wobble,
                          child: TweenAnimationBuilder<Color?>(
                            tween: ColorTween(
                              end: selected
                                  ? HudColors.accent
                                  : _hover
                                  ? HudColors.text
                                  : HudColors.iconMuted,
                            ),
                            duration: HudDuration.slow,
                            curve: HudMotion.flow,
                            builder: (context, color, _) => Icon(
                              widget.icon,
                              size: HudSize.icon,
                              color: color,
                            ),
                          ),
                        ),
                        if (widget.badge != null)
                          Positioned(
                            top: HudSpace.s4,
                            right: HudSpace.s4,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: HudSize.icon,
                              ),
                              height: HudSize.icon,
                              padding: const EdgeInsets.symmetric(
                                horizontal: HudSpace.s4,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: HudColors.accent,
                                borderRadius: BorderRadius.circular(
                                  HudRadius.full,
                                ),
                              ),
                              child: Text(
                                '${widget.badge}',
                                style: HudType.badge.copyWith(
                                  color: HudColors.onAccent,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // The name is laid out at the full sidebar's width and the
                  // glass clips it, so it never reflows while the sidebar
                  // morphs. It fades with the width: out first when the
                  // sidebar narrows, in last when it widens.
                  Expanded(
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.centerLeft,
                        minWidth: _labelWidth,
                        maxWidth: _labelWidth,
                        child: AnimatedOpacity(
                          opacity: widget.expanded ? 1 : 0,
                          duration: widget.expanded
                              ? HudDuration.morph
                              : HudDuration.fast,
                          curve: widget.expanded
                              ? const Interval(0.4, 1, curve: HudMotion.flow)
                              : HudMotion.flow,
                          child: Row(
                            children: [
                              const SizedBox(width: HudSpace.s4),
                              Expanded(
                                child: Text(
                                  widget.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: HudType.control.copyWith(
                                    color: selected || _hover
                                        ? HudColors.text
                                        : HudColors.textMuted,
                                  ),
                                ),
                              ),
                              ?widget.trailing,
                              const SizedBox(width: HudSpace.s8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!widget.expanded) {
      item = HudTooltip(message: widget.label, child: item);
    }
    return item;
  }
}
