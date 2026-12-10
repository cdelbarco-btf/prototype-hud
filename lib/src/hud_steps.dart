import 'package:aura_ds/aura_ds.dart';
import 'package:flutter/material.dart';

import 'ds/hud_chip.dart';
import 'ds/hud_glass.dart';
import 'ds/hud_tokens.dart';
import 'ds/hud_tooltip.dart';
import 'hud_content.dart';
import 'hud_controls.dart';
import 'hud_inspector.dart';
import 'hud_motion.dart';
import 'hud_prototype.dart';

/// How much of the steps sidebar shows.
enum HudStepsMode {
  /// The steps, the current one with its description, and Back and Next.
  expanded,

  /// The journey's title, the current step, and Back and Next.
  collapsed,

  /// One button at the edge that brings it back.
  hidden,
}

/// The steps sidebar, on the edge opposite the rail (Dec 4, 2026,
/// Christian): the journey of the view on the phone, that is, its states
/// in order, grouped as the view groups them. The current one carries its
/// description; Back and Next walk them. The rail keeps only the views.
class HudStepsPanel extends StatelessWidget {
  /// Creates the sidebar for [content], in [mode].
  const HudStepsPanel({
    required this.content,
    required this.mode,
    required this.onModeChanged,
    required this.restoreMode,
    this.mirrored = false,
    super.key,
  });

  /// The prototype's content.
  final HudContent content;

  /// How much of it shows.
  final HudStepsMode mode;

  /// The mode its button brings back once hidden.
  final HudStepsMode restoreMode;

  /// Called to expand, collapse or hide it.
  final ValueChanged<HudStepsMode> onModeChanged;

  /// Whether it sits on the left (the rail is on the right).
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    var p = HudPrototypeScope.of(context);
    var view = content.view(p.view);
    var states = content.statesOf(p.view);
    var at = states.indexWhere((s) => s.id == p.state);
    var guide = view.guide;
    var title = guide?.title ?? view.label;
    void go(int i) => p.setState(states[i].id);
    var back = at > 0 ? () => go(at - 1) : null;
    var next = at >= 0 && at < states.length - 1 ? () => go(at + 1) : null;

