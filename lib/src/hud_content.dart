import 'package:flutter/widgets.dart';

import 'hud_prototype.dart';

/// What a prototype puts in the HUD: the question, its views, the order the
/// member meets them, the states each view can be put in, and what is not
/// final. The HUD draws it; the prototype only describes it.
///
/// Product text, so English (en-US).
///
/// **Local to the HUD, not part of Aura DS.**
@immutable
class HudContent {
  /// Describes a prototype for the HUD.
  const HudContent({
    required this.question,
    required this.views,
    this.round,
    this.journey = const [],
    this.journeyLabel = 'Navigator',
    this.journeyTitle = 'Screens in order',
    this.journeyIsProgress = true,
    this.states = const [],
    this.notFinal = const [],
    this.userFlows = const [],
    this.actions = const [],
    this.wireframes = const [],
    this.story,
    this.flowsTitle = 'User flows',
    this.steps = false,
  });

  /// Whether views with two states or more get the steps sidebar, when no
  /// user flow is picked (a picked one decides with its own). Off by default:
  /// the rail's Navigator unfolds the states, as before. A view with a
  /// [HudView.guide] always gets it. See [hasSteps].
  final bool steps;

  /// A line or two that set the scene, muted under the question on
  /// Summary's landing (a newline breaks them). With it, the question leads
  /// the page as its hero.
  final String? story;

  /// The landing's title over the user flows, such as "The channels".
  final String flowsTitle;

  /// The wireframes: views and states to look at one by one, outside the
  /// journey, such as every case of a feature. The Wireframes category
  /// lists them, one collapsible card per [HudJourneyStep.entry], under a
  /// caption per [HudJourneyStep.chapter]. Empty shows the empty state. A
  /// user flow can list its own ([HudUserFlow.wireframes]).
  final List<HudJourneyStep> wireframes;

  /// Events the reviewer can fire from the rail on any view (see
  /// [HudAction]). A view's own come first ([HudView.actions]).
  final List<HudAction> actions;

  /// What this round is testing.
  final String question;

  /// Which round, shown beside the question: "Round 2".
  final String? round;

  /// Every view the phone can show, in a group per kind.
  final List<HudViewGroup> views;

  /// The views in the order the member meets them. Empty hides nothing:
  /// the Journey category then says there is no order to walk.
  final List<HudJourneyStep> journey;

  /// The Navigator category's name in the rail, for a prototype whose
  /// steps are better named for what they are, such as "Sessions".
  /// Defaults to "Navigator".
  final String journeyLabel;

  /// The Journey card's title.
  final String journeyTitle;

  /// Whether the journey is a progression, so steps before the current one
  /// show as walked. A ladder or a set of alternatives is not.
  final bool journeyIsProgress;

  /// The states a view can be put in, unless the view lists its own.
  final List<HudState> states;

  /// What is mock or undecided.
  final List<HudOpenItem> notFinal;

  /// The tasks the prototype holds, such as Create a goal and Change a goal,
  /// to review one at a time. Empty shows every view and [journey], as
  /// before. See [HudUserFlow].
  final List<HudUserFlow> userFlows;

  /// The groups the user flows fall in, in the order they first come.
  List<String> get flowGroups => [
    ...{
      for (final f in userFlows)
        if (f.group != null) f.group!,
    },
  ];

  /// This content with some parts swapped, for a prototype that builds on
  /// another's.
  HudContent copyWith({
    String? question,
    String? round,
    List<HudViewGroup>? views,
    List<HudJourneyStep>? journey,
    String? journeyLabel,
    String? journeyTitle,
    List<HudState>? states,
    List<HudOpenItem>? notFinal,
    List<HudUserFlow>? userFlows,
    List<HudAction>? actions,
    List<HudJourneyStep>? wireframes,
    String? story,
    String? flowsTitle,
    bool? steps,
  }) => HudContent(
    question: question ?? this.question,
    round: round ?? this.round,
    views: views ?? this.views,
    journey: journey ?? this.journey,
    journeyLabel: journeyLabel ?? this.journeyLabel,
    journeyTitle: journeyTitle ?? this.journeyTitle,
    journeyIsProgress: journeyIsProgress,
    states: states ?? this.states,
    notFinal: notFinal ?? this.notFinal,
    userFlows: userFlows ?? this.userFlows,
    actions: actions ?? this.actions,
    wireframes: wireframes ?? this.wireframes,
    story: story ?? this.story,
    flowsTitle: flowsTitle ?? this.flowsTitle,
    steps: steps ?? this.steps,
  );

