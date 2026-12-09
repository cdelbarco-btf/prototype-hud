import 'package:aura_ds/aura_ds.dart' show AuraColors, AuraShadows;
import 'package:flutter/material.dart';

import 'ds/hud_tokens.dart';
import 'hud_content.dart';
import 'hud_motion.dart';

/// Picks the version of the prototype on the phone, at the sidebar's foot:
/// whatever opens it ([builder], a sidebar item) and a menu beside it with
/// one row per version, its note under it, and the picked one with the
/// lime *Active* badge. The device picker's surface and liquid motion,
/// with taller rows (48) that carry each version's note.
///
/// Versions are the designer's (see *Versions* in GUIDE.md).
///
/// **Local to the HUD, not part of Aura DS.**
class HudVersionPicker extends StatefulWidget {
  /// Creates the picker.
  const HudVersionPicker({
    required this.versions,
    required this.value,
    required this.onChanged,
    required this.builder,
    this.targetAnchor = Alignment.bottomRight,
    this.followerAnchor = Alignment.bottomLeft,
    this.offset = Offset.zero,
    super.key,
  });

  /// Every version, in the designer's order.
  final List<HudVersion> versions;

  /// The id of the version on the phone.
  final String value;

  /// Called with the id of the version picked.
  final ValueChanged<String> onChanged;

  /// What opens the menu, given whether it is open and how to toggle it.
  final Widget Function(BuildContext context, bool open, VoidCallback toggle)
  builder;

  /// Where the menu hangs from what opens it.
  final Alignment targetAnchor;
  final Alignment followerAnchor;
  final Offset offset;

  @override
  State<HudVersionPicker> createState() => _HudVersionPickerState();
}

class _HudVersionPickerState extends State<HudVersionPicker>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _link = LayerLink();

  // Made up front, not lazily: a picker unmounted before it was ever opened
  // would otherwise create its ticker inside dispose().
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: HudDuration.settle);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  bool get _open => _portal.isShowing;

  void _toggle() => _open ? _close() : _show();

  void _show() {
    _portal.show();
    _motion.forward(from: 0);
    setState(() {});
  }

  Future<void> _close() async {
    await _motion.reverse();
    if (mounted) setState(_portal.hide);
  }

  void _pick(String id) {
    widget.onChanged(id);
    _close();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayChildBuilder: (context) => Stack(
      children: [
        // A clear layer under the menu: a click anywhere else closes it.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _close,
          ),
        ),
        CompositedTransformFollower(
          link: _link,
          targetAnchor: widget.targetAnchor,
          followerAnchor: widget.followerAnchor,
          offset: widget.offset,
          child: _menu(),
        ),
      ],
    ),
    child: CompositedTransformTarget(
      link: _link,
      child: widget.builder(context, _open, _toggle),
    ),
  );

  /// The menu drops from what opened it: it fades in, slides a touch and
  /// settles, on the flow curve.
  Widget _menu() {
    var t = CurvedAnimation(parent: _motion, curve: HudMotion.flow);
    return FadeTransition(
      opacity: t,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(t),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(t),
          alignment: widget.followerAnchor,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: HudSize.menu,
              padding: const EdgeInsets.all(HudSpace.s8),
              decoration: BoxDecoration(
                color: AuraColors.surfaceInverseL1,
                borderRadius: BorderRadius.circular(HudRadius.item),
                border: Border.all(color: AuraColors.borderInverseSubtle),
                boxShadow: AuraShadows.large,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      HudSpace.s8,
                      HudSpace.s4,
                      HudSpace.s8,
                      HudSpace.s8,
                    ),
                    child: Text(
                      'VERSIONS',
                      style: HudType.eyebrow.copyWith(
                        color: HudColors.textMuted,
                      ),
                    ),
                  ),
                  for (final v in widget.versions)
                    _VersionRow(
                      key: ValueKey(v.id),
                      version: v,
                      picked: v.id == widget.value,
                      onTap: () => _pick(v.id),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One version in the menu: its label, its note under it, and the lime
/// *Active* badge when it is on the phone.
class _VersionRow extends StatefulWidget {
  const _VersionRow({
    required this.version,
    required this.picked,
    required this.onTap,
    super.key,
  });

  final HudVersion version;
  final bool picked;
  final VoidCallback onTap;

  @override
  State<_VersionRow> createState() => _VersionRowState();
}

class _VersionRowState extends State<_VersionRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    var note = widget.version.note;
    return Semantics(
      button: true,
      selected: widget.picked,
      label: widget.version.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: HudDuration.press,
            curve: HudMotion.flow,
            constraints: const BoxConstraints(minHeight: HudSize.target),
            padding: const EdgeInsets.symmetric(
              horizontal: HudSpace.s8,
              vertical: HudSpace.s8,
            ),
            decoration: BoxDecoration(
              // The badge marks the active one; the raised layer is for
              // hover only.
              color: _hover
                  ? AuraColors.surfaceInverseL3
                  : AuraColors.surfaceInverseL1,
              borderRadius: BorderRadius.circular(HudRadius.sm),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // The label, and beside the active one a lime badge:
                      // lime marks only what is active.
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.version.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HudType.control.copyWith(
                                color: HudColors.text,
                                fontWeight: widget.picked
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (widget.picked) ...[
                            const SizedBox(width: HudSpace.s8),
                            const _ActiveBadge(),
                          ],
                        ],
                      ),
                      if (note != null) ...[
                        const SizedBox(height: HudSpace.s4),
                        Text(
                          note,
                          style: HudType.note.copyWith(
                            color: HudColors.textMuted,
                          ),
                        ),
                      ],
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

/// The badge beside the version on the phone.
class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: HudSpace.s8,
      vertical: HudSpace.s2,
    ),
    decoration: BoxDecoration(
      color: HudColors.accent,
      borderRadius: BorderRadius.circular(HudRadius.full),
    ),
    child: Text(
      'Active',
      style: HudType.badge.copyWith(color: HudColors.onAccent),
    ),
  );
}
