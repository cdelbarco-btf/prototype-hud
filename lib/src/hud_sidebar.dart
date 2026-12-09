import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ds/hud_glass.dart';
import 'ds/hud_nav_item.dart';
import 'ds/hud_tokens.dart';
import 'ds/hud_tooltip.dart';
import 'hud_controls.dart' show HudLiquidDrop;
import 'hud_content.dart' show HudVersion;
import 'hud_devices.dart';
import 'hud_motion.dart';
import 'hud_versions.dart';

/// How much of the sidebar shows.
enum HudSidebarMode {
  /// Icons with their names.
  full,

  /// Icons only.
  short,

  /// Nothing but one floating button that brings it back.
  hidden,
}

/// One item of the sidebar.
class HudSidebarEntry {
  /// Creates an entry.
  const HudSidebarEntry({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  /// The glyph.
  final IconData icon;

  /// The name.
  final String label;

  /// What happens on tap.
  final VoidCallback onTap;

  /// A count on the icon.
  final int? badge;
}

/// The HUD's sidebar: a glass column that floats over the stage. At the top,
/// the categories; at the foot, Hide, the phone picker and Settings.
///
/// It has three modes ([HudSidebarMode]) and morphs between them as one
/// shape, on the HUD's liquid curves: full narrows to short as the names
/// fade, and hidden gathers the whole column into one floating button, at
/// the same corner, that brings it back.
///
/// **HUD only, never inside the phone.**
class HudSidebar extends StatelessWidget {
  /// Creates the sidebar.
  const HudSidebar({
    required this.mode,
    required this.onModeChanged,
    required this.top,
    required this.settings,
    required this.settingsIndex,
    required this.device,
    required this.onDevice,
    this.selected,
    this.highlight = 0,
    this.restoreMode = HudSidebarMode.full,
    this.mirrored = false,
    this.versions = const [],
    this.version,
    this.onVersion,
    super.key,
  });

  /// The prototype's versions, as its designer defines them. The picker
  /// shows only with two or more.
  final List<HudVersion> versions;

  /// The id of the version on the phone.
  final String? version;

  /// Called with the id of the version picked.
  final ValueChanged<String>? onVersion;

  /// How much shows.
  final HudSidebarMode mode;

  /// Called with the mode asked for.
  final ValueChanged<HudSidebarMode> onModeChanged;

  /// The categories, in order.
  final List<HudSidebarEntry> top;

  /// Settings, at the foot.
  final HudSidebarEntry settings;

  /// The index [selected] takes when Settings is open.
  final int settingsIndex;

  /// The phone on the stage.
  final HudDevice device;

  /// Called with the phone picked.
  final ValueChanged<HudDevice> onDevice;

  /// The open entry: an index into [top], or [settingsIndex]. Null with no
  /// panel open, so nothing is marked.
  final int? selected;

  /// Where the highlight rests while nothing is open, so it fades out in
  /// place instead of travelling.
  final int highlight;

  /// The mode the floating button brings back.
  final HudSidebarMode restoreMode;

  /// Whether it sits on the right of the stage.
  final bool mirrored;

  /// The top section's height: one row when full, two when short.
  static double _topHeight(bool full) =>
      full ? HudSize.control : HudSize.control * 2 + HudSpace.s4;

  /// Where Hide sits in the full sidebar's top row: at its far end.
  static const double _rowEnd =
      HudSize.sidebarFull - HudSpace.s8 * 2 - HudSize.control;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      var hidden = mode == HudSidebarMode.hidden;
      var width = switch (mode) {
        HudSidebarMode.full => HudSize.sidebarFull,
        HudSidebarMode.short => HudSize.sidebarShort,
        HudSidebarMode.hidden => HudSize.control,
      };
      return Align(
        alignment: mirrored ? Alignment.topRight : Alignment.topLeft,
        // One shape that morphs: its width and height travel on wobble, so
        // it overshoots a little and settles, like a liquid finding its
        // level.
        // A size tween rather than an animated container: wobble overshoots
        // past the end, and shrinking that would dip below zero. The floor
        // keeps the gathering shape a little drop instead.
        child: TweenAnimationBuilder<Size?>(
          tween: SizeTween(
            end: Size(width, hidden ? HudSize.control : box.maxHeight),
          ),
          duration: HudDuration.morph,
          curve: HudMotion.wobble,
          builder: (context, size, child) => SizedBox(
            width: math.max(size!.width, HudSize.chip),
            height: math.max(size.height, HudSize.chip),
            child: child,
          ),
          child: HudGlass(
            tint: HudColors.chrome,
            child: AnimatedSwitcher(
              duration: HudDuration.normal,
              switchInCurve: HudMotion.flow,
              switchOutCurve: HudMotion.flow,
              child: hidden
                  ? _FloatingButton(
                      key: const ValueKey('hidden'),
                      onTap: () => onModeChanged(restoreMode),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('column'),
                      child: _column(box.maxHeight),
                    ),
            ),
          ),
        ),
      );
    },
  );

