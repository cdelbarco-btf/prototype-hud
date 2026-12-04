import 'package:aura_ds/aura_ds.dart';
import 'package:aura_ds/foundation/base/colors.dart' show AuraBaseColors;
import 'package:flutter/material.dart';

import 'ds/hud_glass.dart';
import 'ds/hud_tokens.dart';
import 'hud_content.dart';
import 'hud_motion.dart';

/// Summary, as the prototype's landing page: what it is, who made it, what
/// this round tests, how the journey goes and what is not final yet, with
/// a way into the prototype. It takes the stage in place of the phone.
///
/// Opens first, unless the link names a view. Everything it shows is the
/// prototype's own content; the HUD adds only the labels.
///
/// **HUD only, never inside the phone.**
class HudLanding extends StatelessWidget {
  /// Creates the landing.
  const HudLanding({
    required this.content,
    required this.title,
    required this.author,
    required this.lastUpdated,
    required this.onOpen,
    super.key,
  });

  /// What the prototype describes.
  final HudContent content;

  /// The prototype's name.
  final String title;

  /// Who made it.
  final String author;

  /// When it last changed.
  final String lastUpdated;

  /// Opens the prototype: at [step] of [userFlow] (the first step, and the
  /// first flow, when null).
  final void Function({HudJourneyStep? step, String? userFlow}) onOpen;

  @override
  Widget build(BuildContext context) {
    // The question first, as the hero, with one line of story and the
    // way in; then the flows, what is still open, and the numbers last
    // (Dec 4, 2026, Christian: few headers, little explaining).
    var sections = <Widget>[
      _intro(),
      _question(),
      if (content.userFlows.isNotEmpty) _flows() else _journey(),
      if (content.notFinal.isNotEmpty) _notFinal(),
      _facts(),
    ];
    return HudGlass(
      // The same dark as the header and the rails.
      tint: HudColors.chrome,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: box.maxWidth > 720 ? HudSpace.s32 * 2 : HudSpace.s32,
            vertical: HudSpace.s48,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _measure),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, w) in sections.indexed) ...[
                    if (i > 0) const SizedBox(height: HudSpace.s48),
                    _Rise(index: i, child: w),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The landing's reading width.
  static const double _measure = 760;

  int get _states => {
    for (final v in content.allViews)
      ...content.statesOf(v.id).map((s) => s.id),
  }.length;

  int get _steps => content.userFlows.isEmpty
      ? content.journey.length
      : content.userFlows.fold(0, (n, f) => n + f.journey.length);

  Widget _intro() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Only the date: the round reads as noise here (Dec 4, 2026).
      Text(
        'Updated $lastUpdated'.toUpperCase(),
        style: HudType.eyebrow.copyWith(color: HudColors.textMuted),
      ),
      const SizedBox(height: HudSpace.s16),
      Text(title, style: HudType.display.copyWith(color: HudColors.text)),
      const SizedBox(height: HudSpace.s12),
      Text(
        'By $author',
        style: HudType.control.copyWith(color: HudColors.textMuted),
      ),
      const SizedBox(height: HudSpace.s20),
      // A thin line in the accents the flows below carry.
      Container(
        width: HudSpace.s32 * 3,
        height: HudSpace.s4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(HudRadius.full),
          gradient: LinearGradient(colors: _accents),
        ),
      ),
    ],
  );

  /// Accents for the flows, one each in turn, from Aura's tokens; dark text
  /// sits on them. Only on small shapes, never on text.
  static const List<Color> _accents = [
    AuraColors.interactiveAccentOn,
    AuraColors.statusSuccessEmphasis,
    // statusInfoFill's value: older aura_ds branches lack that token.
    AuraBaseColors.teal400,
    AuraColors.statusWarningEmphasis,
  ];

  Widget _question() {
    var story = content.story;
    var body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          content.question,
          // With a story, an open question in lime italic, smaller than
          // the title; without, the lead as before.
          style: story != null
              ? HudType.question.copyWith(color: AuraColors.interactiveAccentOn)
              : HudType.lead.copyWith(color: HudColors.text),
        ),
        if (story != null) ...[
          const SizedBox(height: HudSpace.s12),
          Text(story, style: HudType.body.copyWith(color: HudColors.textMuted)),
        ],
        const SizedBox(height: HudSpace.s32),
        _OpenButton(onTap: () => onOpen()),
      ],
    );
    // A story-led page needs no header over its hero.
    return story != null
        ? body
        : _Section(title: 'What we’re testing', child: body);
  }

  /// The numbers, last and quiet.
  Widget _facts() => _Section(
    title: 'In numbers',
    child: Wrap(
      spacing: HudSpace.s24,
      runSpacing: HudSpace.s12,
      children: [
        _Fact(figure: content.allViews.length, label: 'Screens'),
        if (content.userFlows.isNotEmpty)
          _Fact(figure: content.userFlows.length, label: 'User flows'),
        _Fact(figure: _steps, label: 'Steps'),
        _Fact(figure: _states, label: 'States'),
        _Fact(figure: content.notFinal.length, label: 'Still open'),
      ],
    ),
  );

  Widget _journey() => _Section(
    title: content.journeyTitle,
    child: Column(
      children: [
        for (final (i, step) in content.journey.indexed)
          _StepTile(
            number: step.lead ?? '${i + 1}',
            title: content.view(step.view).label,
            detail: step.state == null
                ? null
                : content
                      .statesOf(step.view)
                      .where((s) => s.id == step.state)
                      .firstOrNull
                      ?.fullLabel,
            leavesTheApp: content.flowOf(step.view).order > 0,
            onTap: () => onOpen(step: step),
          ),
      ],
    ),
  );

  Widget _flows() => _Section(
    title: content.flowsTitle,
    child: Column(
      children: [
        for (final (i, flow) in content.userFlows.indexed)
          _StepTile(
            number: '${i + 1}',
            title: flow.label,
            detail: flow.group,
            note: flow.note,
            accent: _accents[i % _accents.length],
            onTap: () =>
                onOpen(step: flow.journey.firstOrNull, userFlow: flow.id),
          ),
      ],
    ),
  );

  /// What is still open, grouped by user flow in the order of the flows,
  /// each with its accent; items with no flow go last, under General.
  Widget _notFinal() {
    String? flowOf(HudOpenItem item) {
      if (item.flow != null) return item.flow;
      if (item.view == null) return null;
      return content.userFlows
          .where((f) => f.views.contains(item.view))
          .firstOrNull
          ?.id;
    }

    var groups = <(String, Color?, List<HudOpenItem>)>[
      for (final (i, flow) in content.userFlows.indexed)
        (
          flow.label,
          _accents[i % _accents.length],
          [
            for (final item in content.notFinal)
              if (flowOf(item) == flow.id) item,
          ],
        ),
    ];
    var known = {for (final f in content.userFlows) f.id};
    groups.add((
      'General',
      null,
      [
        for (final item in content.notFinal)
          if (!known.contains(flowOf(item))) item,
      ],
    ));
    groups = [
      for (final g in groups)
        if (g.$3.isNotEmpty) g,
    ];

    return _Section(
      title: 'Still open',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, (label, accent, items)) in groups.indexed) ...[
            if (i > 0) const SizedBox(height: HudSpace.s20),
            _OpenGroup(label: label, accent: accent, items: items),
          ],
        ],
      ),
    );
  }
}