  /// The events the rail offers on [view]: its own, then the content's.
  List<HudAction> actionsOn(String view) => [
    ...?this.view(view).actions,
    ...actions,
  ];

  /// Whether the rail offers Wireframes: the content or a user flow lists
  /// some.
  bool get hasWireframes =>
      wireframes.isNotEmpty || userFlows.any((f) => f.wireframes.isNotEmpty);

  /// Whether any view, or the content, has events (they show in the
  /// sidebar opposite the rail, [HudEventsPanel]).
  bool get hasActions =>
      actions.isNotEmpty || allViews.any((v) => v.actions?.isNotEmpty ?? false);

  /// The open items that belong to no screen: Summary lists them.
  List<HudOpenItem> get generalOpenItems =>
      notFinal.where((o) => o.view == null).toList();

  /// The open items that sit on [view]: the Navigator shows them in its row.
  List<HudOpenItem> openItemsOn(String view) =>
      notFinal.where((o) => o.view == view).toList();

  /// The user flow with [id], or null for all views.
  HudUserFlow? userFlow(String? id) =>
      userFlows.where((f) => f.id == id).firstOrNull;

  /// The view groups [flow] uses, each with only its views; groups left
  /// empty are dropped. Null gives every group.
  List<HudViewGroup> viewsIn(HudUserFlow? flow) => flow == null
      ? views
      : [
          for (final g in views)
            if (g.views.any((v) => flow.views.contains(v.id)))
              HudViewGroup(g.title, g.flow, [
                for (final v in g.views)
                  if (flow.views.contains(v.id)) v,
              ]),
        ];

  /// The journey for [flow], or the content's own for all views.
  List<HudJourneyStep> journeyOf(HudUserFlow? flow) => flow?.journey ?? journey;

  /// The wireframes for [flow]: its own when it lists any, else the
  /// content's.
  List<HudJourneyStep> wireframesOf(HudUserFlow? flow) =>
      flow != null && flow.wireframes.isNotEmpty ? flow.wireframes : wireframes;

  /// Every view, flat.
  List<HudView> get allViews => [for (final g in views) ...g.views];

  /// The view with [id].
  HudView view(String id) => allViews.firstWhere((v) => v.id == id);

  /// The flow [view] lives in.
  HudFlow flowOf(String view) =>
      views.firstWhere((g) => g.views.any((v) => v.id == view)).flow;

  /// The states [view] can be put in.
  List<HudState> statesOf(String view) => this.view(view).states ?? states;

  /// Whether [view] gets the steps sidebar, on the edge opposite the rail.
  /// Opt-in: a view with a [HudView.guide], or one with two states or more
  /// when [flow] (the user flow picked) or, without it, the content sets
  /// `steps: true`. Never on a page view (a gallery fills the stage)
  /// unless it brings its own guide.
  bool hasSteps(String view, {String? flow}) {
    var v = this.view(view);
    // A guide is an explicit opt-in, page view or not.
    if (v.guide != null) return true;
    if (v.page) return false;
    return stepsOn(flow) && statesOf(view).length > 1;
  }

  /// Whether [flow] (or, with no flow picked, the content) opted into the
  /// steps sidebar. Then the rail keeps its rows bare on every view.
  bool stepsOn(String? flow) => userFlow(flow)?.steps ?? steps;
}

/// A kind of view, all living in one flow: "Screens", "Sheets and modals",
/// "Outside the app".
@immutable
class HudViewGroup {
  /// Creates the group.
  const HudViewGroup(this.title, this.flow, this.views);

  /// The card's title.
  final String title;

  /// Where these views live. Moving to another flow swaps the phone.
  final HudFlow flow;

  /// The views.
  final List<HudView> views;
}

/// A view the phone can show.
@immutable
class HudView {
  /// Creates the view.
  const HudView(
    this.id,
    this.label, {
    this.note,
    this.states,
    this.page = false,
    this.actions,
    this.guide,
  });