    if (mode == HudStepsMode.hidden) {
      // Folded to a handle, the sidebar keeps what the phone needs to be
      // walked: Back, where it is, Next, and the guide's compact control
      // (such as the platform), so nothing is out of reach.
      var tip = mirrored ? AxisDirection.right : AxisDirection.left;
      return Align(
        alignment: mirrored ? Alignment.topLeft : Alignment.topRight,
        child: HudGlass(
          tint: HudColors.chrome,
          radius: HudSize.stepsHandle / 2,
          child: SizedBox(
            width: HudSize.stepsHandle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ShowButton(
                  mirrored: mirrored,
                  onTap: () => onModeChanged(restoreMode),
                ),
                if (guide?.compact != null) guide!.compact!(context),
                HudTooltip(
                  message: 'Back',
                  side: tip,
                  child: HudIconButton(
                    icon: Icons.arrow_back_rounded,
                    semanticLabel: 'Back',
                    target: HudSize.target,
                    onPressed: back,
                  ),
                ),
                if (at >= 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: HudSpace.s4),
                    child: Semantics(
                      label: 'Step ${at + 1} of ${states.length}',
                      excludeSemantics: true,
                      child: Text(
                        '${at + 1}/${states.length}',
                        style: HudType.meta.copyWith(color: HudColors.text),
                      ),
                    ),
                  ),
                HudTooltip(
                  message: 'Next',
                  side: tip,
                  child: HudIconButton(
                    icon: Icons.arrow_forward_rounded,
                    semanticLabel: 'Next',
                    target: HudSize.target,
                    onPressed: next,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    var expanded = mode == HudStepsMode.expanded;
    var header = Padding(
      padding: const EdgeInsets.fromLTRB(
        HudSpace.s20,
        HudSpace.s8,
        HudSpace.s4,
        HudSpace.s4,
      ),
      child: Row(
        children: [
          Expanded(
            child: AuraText(
              title.toUpperCase(),
              style: AuraTextStyles.labelSm,
              color: AuraColors.textInverseSubtle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          HudIconButton(
            icon: expanded
                ? Icons.unfold_less_rounded
                : Icons.unfold_more_rounded,
            semanticLabel: expanded ? 'Collapse steps' : 'Expand steps',
            target: HudSize.target,
            onPressed: () => onModeChanged(
              expanded ? HudStepsMode.collapsed : HudStepsMode.expanded,
            ),
          ),
          HudIconButton(
            icon: Icons.visibility_off_outlined,
            semanticLabel: 'Hide steps',
            target: HudSize.target,
            onPressed: () => onModeChanged(HudStepsMode.hidden),
          ),
        ],
      ),
    );
    var buttons = Padding(
      padding: const EdgeInsets.fromLTRB(
        HudSpace.s20,
        HudSpace.s12,
        HudSpace.s20,
        HudSpace.s20,
      ),
      child: Row(
        children: [
          Expanded(
            child: _StepButton(
              label: 'Back',
              icon: Icons.arrow_back_rounded,
              onTap: back,
            ),
          ),
          const SizedBox(width: HudSpace.s8),
          Expanded(
            child: _StepButton(
              label: 'Next',
              icon: Icons.arrow_forward_rounded,
              primary: true,
              onTap: next,
            ),
          ),
        ],
      ),
    );
    var count = at >= 0 ? '${at + 1} of ${states.length}' : '${states.length}';

    if (!expanded) {
      return Align(
        alignment: Alignment.topCenter,
        child: HudGlass(
          tint: HudColors.chrome,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: HudSpace.s20),
                child: AuraText(
                  at >= 0 ? '$count · ${states[at].label}' : count,
                  style: AuraTextStyles.labelMdStrong,
                  color: AuraColors.textInverse,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              buttons,
            ],
          ),
        ),
      );
    }

    // The steps, under their group captions, numbered in order.
    var rows = <Widget>[];
    String? group;
    for (final (i, s) in states.indexed) {
      if (s.group != null && s.group != group) {
        group = s.group;
        rows.add(_Caption(group!));
      }
      var detail = i == at
          ? (guide?.detail?.call(context, s.id) ??
                (s.note == null ? null : HudStepDetail(note: s.note)))
          : null;
      rows.add(
        _StepItem(
          lead: '${i + 1}',
          label: s.label,
          current: i == at,
          detail: detail,
          onTap: () => go(i),
        ),
      );
    }
    // A view with steps and events: its events under its steps.
    var events = content.actionsOn(p.view);
    if (events.isNotEmpty) {
      rows
        ..add(const SizedBox(height: HudSpace.s8))
        ..add(const _Caption('Events'))
        ..addAll(_eventRows(context, content, events));
    }
    return HudGlass(
      tint: HudColors.chrome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (guide?.header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HudSpace.s20,
                0,
                HudSpace.s20,
                HudSpace.s12,
              ),
              child: guide!.header!(context),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HudSpace.s20,
              0,
              HudSpace.s20,
              HudSpace.s4,
            ),
            child: AuraText(
              count,
              style: AuraTextStyles.labelSmLight,
              color: AuraColors.textInverseSubtle,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: HudSpace.s12),
              children: rows,
            ),
          ),
          buttons,
        ],
      ),
    );
  }
}

/// The description under the current step, in the HUD's look: when it
/// happens, its title, a tag (such as a priority) with a line beside it,
/// a note and what to try.
class HudStepDetail extends StatelessWidget {
  /// Creates the description.
  const HudStepDetail({
    this.eyebrow,
    this.title,
    this.tag,
    this.meta,
    this.note,
    this.hint,
    super.key,
  });

  /// When it happens, such as "Monday · 8:10 AM".
  final String? eyebrow;

  /// What happens.
  final String? title;

  /// A short tag, such as "P1".
  final String? tag;

  /// A line beside the tag, such as the view in the app map.
  final String? meta;

  /// The rule or story behind it.
  final String? note;

  /// What to try on the phone, such as "Tap the push."
  final String? hint;

  @override
  Widget build(BuildContext context) {
    // Readable body in the sidebar: 14, with paragraph rhythm.
    var prose = HudType.body;
    return Padding(
      padding: const EdgeInsets.only(top: HudSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null)
            AuraText(
              eyebrow!,
              style: AuraTextStyles.labelSm,
              color: AuraColors.textInverseSubtle,
            ),
          if (title != null) ...[
            const SizedBox(height: HudSpace.s4),
            AuraText(
              title!,
              style: AuraTextStyles.labelMdStrong,
              color: AuraColors.textInverse,
            ),
          ],
          if (tag != null || meta != null) ...[
            const SizedBox(height: HudSpace.s8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tag != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HudSpace.s8,
                      vertical: HudSpace.s2,
                    ),
                    decoration: BoxDecoration(
                      color: AuraColors.surfaceInverseL3,
                      borderRadius: BorderRadius.circular(HudRadius.full),
                    ),
                    child: AuraText(
                      tag!,
                      style: AuraTextStyles.labelSm,
                      color: AuraColors.textInverse,
                    ),
                  ),
                  const SizedBox(width: HudSpace.s8),
                ],
                if (meta != null)
                  Expanded(
                    child: AuraText(
                      meta!,
                      style: prose,
                      color: AuraColors.textInverseMuted,
                    ),
                  ),
              ],
            ),
          ],
          if (note != null) ...[
            const SizedBox(height: HudSpace.s8),
            AuraText(note!, style: prose, color: AuraColors.textInverseMuted),
          ],
          if (hint != null) ...[
            const SizedBox(height: HudSpace.s8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: HudSpace.s16,
                  color: AuraColors.interactiveAccentOn,
                ),
                const SizedBox(width: HudSpace.s8),
                Expanded(
                  child: AuraText(
                    hint!,
                    style: prose,
                    color: AuraColors.textInverse,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A group's caption over its steps.
class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      HudSpace.s8,
      HudSpace.s12,
      HudSpace.s8,
      HudSpace.s4,
    ),
    child: AuraText(
      text.toUpperCase(),
      style: AuraTextStyles.labelSm,
      color: AuraColors.textInverseSubtle,
    ),
  );
}