/// One flow's open items: its name with its accent, then a title and one
/// line each.
class _OpenGroup extends StatelessWidget {
  const _OpenGroup({
    required this.label,
    required this.accent,
    required this.items,
  });

  final String label;
  final Color? accent;
  final List<HudOpenItem> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Container(
            width: HudSpace.s8,
            height: HudSpace.s8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent ?? HudColors.textMuted,
            ),
          ),
          const SizedBox(width: HudSpace.s8),
          Text(
            label,
            style: HudType.meta.copyWith(color: accent ?? HudColors.textMuted),
          ),
        ],
      ),
      for (final item in items)
        Padding(
          padding: const EdgeInsets.only(left: HudSpace.s16, top: HudSpace.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.what,
                style: HudType.control.copyWith(color: HudColors.text),
              ),
              const SizedBox(height: HudSpace.s2),
              Text(
                item.note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HudType.body.copyWith(color: HudColors.textMuted),
              ),
            ],
          ),
        ),
    ],
  );
}

/// A titled block of the landing.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title.toUpperCase(),
        style: HudType.eyebrow.copyWith(color: HudColors.textMuted),
      ),
      const SizedBox(height: HudSpace.s12),
      child,
    ],
  );
}

/// One number and what it counts.
class _Fact extends StatelessWidget {
  const _Fact({required this.figure, required this.label});

  final int figure;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Text('$figure', style: HudType.title.copyWith(color: HudColors.text)),
      const SizedBox(width: HudSpace.s8),
      Text(label, style: HudType.meta.copyWith(color: HudColors.textMuted)),
    ],
  );
}