  /// How the steps sidebar on the right walks this view's states: its
  /// title, controls on top and each step's description. Without one, a
  /// view with two states or more still gets the sidebar, titled with its
  /// label and described with each state's note.
  final HudGuide? guide;

  /// Stable id, used in links and by the prototype's screen builder.
  final String id;

  /// How the HUD names it.
  final String label;

  /// One line on what it is, shown when it is the one on the phone.
  final String? note;

  /// The states this view can be put in, when they differ from the
  /// prototype's default set.
  final List<HudState>? states;

  /// A page, not a phone screen: the stage drops the device and the view
  /// fills it edge to edge, like a landing page (a gallery, a catalog).
  /// The device picker has nothing to change while it is on.
  final bool page;

  /// Events the reviewer fires from the rail while this view is on the
  /// phone: a push arrives, the member goes offline (see [HudAction]).
  final List<HudAction>? actions;
}

/// How the steps sidebar on the right presents a view (see
/// [HudView.guide]): the journey's [title], [header] controls above the
/// steps (a platform switch), and the [detail] under the current step.
@immutable
class HudGuide {
  /// Creates the guide.
  const HudGuide({this.title, this.header, this.detail, this.compact});

  /// The journey's title, such as "Alex's week with the phone locked".
  /// Defaults to the view's label.
  final String? title;

  /// Controls above the steps, drawn on the HUD's glass.
  final WidgetBuilder? header;

  /// The same controls for the folded sidebar: a column one target
  /// ([HudSize.target], 48) wide, such as an icon button that switches the
  /// platform. Without it, the folded sidebar keeps only Back and Next.
  final WidgetBuilder? compact;

  /// The description under the current step, for [state]. Null falls back
  /// to the state's note. Use [HudStepDetail] to keep the HUD's look.
  final Widget? Function(BuildContext context, String state)? detail;
}

/// An event the reviewer fires from the rail's Events category, such as
/// *Lab results arrive* or *Go offline*. The HUD only delivers it: the
/// screen on the phone listens to [HudPrototype.fired] and plays it.
@immutable
class HudAction {
  /// Creates the event.
  const HudAction(
    this.id,
    this.label, {
    this.note,
    this.group,
    this.icon,
    this.view,
    this.state,
  });

  /// Stable id: what the screen switches on.
  final String id;

  /// The button's words, in sentence case: "Lab results arrive".
  final String label;

  /// One line on what it does, under the buttons of its group.
  final String? note;

  /// The card it sits in ("Health", "Connection"); events without a group
  /// go in one card titled *Events*.
  final String? group;

  /// A leading glyph.
  final IconData? icon;

  /// When set, the phone moves to this view (and [state]) before the event
  /// fires, for an event that lives on another screen.
  final String? view;
  final String? state;
}

/// A task the member does, such as Create a goal: the views it uses and
/// the order they come in. Not a [HudFlow], which is where a view lives
/// (the app, a partner site): a user flow can cross several of those.
///
/// When a prototype has user flows, Views opens with a dropdown to pick
/// one, its cards list only that flow's views, and Journey walks its
/// journey. `?flow=<id>` opens on it.
@immutable
class HudUserFlow {
  /// Creates the user flow.
  const HudUserFlow(
    this.id,
    this.label, {
    required this.views,
    required this.journey,
    this.note,
    this.journeyTitle = 'Screens in order',
    this.journeyIsProgress = true,
    this.group,
    this.wireframes = const [],
    this.steps = false,
  });

  /// Whether its views with two states or more get the steps sidebar (see
  /// [HudContent.hasSteps]). Off: the rail unfolds their states.
  final bool steps;

  /// Stable id, used in links.
  final String id;

  /// The group it belongs to, such as a coaching session. With groups, the
  /// Navigator shows two pickers: the group, then the flow inside it.
  final String? group;

  /// This flow, in [group].
  HudUserFlow inGroup(String group) => HudUserFlow(
    id,
    label,
    views: views,
    journey: journey,
    note: note,
    journeyTitle: journeyTitle,
    journeyIsProgress: journeyIsProgress,
    group: group,
    wireframes: wireframes,
    steps: steps,
  );

  /// How the dropdown names it.
  final String label;

