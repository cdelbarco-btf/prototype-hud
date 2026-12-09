import 'package:aura_ds/aura_ds.dart';
import 'package:flutter/material.dart';

import 'package:prototype_hud/prototype_hud.dart';
import 'last_update.g.dart';
import 'placeholder_screen.dart';

void main() => runApp(const LayoutTemplateApp());

/// Root of the HUD sandbox.
///
/// Mirrors the storybook's root shell so the framed screen inherits the same
/// theme and glass adapter it would render with inside the catalog. Without
/// [AuraTheme.light] every `Text` falls back to Flutter's debug yellow-underline
/// style, and without [AuraGlassProvider] any liquid-glass component asserts.
class LayoutTemplateApp extends StatelessWidget {
  /// Creates the app.
  const LayoutTemplateApp({super.key});

  static const String _title = 'Prototype HUD';

  @override
  Widget build(BuildContext context) => AuraGlassProvider.adaptive(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: _title,
      theme: AuraTheme.light(),
      home: Scaffold(
        body: PrototypeShell(
          title: _title,
          author: 'Christian Del Barco',
          lastUpdated: lastUpdate,
          content: _example,
          sources: const ['lib/placeholder_screen.dart'],
          // Versions are the designer's: here the current round and the
          // first one, which had no cancel flow yet.
          versions: [
            const HudVersion(
              'v2',
              'V2 · Dec',
              note: 'Adds the cancel flow and the reason line.',
            ),
            HudVersion(
              'v1',
              'V1 · Nov',
              note: 'First round: activation only.',
              content: _example.copyWith(
                round: 'Round 1',
                userFlows: [_example.userFlows.first],
                notFinal: [
                  for (final item in _example.notFinal)
                    if (item.flow != 'cancel') item,
                ],
              ),
            ),
          ],
          // The phone names the view and, past its first, the state, so a
          // change of either shows on the screen. An event that is not a
          // state (the push) shows there too, so Events can be seen working.
          screen: (context, p) => ValueListenableBuilder<HudFired?>(
            valueListenable: p.fired,
            builder: (context, fired, _) {
              var states = _example.statesOf(p.view);
              var state = states.where((st) => st.id == p.state).firstOrNull;
              var label = _example.view(p.view).label;
              var push = fired?.action.state == null ? fired?.action : null;
              return PlaceholderScreen(
                title: [
                  label,
                  if (state != null && state != states.first) state.label,
                  ?push?.label,
                  if (p.version == 'v1') 'V1',
                ].join(' · '),
              );
            },
          ),
        ),
      ),
    ),
  );
}

// The sandbox's example content, to judge the HUD on its own. A real
// prototype describes its own. It is generic on purpose (a card the member
// activates or cancels), but it reaches every part of the HUD: two user
// flows, wireframes in chapters, tabs, events, a story on the landing, a
// steps guide and open items per flow.

const HudFlow _inApp = HudFlow('In the app', 0);
const HudFlow _partner = HudFlow('Partner site', 1);

final List<HudState> _states = [
  HudState('normal', 'Normal', icon: AuraIcons.check),
  HudState('loading', 'Loading', icon: AuraIcons.refresh),
  HudState('offline', 'Offline', icon: AuraIcons.wifiOff),
  HudState('error', "Couldn't load", icon: AuraIcons.cloudOff),
  HudState('empty', 'Empty', icon: AuraIcons.minus),
];

final HudContent _example = HudContent(
  question: 'Does the member understand that this card was made for them?',
  round: 'Round 2',
  story:
      'A member gets a card picked for them.\n'
      'We want to know if they see why, before they decide.',
  views: [
    HudViewGroup('Screens', _inApp, [
      HudView(
        'home',
        'Home',
        note: 'Where the card first shows up.',
        actions: [
          HudAction(
            'push',
            'A push arrives',
            note: 'The card shows up as a notification first.',
            group: 'Notifications',
          ),
          HudAction(
            'offline',
            'Go offline',
            view: 'home',
            state: 'offline',
            group: 'Connection',
          ),
          HudAction(
            'online',
            'Back online',
            view: 'home',
            state: 'normal',
            group: 'Connection',
          ),
        ],
      ),
      HudView('detail', 'Detail', guide: _detailGuide),
      HudView('confirmation', 'Confirmation'),
    ]),
    const HudViewGroup('Sheets and modals', _inApp, [
      HudView('cancel', 'Cancel sheet'),
      HudView('meaning', 'What this means'),
    ]),
    const HudViewGroup('Outside the app', _partner, [
      HudView('partner', 'Partner form'),
    ]),
  ],
  journey: const [
    HudJourneyStep('home'),
    HudJourneyStep('detail'),
    HudJourneyStep('partner'),
    HudJourneyStep('confirmation'),
  ],
  userFlows: const [
    HudUserFlow(
      'activate',
      'Activate the card',
      note: 'From the first sight of the card to the partner form.',
      views: ['home', 'detail', 'partner', 'confirmation'],
      steps: true,
      journey: [
        HudJourneyStep('home', tab: 'Overview'),
        HudJourneyStep('detail', tab: 'Overview'),
        HudJourneyStep('partner', tab: 'Sign-up'),
        HudJourneyStep('confirmation', tab: 'Sign-up'),
      ],
      wireframes: [
        HudJourneyStep(
          'home',
          chapter: 'First sight',
          entry: 'Home',
          lead: '1',
        ),
        HudJourneyStep(
          'detail',
          chapter: 'First sight',
          entry: 'Detail',
          lead: '2',
        ),
        HudJourneyStep(
          'home',
          state: 'empty',
          chapter: 'Edge cases',
          entry: 'No card yet',
          lead: '3',
        ),
        HudJourneyStep(
          'detail',
          state: 'error',
          chapter: 'Edge cases',
          entry: "Couldn't load",
          lead: '4',
        ),
      ],
    ),
    HudUserFlow(
      'cancel',
      'Cancel the card',
      note: 'The member changes their mind.',
      views: ['detail', 'cancel', 'meaning', 'confirmation'],
      journey: [
        HudJourneyStep('detail'),
        HudJourneyStep('cancel'),
        HudJourneyStep('meaning'),
        HudJourneyStep('confirmation'),
      ],
    ),
  ],
  states: _states,
  notFinal: const [
    HudOpenItem('Prices', r'$199/mo is a placeholder', flow: 'activate'),
    HudOpenItem(
      'Partner form',
      'Fields to confirm with the partner',
      view: 'partner',
    ),
    HudOpenItem('Cancel copy', 'Draft until Content approves', flow: 'cancel'),
    HudOpenItem('Dates', 'Illustrative'),
  ],
);

/// The steps guide for Detail: one step per state, each with a description.
final HudGuide _detailGuide = HudGuide(
  title: 'Detail, state by state',
  detail: (context, state) => switch (state) {
    'normal' => const HudStepDetail(
      note: 'What the member sees when everything loads.',
    ),
    'loading' => const HudStepDetail(
      note: 'Skeletons while the card arrives.',
      hint: 'Keep it under a second.',
    ),
    'offline' => const HudStepDetail(
      tag: 'Edge case',
      note: 'The last card seen stays, with a banner.',
    ),
    'error' => const HudStepDetail(
      tag: 'Edge case',
      note: 'A retry, and nothing else.',
    ),
    _ => const HudStepDetail(note: 'No card picked for this member yet.'),
  },
);