/// A step of the journey, or a user flow: a row that opens the prototype
/// there.
class _StepTile extends StatefulWidget {
  const _StepTile({
    required this.number,
    required this.title,
    required this.onTap,
    this.detail,
    this.note,
    this.leavesTheApp = false,
    this.accent,
  });

  /// Its own colour, on the number's badge.
  final Color? accent;

  final String number;
  final String title;
  final String? detail;
  final String? note;
  final bool leavesTheApp;
  final VoidCallback onTap;

  @override
  State<_StepTile> createState() => _StepTileState();
}

class _StepTileState extends State<_StepTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: [
      'Open ${widget.title}',
      if (widget.detail != null) widget.detail!,
      if (widget.note != null) widget.note!,
    ].join(', '),
    excludeSemantics: true,
    onTap: widget.onTap,
    child: _tile(),
  );

  Widget _tile() => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: HudDuration.slow,
        curve: HudMotion.flow,
        margin: const EdgeInsets.only(bottom: HudSpace.s4),
        padding: const EdgeInsets.symmetric(
          horizontal: HudSpace.s12,
          vertical: HudSpace.s12,
        ),
        decoration: BoxDecoration(
          color: _hover ? HudColors.raised : HudColors.hover,
          borderRadius: BorderRadius.circular(HudRadius.item),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: HudSize.chip - HudSpace.s4,
              height: HudSize.chip - HudSpace.s4,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.accent ?? HudColors.raised,
                borderRadius: BorderRadius.circular(HudRadius.full),
              ),
              child: Text(
                widget.number,
                style: HudType.meta.copyWith(
                  color: widget.accent != null
                      ? AuraColors.textOnAccentBright
                      : HudColors.text,
                ),
              ),
            ),
            const SizedBox(width: HudSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: HudSpace.s4),
                  Text(
                    widget.title,
                    style: HudType.control.copyWith(color: HudColors.text),
                  ),
                  if (widget.detail != null || widget.leavesTheApp) ...[
                    const SizedBox(height: HudSpace.s8),
                    Text(
                      [
                        ?widget.detail,
                        if (widget.leavesTheApp) 'Leaves the app',
                      ].join(' · '),
                      style: HudType.meta.copyWith(color: HudColors.textMuted),
                    ),
                  ],
                  if (widget.note != null) ...[
                    const SizedBox(height: HudSpace.s8),
                    Text(
                      widget.note!,
                      style: HudType.body.copyWith(color: HudColors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: HudSpace.s8),
            AnimatedSlide(
              offset: _hover ? const Offset(0.2, 0) : Offset.zero,
              duration: HudDuration.slow,
              curve: HudMotion.wobble,
              child: Padding(
                padding: const EdgeInsets.only(top: HudSpace.s4),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: HudSize.icon,
                  color: _hover ? HudColors.text : HudColors.iconMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The way in: a light pill on the dark glass. Not lime, since lime marks
/// only what is active.
class _OpenButton extends StatefulWidget {
  const _OpenButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_OpenButton> createState() => _OpenButtonState();
}

class _OpenButtonState extends State<_OpenButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Open the prototype',
    excludeSemantics: true,
    onTap: widget.onTap,
    child: _button(),
  );

  Widget _button() => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.94 : 1,
        duration: HudDuration.slow,
        curve: HudMotion.wobble,
        child: Container(
          height: HudSize.target,
          padding: const EdgeInsets.symmetric(horizontal: HudSpace.s24),
          decoration: BoxDecoration(
            color: HudColors.text,
            borderRadius: BorderRadius.circular(HudRadius.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Open the prototype',
                style: HudType.control.copyWith(color: HudColors.chrome),
              ),
              const SizedBox(width: HudSpace.s8),
              AnimatedSlide(
                offset: _hover ? const Offset(0.25, 0) : Offset.zero,
                duration: HudDuration.slow,
                curve: HudMotion.wobble,
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: HudSize.icon,
                  color: HudColors.chrome,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A section rising into place, one after another.
class _Rise extends StatelessWidget {
  const _Rise({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: HudDuration.morph + HudDuration.fast * index,
    curve: Interval(
      (index * 0.12).clamp(0, 0.6).toDouble(),
      1,
      curve: HudMotion.flow,
    ),
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, HudSpace.s16 * (1 - t)),
        child: child,
      ),
    ),
    child: child,
  );
}
