# prototype_hud

The HUD for Betterfly's design prototypes: everything around the phone on a prototype page. Since v1.0 it floats over the stage as glass: the header, the sidebar and its panel, the steps sidebar and the code viewer. **It is an internal design review tool, not part of Aura DS.** It takes only Aura's colors; spacing, type, sizes, motion and components are its own (the HUD design system).

Maintained by Christian Del Barco. What it is and why, in [GUIDE.md](GUIDE.md). The rules for working on it with Claude Code, in [CLAUDE.md](CLAUDE.md).

**Latest: v1.1.0** (Dec 9, 2026): version picker in the sidebar, and fixes. See [What changed](#what-changed).

## Install it in a prototype

Prototypes live in `aura_ds/ds/example`, on a `prototype/<slug>` branch. In `ds/example/pubspec.yaml`:

```yaml
dependencies:
  prototype_hud:
    git:
      url: https://github.com/cdelbarco-btf/prototype-hud.git
      ref: main

dependency_overrides:
  # The HUD asks for Aura from git; inside aura_ds, use the branch's own Aura.
  aura_ds:
    path: ../
```

Then:

```bash
flutter pub get
```

## Get updates

When the HUD changes, each prototype picks it up with:

```bash
flutter pub upgrade prototype_hud
```

`pubspec.lock` pins the exact version: your prototype does not change until you run that command. Then restart `flutter run` (or `tool/dev.sh`): a hot reload is not enough for a new package version.

**To stay on a version,** replace `ref: main` with a tag and run `flutter pub get`:

```yaml
  prototype_hud:
    git:
      url: https://github.com/cdelbarco-btf/prototype-hud.git
      ref: v1.1.0
```

Tags: `v1.0.0` (the first package, Oct 20, 2026) and `v1.1.0` (Dec 9, 2026, with everything since, including the Dec 4 redesign). Updates don't break the API: new fields are optional, so a prototype keeps compiling after `pub upgrade`.

## Use it

```dart
import 'package:prototype_hud/prototype_hud.dart';

PrototypeShell(
  title: 'GLP-1 v2',
  author: 'Your name',
  lastUpdated: lastUpdate,          // generated, see below
  content: content,                 // HudContent: the prototype as data
  sources: const ['lib/my_prototype.dart'], // for the code viewer
  versions: const [...],            // optional, see Versions
  screen: (context, p) => myScreen(p.view, p.state),
)
```

1. **Describe the prototype as data** with `HudContent`: the question (and an optional `story` for the landing), the views by flow (`HudViewGroup`, `HudView`), the journey (`HudJourneyStep`), the states (`HudState`) and what is not final (`HudOpenItem`). The HUD ships no content of its own.
2. **`screen`** builds the screen for `p.view` and `p.state` (and `p.version`, with versions). To navigate from the screen: `p.show('view', flow)`.
3. **Mark the pieces** of each screen with `HudComponent(name:, origin:, child:)` for the inspector, and declare the screen's file as an asset in `pubspec.yaml` for the code viewer.
4. **Stamp the date before every build.** Copy `tool/stamp_last_update.py` to your `ds/example/tool/` and run:

   ```bash
   python3 tool/stamp_last_update.py --out lib/<prototype>/last_update.g.dart lib/<prototype> lib/<entry>.dart
   ```

Links: `?version=<id>&flow=<id>&view=<id>&state=<id>&device=se|18-pro|18-pro-max`. A link without `view`, `state` or `flow` opens on the landing.

The `example/` folder is a full sandbox with generic demo content: two flows, wireframes, tabs, events, a steps guide and two versions. Read `example/lib/main.dart` as a reference.

## The sidebar

A floating glass sidebar picks what to look at; the panel of the picked item opens beside it. It has three modes: **full** (icons and names), **short** (icons) and **hidden** (one floating button). Collapse and Hide sit at the top; `[` switches full and short. The details are in [GUIDE.md](GUIDE.md).

| Item | What it shows |
|---|---|
| **Summary** | The landing page, in place of the phone: the question and story, *Open the prototype*, the user flows, what is still open, and the numbers. |
| **Wireframes** | Views to look at one by one, by chapter. Only when the flow has `wireframes`. |
| **Prototype** | Everything to move around and inspect: the flow pickers, tabs, the steps (with each step's states and open items), the views outside the journey, and Inspect mode. Renamed per prototype with `journeyLabel`. |
| **Events** | Buttons that fire something into the screen (a push, going offline). Only when the flow has events. |
| **Version** | The prototype's versions, at the foot. Only with two or more. |
| **Device** | The phone on the stage: SE, 18 Pro, 18 Pro Max. |
| **Settings** | The page's measurements. |

### Name the Prototype item

Call the *Prototype* item what your steps are, for example *Sessions*:

```dart
HudContent(
  journeyLabel: 'Sessions',          // shows as 'Prototype' when left out
  journeyTitle: 'Steps in order',
  ...
)
```

### Flows, in groups

A prototype with several tasks lists them as user flows. A dropdown above the steps picks one, and the landing shows one tile per flow. Give flows a `group` (a session, a module) and a second dropdown appears: first the group, then the flow inside it.

```dart
userFlows: [
  HudUserFlow('create', 'Create an item', group: 'Module 1',
      views: [...], journey: [...]),
  HudUserFlow('delete', 'Delete an item', group: 'Module 1',
      views: [...], journey: [...]),
],
```

`flow.inGroup('Module 1')` returns a copy of a flow in that group, and `content.copyWith(...)` builds new content from another prototype's, to reuse its flows as one group:

```dart
final content = otherContent.copyWith(
  journeyLabel: 'Modules',
  userFlows: [for (final f in otherContent.userFlows) f.inGroup('Module 1')],
);
```

### Entry points

When a flow can start in several places (a push, the home, a chat), tag its first steps with `entry`. Steps without `entry` are shared: they follow every entry point.

```dart
journey: [
  HudJourneyStep('home', state: 'invite', lead: '1a', entry: 'Home banner'),
  HudJourneyStep('push', state: 'arrives', lead: '1d', entry: 'Push'),
  HudJourneyStep('chat', state: 'want', lead: '2'),   // shared
  HudJourneyStep('chat', state: 'signed', lead: '6'), // shared
],
```

The *Prototype* panel then shows one collapsible card per entry point. Opening one shows its steps and then the shared ones, sends the phone to its first step and closes the previous card.

### Not final, where it belongs

```dart
notFinal: [
  HudOpenItem('Prices', 'Placeholder until Fran confirms'),           // Summary
  HudOpenItem('Home layout', 'Placeholder screen', view: 'home'),     // on that screen
  HudOpenItem('Copy', 'Draft', view: 'chat', state: 'signed'),        // on that state
],
```

Items with a `view` show on that step in the *Prototype* panel, with a ⚠ and their count. On the landing, *Still open* lists them all, grouped by user flow (`HudOpenItem(flow:)`, or the flow whose views hold the item's `view`); the rest go under *General*.

### Inspect mode

The pieces and their code stay hidden until **Inspect** is turned on, at the end of the *Prototype* panel. While it is off, the phone behaves like the app. With it on, the pieces are outlined on the phone, the tree and *By origin* appear, and clicking a piece (in the tree or on the phone) opens its code. Changing step or state, or turning Inspect off, closes the code viewer.

### Versions

Each designer defines the versions of their prototype. With two or more, a picker shows at the sidebar's foot, above the device, with an *Active* badge on the one on the phone:

```dart
PrototypeShell(
  versions: [
    const HudVersion('v2', 'V2 · Dec', note: 'Adds the cancel flow.'),
    HudVersion('v1', 'V1 · Nov', note: 'First round.', content: contentV1),
  ],
  screen: (context, p) => p.version == 'v1' ? oldScreen(p) : newScreen(p),
  ...
)
```

List the newest first: without `?version=` in the link, the HUD opens on the first. A version with its own `content` also swaps the steps, flows and landing.

### Events

For a live screen (a chat you just talk to), a view lists events the reviewer fires from the sidebar:

```dart
HudView('home', 'Home', actions: [
  HudAction('push', 'A push arrives', group: 'Notifications'),
  HudAction('offline', 'Go offline', state: 'offline', group: 'Connection'),
]),
```

The screen listens to `p.fired` (a `ValueListenable<HudFired?>`) and plays the event. An event with a `view` or `state` moves the phone there first.

### Steps sidebar

Opt-in: a sidebar on the other edge that walks the states of the view on the phone, with Back and Next. Give a view a `HudView(guide: HudGuide(...))`, or set `steps: true` on a flow (or on the content) for views with two states or more. `HudStepDetail` writes the description under the current step.

## Hot reload while you work

`tool/dev.sh` runs the prototype on a web server and reloads it every time you save a `.dart` file. It also stamps the header's date, and hot-restarts on its own when a change can't hot-reload. Copy it next to `stamp_last_update.py` in your `ds/example/tool/` and run it from `ds/example`:

```bash
zsh tool/dev.sh lib/<entry>.dart lib/<prototype>/last_update.g.dart lib/<prototype>
```

Open `http://localhost:8095` and reload the tab once after the first build. `PORT=8096` changes the port. `HUD=/path/to/prototype-hud` also watches a local clone of the HUD, for when you try HUD changes from a prototype (with a `pubspec_overrides.yaml` pointing at it).

## What changed

### v1.1.0 · Dec 9, 2026

- **Version picker** in the sidebar, above the device: `PrototypeShell(versions:)`, `HudVersion`, `HudPrototype.version`, `?version=`.
- **Fix:** the sidebar's highlight landed on an empty slot in flows without Wireframes or Events.
- **Fix:** the flow picker threw when it was unmounted before ever opening (leaving Settings, for one).
- The `example/` sandbox now shows every part of the HUD.

### Dec 4, 2026 (released in v1.1.0)

- **Floating glass:** the header shows only the logo, the prototype's name, the author and the date. The rail became a sidebar (full, short, hidden) with its panel beside it.
- **Summary is a landing page** in place of the phone. New in the content: `story`, `flowsTitle`.
- **Wireframes** (`wireframes`, `HudJourneyStep.chapter`), **tabs** (`HudJourneyStep.tab`), **Events** (`HudAction`) and the **steps sidebar** (`HudGuide`, `HudStepDetail`, `steps`).
- **Narrow windows:** the phone never drops below 340; the sidebar turns to icons and the steps fold first.
- **HUD design system:** only colors come from Aura.

### Nov 12, 2026

None of these break the API: prototypes keep compiling, and the new fields are optional.

- **The rail is now Summary, Navigator and Layout.** Journey, Views and Components merged into the Navigator. Not final went into Summary, and onto screens with `HudOpenItem(view:, state:)`. The side states rail is gone; states unfold inside the current step.
- **Only the chosen state is highlighted.** The current step is marked by its lime number alone, so what it unfolds no longer looks selected.
- **Flow pickers** sit right above the steps, without a card or a note under them, and without the *All views* option. Groups (`HudUserFlow.group`) add a second picker.
- **Entry points** (`HudJourneyStep.entry`) turn the steps into one collapsible card per entry point.
- **Inspect mode:** the component tree and code only show with Inspect on.
- **New in the API:** `HudContent.journeyLabel`, `HudContent.copyWith`, `HudContent.generalOpenItems` and `openItemsOn`, `HudContent.flowGroups`, `HudUserFlow.group` and `inGroup`, `HudJourneyStep.entry`, `HudOpenItem.view` and `state`.
- **Fixes:** the component tree no longer breaks the rail when the phone changes state (a piece not laid out yet sorted with a null). On a narrow window the header hides the wordmark below 600 px and the device picker shrinks, and the rail is never wider than the window, so nothing overflows.
- **`tool/dev.sh`** for hot reload on save.

## Try changes to the HUD

From the package's root, with hot reload on save (it watches the HUD's `lib/` and the example):

```bash
APP_DIR=example HUD=.. PORT=8097 zsh tool/dev.sh lib/main.dart lib/last_update.g.dart lib
```

Or, without the watcher: `cd example && flutter run -d chrome`.

To try it against your local Aura clone instead of the one from git, create `example/pubspec_overrides.yaml` (not committed):

```yaml
dependency_overrides:
  aura_ds:
    path: /path/to/your/aura_ds/ds
```

Before pushing: `flutter analyze lib` with no errors, and the example built with `flutter build web --profile --no-tree-shake-icons`. Build it against the Aura from git (without your `pubspec_overrides.yaml`), since that is what prototypes use: a newer local clone may have renamed members the HUD still uses for older prototypes (`AuraTagSize.compact`).