/// A step: its number and name; the current one is raised, with a lime
/// number, and unfolds its description.
class _StepItem extends StatefulWidget {
  const _StepItem({
    required this.lead,
    required this.label,
    required this.current,
    required this.onTap,
    this.detail,
  });

  final String lead;
  final String label;
  final bool current;
  final VoidCallback onTap;
  final Widget? detail;

  @override
  State<_StepItem> createState() => _StepItemState();
}

class _StepItemState extends State<_StepItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    var current = widget.current;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: current,
        label: 'Step ${widget.lead}',
        onTap: widget.onTap,
        child: _item(current),
      ),
    );
  }

  Widget _item(bool current) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          constraints: const BoxConstraints(minHeight: HudSize.target),
          duration: HudDuration.slow,
          curve: HudMotion.flow,
          margin: const EdgeInsets.only(bottom: HudSpace.s2),
          padding: const EdgeInsets.all(HudSpace.s12),
          decoration: BoxDecoration(
            color: current
                ? AuraColors.surfaceInverseL3
                : hudRowFill(hover: _hover),
            borderRadius: BorderRadius.circular(HudRadius.item),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: HudSpace.s24,
                height: HudSpace.s24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current
                      ? AuraColors.interactiveAccentOn
                      : AuraColors.surfaceInverseL3,
                ),
                child: AuraText(
                  widget.lead,
                  style: AuraTextStyles.labelSm,
                  // Muted, not subtle: subtle on layer 3 is under 4.5:1.
                  color: current
                      ? AuraColors.textOnAccentBright
                      : AuraColors.textInverseMuted,
                ),
              ),
              const SizedBox(width: HudSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: HudSpace.s4),
                      child: AuraText(
                        widget.label,
                        style: current
                            ? AuraTextStyles.labelMdStrong
                            : AuraTextStyles.labelMd,
                        color: current
                            ? AuraColors.textInverse
                            : AuraColors.textInverseMuted,
                      ),
                    ),
                    AnimatedSize(
                      duration: HudDuration.expand,
                      curve: HudMotion.flow,
                      alignment: Alignment.topLeft,
                      child:
                          widget.detail ??
                          const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back or Next: a pill; Next in lime. Faded and inert at either end.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    var on = onTap != null;
    var fg = primary ? AuraColors.textOnAccentBright : AuraColors.textInverse;
    var glyph = Icon(icon, size: HudSpace.s16, color: fg);
    return Semantics(
      button: true,
      enabled: on,
      label: label,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: on ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedOpacity(
            opacity: on ? 1 : 0.4,
            duration: HudDuration.slow,
            child: Container(
              height: HudSize.target,
              decoration: BoxDecoration(
                color: primary
                    ? AuraColors.interactiveAccentOn
                    : AuraColors.surfaceInverseL3,
                borderRadius: BorderRadius.circular(HudRadius.full),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!primary) ...[glyph, const SizedBox(width: HudSpace.s8)],
                  AuraText(
                    label,
                    style: AuraTextStyles.labelMdStrong,
                    color: fg,
                  ),
                  if (primary) ...[const SizedBox(width: HudSpace.s8), glyph],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What is left of the hidden sidebar: a button that brings it back.
class _ShowButton extends StatefulWidget {
  const _ShowButton({
    required this.mirrored,
    required this.onTap,
    this.label = 'Show steps',
    this.icon = Icons.format_list_numbered_rounded,
  });

  final bool mirrored;
  final VoidCallback onTap;
  final String label;
  final IconData icon;

  @override
  State<_ShowButton> createState() => _ShowButtonState();
}

class _ShowButtonState extends State<_ShowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => HudTooltip(
    message: widget.label,
    side: widget.mirrored ? AxisDirection.right : AxisDirection.left,
    child: Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: SizedBox.square(
            dimension: HudSize.target,
            child: Icon(
              widget.icon,
              size: HudSize.icon,
              color: _hover ? HudColors.text : HudColors.iconMuted,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Fires [a] into the phone. An event that lives on another screen moves
/// the phone there first (keeping the state when that screen has it, else
/// its first) and fires once that screen has mounted.
void hudFireAction(BuildContext context, HudContent content, HudAction a) {
  var p = HudPrototypeScope.of(context);
  if (a.view != null &&
      (a.view != p.view || (a.state != null && a.state != p.state))) {
    HudInspectorScope.of(context).focus = null;
    var states = content.statesOf(a.view!);
    var keep = states.any((st) => st.id == p.state);
    p.show(
      a.view!,
      content.flowOf(a.view!),
      state: a.state ?? (keep || states.isEmpty ? null : states.first.id),
    );
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => p.fire(a))
      ..scheduleFrame();
    return;
  }
  p.fire(a);
}

/// The events of the view on the phone, as chips under their group
/// captions (no caption when there is only the default group).
List<Widget> _eventRows(
  BuildContext context,
  HudContent content,
  List<HudAction> actions,
) {
  var groups = <String?, List<HudAction>>{};
  for (final a in actions) {
    (groups[a.group] ??= []).add(a);
  }
  var single = groups.length == 1 && groups.keys.first == null;
  return [
    for (final MapEntry(key: title, value: list) in groups.entries) ...[
      if (!single) _Caption(title ?? 'Events'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: HudSpace.s8),
        child: Wrap(
          spacing: HudSpace.s8,
          // Each chip carries its own 48 band, so rows sit 16 apart.
          runSpacing: 0,
          children: [
            for (final a in list)
              HudChip(
                label: a.label,
                icon: a.icon,
                semanticLabel: a.label,
                onCard: true,
                target: true,
                onPressed: () => hudFireAction(context, content, a),
              ),
          ],
        ),
      ),
      const SizedBox(height: HudSpace.s12),
    ],
  ];
}

/// The events sidebar, on the same edge as the steps: for a view with no
/// steps but with events (a live screen), the moments that fire into the
/// phone, options only, under their group captions (Dec 10, 2026,
/// Christian). A view with both shows its events under its steps, in
/// [HudStepsPanel]. The rail keeps only the views.
class HudEventsPanel extends StatelessWidget {
  /// Creates the sidebar for [content], in [mode].
  const HudEventsPanel({
    required this.content,
    required this.mode,
    required this.onModeChanged,
    required this.restoreMode,
    this.mirrored = false,
    super.key,
  });

  /// The prototype's content.
  final HudContent content;

  /// How much of it shows (collapsed and expanded look the same).
  final HudStepsMode mode;

  /// The mode its button brings back once hidden.
  final HudStepsMode restoreMode;

  /// Called to show or hide it.
  final ValueChanged<HudStepsMode> onModeChanged;

  /// Whether it sits on the left (the rail is on the right).
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    var p = HudPrototypeScope.of(context);
    var actions = content.actionsOn(p.view);
    if (mode == HudStepsMode.hidden) {
      return Align(
        alignment: mirrored ? Alignment.topLeft : Alignment.topRight,
        child: HudGlass(
          tint: HudColors.chrome,
          radius: HudSize.stepsHandle / 2,
          child: SizedBox(
            width: HudSize.stepsHandle,
            child: _ShowButton(
              mirrored: mirrored,
              label: 'Show events',
              icon: Icons.bolt_rounded,
              onTap: () => onModeChanged(restoreMode),
            ),
          ),
        ),
      );
    }
    // As tall as its chips, scrolling only when they don't fit.
    return Align(
      alignment: Alignment.topCenter,
      child: HudGlass(
        tint: HudColors.chrome,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HudSpace.s20,
                HudSpace.s8,
                HudSpace.s4,
                HudSpace.s4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AuraText(
                      'EVENTS',
                      style: AuraTextStyles.labelSm,
                      color: AuraColors.textInverseSubtle,
                    ),
                  ),
                  HudIconButton(
                    icon: Icons.visibility_off_outlined,
                    semanticLabel: 'Hide events',
                    target: HudSize.target,
                    onPressed: () => onModeChanged(HudStepsMode.hidden),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  HudSpace.s12,
                  0,
                  HudSpace.s12,
                  HudSpace.s8,
                ),
                children: _eventRows(context, content, actions),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