  /// The column, laid out at its full height and never narrower than the
  /// short sidebar, so nothing squeezes while the shape morphs: the glass
  /// clips it instead.
  Widget _column(double height) => LayoutBuilder(
    builder: (context, now) {
      var full = mode == HudSidebarMode.full;
      var width = math.max(now.maxWidth, HudSize.sidebarShort);
      return OverflowBox(
        alignment: mirrored ? Alignment.topRight : Alignment.topLeft,
        minWidth: width,
        maxWidth: width,
        minHeight: height,
        maxHeight: height,
        child: Padding(
          padding: const EdgeInsets.all(HudSpace.s8),
          child: LayoutBuilder(
            builder: (context, inner) {
              const step = HudSize.control + HudSpace.s4;
              var firstTop = _topHeight(full) + HudSpace.s8;
              var at = selected ?? highlight;
              var dropTop = at == settingsIndex
                  ? inner.maxHeight - HudSize.control
                  : firstTop + at * step;
              return Stack(
                children: [
                  // One highlight that flows between items like a drop of
                  // liquid, under the open one.
                  HudLiquidDrop(
                    rect: Rect.fromLTWH(
                      0,
                      dropTop,
                      inner.maxWidth,
                      HudSize.control,
                    ),
                    color: HudColors.raised,
                    radius: HudRadius.item,
                    visible: selected != null,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Collapse and Hide, side by side when full; when
                      // short, Hide travels down under Collapse.
                      AnimatedContainer(
                        duration: HudDuration.morph,
                        curve: HudMotion.flow,
                        height: _topHeight(full),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: mirrored ? null : 0,
                              right: mirrored ? 0 : null,
                              top: 0,
                              width: HudSize.control,
                              height: HudSize.control,
                              child: HudNavItem(
                                icon: full == mirrored
                                    ? Icons.keyboard_double_arrow_right_rounded
                                    : Icons.keyboard_double_arrow_left_rounded,
                                label: full ? 'Collapse' : 'Expand',
                                expanded: false,
                                onTap: () => onModeChanged(
                                  full
                                      ? HudSidebarMode.short
                                      : HudSidebarMode.full,
                                ),
                              ),
                            ),
                            AnimatedPositioned(
                              duration: HudDuration.morph,
                              curve: HudMotion.wobble,
                              left: mirrored ? null : (full ? _rowEnd : 0),
                              right: mirrored ? (full ? _rowEnd : 0) : null,
                              top: full ? 0 : HudSize.control + HudSpace.s4,
                              width: HudSize.control,
                              height: HudSize.control,
                              child: HudNavItem(
                                icon: Icons.visibility_off_outlined,
                                label: 'Hide',
                                expanded: false,
                                onTap: () =>
                                    onModeChanged(HudSidebarMode.hidden),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: HudSpace.s8),
                      for (final (i, e) in top.indexed) ...[
                        if (i > 0) const SizedBox(height: HudSpace.s4),
                        HudNavItem(
                          icon: e.icon,
                          label: e.label,
                          badge: e.badge,
                          expanded: full,
                          selected: selected == i,
                          onTap: e.onTap,
                        ),
                      ],
                      const Spacer(),
                      // The version, right above the device: both say how
                      // the phone is seen, not what it shows.
                      if (versions.length > 1 && version != null) ...[
                        HudVersionPicker(
                          versions: versions,
                          value: version!,
                          onChanged: onVersion ?? (_) {},
                          targetAnchor: mirrored
                              ? Alignment.bottomLeft
                              : Alignment.bottomRight,
                          followerAnchor: mirrored
                              ? Alignment.bottomRight
                              : Alignment.bottomLeft,
                          offset: Offset(
                            mirrored ? -HudSpace.s20 : HudSpace.s20,
                            0,
                          ),
                          builder: (context, open, toggle) => HudNavItem(
                            icon: Icons.layers_outlined,
                            label: versions
                                .firstWhere(
                                  (v) => v.id == version,
                                  orElse: () => versions.first,
                                )
                                .label,
                            expanded: full,
                            onTap: toggle,
                            trailing: AnimatedRotation(
                              turns: open ? 0.5 : 0,
                              duration: HudDuration.normal,
                              curve: HudMotion.flow,
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                size: HudSize.iconSm,
                                color: HudColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: HudSpace.s4),
                      ],
                      HudDevicePicker(
                        value: device,
                        onChanged: onDevice,
                        // The picker opens beside the sidebar, its foot
                        // level with the item that opened it.
                        targetAnchor: mirrored
                            ? Alignment.bottomLeft
                            : Alignment.bottomRight,
                        followerAnchor: mirrored
                            ? Alignment.bottomRight
                            : Alignment.bottomLeft,
                        offset: Offset(
                          mirrored ? -HudSpace.s20 : HudSpace.s20,
                          0,
                        ),
                        builder: (context, open, toggle) => HudNavItem(
                          icon: Icons.smartphone_rounded,
                          label: device.label,
                          expanded: full,
                          onTap: toggle,
                          trailing: AnimatedRotation(
                            turns: open ? 0.5 : 0,
                            duration: HudDuration.normal,
                            curve: HudMotion.flow,
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              size: HudSize.iconSm,
                              color: HudColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: HudSpace.s4),
                      HudNavItem(
                        icon: settings.icon,
                        label: settings.label,
                        expanded: full,
                        selected: selected == settingsIndex,
                        onTap: settings.onTap,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
}

/// What is left of the hidden sidebar: one button, floating at the corner
/// the sidebar gathered into.
class _FloatingButton extends StatefulWidget {
  const _FloatingButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  State<_FloatingButton> createState() => _FloatingButtonState();
}

class _FloatingButtonState extends State<_FloatingButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => HudTooltip(
    message: 'Show sidebar',
    child: Semantics(
      button: true,
      label: 'Show sidebar',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Center(
            child: Icon(
              Icons.view_sidebar_outlined,
              size: HudSize.icon,
              color: _hover ? HudColors.text : HudColors.iconMuted,
            ),
          ),
        ),
      ),
    ),
  );
}