  /// One line on what it covers. Kept as the flow's description in the
  /// content; the Navigator no longer shows it (Nov 12, 2026).
  final String? note;

  /// The ids of the views it uses.
  final List<String> views;

  /// Its steps, in order.
  final List<HudJourneyStep> journey;

  /// The Journey card's title while it is picked.
  final String journeyTitle;

  /// Whether its journey is a progression (see [HudContent]).
  final bool journeyIsProgress;

  /// Its wireframes, shown in the Wireframes category while it is picked
  /// (see [HudContent.wireframes]). Its views should list them.
  final List<HudJourneyStep> wireframes;
}

/// A step of the journey, pointing at a view and, optionally, a state of
/// it, so one view can be several steps.
@immutable
class HudJourneyStep {
  /// Creates the step.
  const HudJourneyStep(
    this.view, {
    this.state,
    this.lead,
    this.dividerAfter,
    this.entry,
    this.chapter,
    this.tab,
  });

  /// The view it opens.
  final String view;

  /// The state it puts the view in. A step with a state is current only
  /// while the phone shows that state.
  final String? state;

  /// What its badge shows. Defaults to its place in the journey.
  final String? lead;

  /// A line drawn after this step, where the journey changes meaning.
  final String? dividerAfter;

  /// The entry point this step belongs to, such as "Push" or "Home
  /// banner". Steps without one are shared: they follow every entry point.
  /// With entry points, the Navigator shows one collapsible card per entry
  /// point instead of one list.
  final String? entry;

  /// The chapter its entry point falls in, such as "Week 1". In
  /// Wireframes, a caption heads each chapter's cards, in the order they
  /// first come. The Navigator ignores it.
  final String? chapter;

  /// The tab it sits under, such as "Overview" or "Gallery". When a
  /// journey's steps name two tabs or more, the Navigator shows them as
  /// tabs under the flow picker and lists only the open tab's steps (steps
  /// without one show under every tab). The open tab follows the phone.
  final String? tab;

  /// This step with another badge, for numbering inside a tab.
  HudJourneyStep withLead(String lead) => HudJourneyStep(
    view,
    state: state,
    lead: lead,
    dividerAfter: dividerAfter,
    entry: entry,
    chapter: chapter,
    tab: tab,
  );
}

/// A state a view can be put in.
@immutable
class HudState {
  /// Creates the state.
  const HudState(this.id, this.label, {this.icon, this.note, this.group});

  /// Stable id, used in links and by the screen builder.
  final String id;

  /// How the HUD names it.
  final String label;

  /// Its icon in the list, if any.
  final IconData? icon;

  /// One line on what it is.
  final String? note;

  /// The set it belongs to, such as Today or Proposal. The states rail
  /// shows each set under its own heading, in the order they first come;
  /// a view with none shows one plain list.
  final String? group;

  /// The label with its set in front, for where it stands alone.
  String get fullLabel => group == null ? label : '$group · $label';
}

/// Something on screen that is mock or undecided.
@immutable
class HudOpenItem {
  /// Creates the item.
  const HudOpenItem(this.what, this.note, {this.view, this.state, this.flow});

  /// What it is.
  final String what;

  /// Why it is not final, and whose call it is.
  final String note;

  /// The view it sits on. With it, the item shows in that view's row in the
  /// Navigator; without it, in Summary.
  final String? view;

  /// The state of [view] it sits on, when it is only true there.
  final String? state;

  /// The user flow it belongs to, by id. Summary groups the items by flow,
  /// in the order of the flows; without it, the flow whose views hold
  /// [view]; without either, under General, last.
  final String? flow;
}

/// A version of the prototype, defined by its designer, such as
/// *V2 · Dec*. The reviewer picks one at the sidebar's foot; the screen
/// reads it in [HudPrototype.version]. See *Versions* in GUIDE.md.
class HudVersion {
  /// Creates the version.
  const HudVersion(this.id, this.label, {this.note, this.content});

  /// Stable id, used in links: `?version=v1`.
  final String id;

  /// How the picker names it: "V2 · Dec".
  final String label;

  /// One line under the label in the picker: what changed.
  final String? note;

  /// This version's own content (steps, states, flows, landing), when it
  /// differs from the shell's. Null shares the shell's content.
  final HudContent? content;
}
