# Prototype HUD · guide

## In short
The HUD is everything around the phone on a prototype page: the header, the sidebar and its panel, the steps sidebar, the code viewer and the stage. **Every prototype uses the same one**, with the same categories in the same order, so whoever reviews always knows where to look. The code is this package; how to install and update it is in the README.

**The HUD is an internal design tool for reviews, not part of Aura DS** (Christian, Oct 8, 2026). It is built with Aura tokens, but its pieces are local and are not promoted to the DS.

## Anatomy

Since v1.0 (Dec 4, 2026) everything around the phone floats over the stage as glass: the header across the top, the sidebar and its panel on one side, the steps sidebar on the other. The stage fills the page behind them, and the phone centers in what they leave.

```
┌───────────────────────────────────────────────────────────────────────────┐
│  ╭─────────────────────────────────────────────────────────────────────╮  │
│  │ Betterfly │ Project name               Author   Updated Dec 2026    │  │ header (glass, 56)
│  ╰▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔ accent line (brand gradient) ▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔╯  │
│  ╭────────╮╭──────────╮                                 ╭──────────╮     │
│  │ «   ⊘  ││ PANEL    │                                 │ STEPS OR │     │
│  │ Summary││ (the     │             STAGE               │ EVENTS   │     │
│  │ Wirefr.││  picked  │         (the phone, 1:1)        │ (opt-in) │     │
│  │ Protot.││ category)│                                 │          │     │
│  │        ││          │                                 │          │     │
│  │ Device ││          │                                 │ Back Next│     │
│  │Settings││          │                                 │          │     │
│  ╰────────╯╰──────────╯                                 ╰──────────╯     │
└───────────────────────────────────────────────────────────────────────────┘
  sidebar     panel                                       steps
  208 / 56    288                                         288 / 48
```

- **Margins:** 12 from the top and between floating pieces; 24 from the sides (`LayoutSpec.headerPadH`).
- **Glass:** every floating piece is `HudGlass`, radius 20 (`HudRadius.panel`); items inside are 12 (`HudRadius.item`).
- **Summary** is not a panel: it is a landing page that takes the stage in place of the phone. See *Summary landing*.

**Page views** (`HudView(page: true)`, Nov 24, 2026, Christian): a view that is a page, not a phone screen, such as a gallery or catalog of every card. The stage drops the device and the view fills it edge to edge, like a landing page. Everything else (sidebar, links, states) works the same.

### Text
Single-line text is set at 100% line height; **any text that can wrap** (the question, notes, *Still open*, empty states) uses paragraph rhythm (140%). At 100% a paragraph looks cramped (Oct 13, 2026). No text under 12.
- **The new chrome** (header, sidebar, steps sidebar, landing) uses the HUD's type: `HudType.control` and `HudType.meta` for a line, `HudType.body` for prose.
- **The panel's contents** (`hud_rail.dart`: cards, rows, notes) still use Aura's styles: `labelSm` and `labelMd` for a line, `paragraphSmall` or `labelSm` with `lineHeight140` for prose. Moving them to `HudType` is pending; until then, keep a panel's text on Aura's styles so sizes don't drift within one panel.

### Header
Glass (`HudGlass(tint: HudColors.chrome)`), 56 high, floating 12 from the top and 24 from the sides. **Only four things, about the prototype** (Christian, Nov 26, 2026):
- **Left:** the Betterfly logo (tinted with `text`), a separator and the prototype's name (`HudType.title`).
- **Right:** the designer's or PM's name (`HudType.author`) and `Updated <Mon Year>` as muted text (`HudType.meta`), never a chip: chips are things you press, information is text.
- **Bottom edge:** a 2 px line in `AuraGradients.special`, inside the glass.
- **No controls.** The rail toggle (☰/✕) and the device picker left the header on Nov 26, 2026: the sidebar folds itself, and the device picker sits at the sidebar's foot.
- **Narrow windows:** the date goes first (below 900), then the logo and its separator (below 600). The name and the author stay; the name ends in an ellipsis.

### Sidebar and panel
Replaced the rail (icon bar 48 + panel 272) on Dec 4, 2026. The sidebar picks the category; the panel beside it shows only that category. See also *HUD design system › Sidebar*.

**Modes** (`HudSidebarMode`), one shape that morphs between them on `wobble`:
- **Full** (208): icons with their names.
- **Short** (56): icons only; each item names itself in a `HudTooltip`.
- **Hidden:** the whole column gathers into one 40 floating button at the same corner, which brings back the last mode.

At the top, **Collapse/Expand** and **Hide** side by side (stacked when short); `[` switches full and short, and brings a hidden sidebar back.

| Icon | Category | What it shows |
|---|---|---|
| `info` | **Summary** | The landing page, on the stage. No badge |
| `space_dashboard` | **Wireframes** | Only when the flow under review has wireframes. See *Wireframes* |
| `touch_app` | **Prototype** (the Navigator) | Flow picker, tabs, steps, states and Inspect. See *Navigator*. Renamed per prototype with `HudContent.journeyLabel` |
| `layers`, at the foot | **Version** | Only with two versions or more: the version picker. See *Versions* |
| `smartphone`, at the foot | **Device** | The device picker, opening beside the sidebar |
| `tune`, at the foot | **Settings** | The page's layout controls, and *Current spec* with the code to copy |

The selected item carries one highlight that travels between items as a drop (`HudLiquidDrop`), and its icon turns lime. Tapping the open category again closes the panel. **The highlight sits by the item's place in the visible list,** since Wireframes comes and goes with the flow (fixed Dec 7, 2026: it used the enum's index and landed on an empty slot in flows without them).

**Layers:** the sidebar and the header on `HudColors.chrome`; the panel on `HudColors.panel` (layer 2, lighter); what is selected inside a card on layer 3.

**Cards** carry an uppercase eyebrow title with their data on the right: a count, "1 of 4" or "Round 2".

**Spacing, on an 8 grid:**
- **Panel:** 20 around and 20 below its title.
- **Cards:** 12 between them, with 8 of inner margin.
- **Inside a card,** everything starts 16 from the edge: the title, the text and the row labels share the same left edge. In row cards, rows reach 8 from the edge and carry their own 8.
- **Rows:** 2 between them, so the drop never touches its neighbor.
- **Concentric radii:** card 20 minus 8 of margin gives rows and drop 12.

### Navigator
One panel that reads top to bottom: flow, step, state, piece.

- **Flow:** with user flows, a bare dropdown sits right above the steps card, not in a card of its own, since it drives that card. When flows carry a `group` (`HudUserFlow.group`, or `inGroup`), a first dropdown picks the group (for example a session or a module) and the second one the flow inside it. `HudContent.copyWith` lets a prototype build its content on another's. No note under the dropdowns. The flow dropdown lists only the flows; *All views* was dropped on Nov 12, 2026 (Christian), since a prototype is reviewed one flow at a time.
- **Steps:** the journey, in order, in a card titled with `journeyTitle`. No drop on the steps: the current step is marked by its number in lime, so the drop never makes what it unfolds look chosen. The current step has its number in lime, walked steps a ✓, and *Leaves the app* under the ones outside the app. Views that are not in the journey follow in an *Other views* card (or *Views*, when there is no journey), so every view is still one tap away. Tapping a row takes the phone there.
- **Entry points:** when the journey's steps name an `entry` (`HudJourneyStep(entry:)`, such as *Home banner* or *Push*), the steps card becomes one collapsible card per entry point (Nov 12, 2026, Christian). Collapsed, it shows the entry's name and how many steps it walks; open, its own steps and then the shared ones (steps with no `entry`). One is open at a time: opening another sends the phone to its first step and closes the last. Walking the shared steps keeps the entry that led there open.
- **No repeats with the steps sidebar (Dec 10, 2026, Christian):** when the journey is one view whose steps sidebar shows, the steps card is not listed (unless other views are listed and the phone is on one of them, so there is a way back). An entry point card whose steps all sit on one view with a steps sidebar is a single row, with no list to unfold.
- **States, in the step:** when the view has no steps sidebar (see *Steps sidebar*), the current row unfolds in place with its note, its states (grouped by `group`; the chosen one is the only thing raised to layer 3, with the lime ✓) and its open items. A step that names a state does not list states: it already is one. A row with open items shows ⚠ and the count on the right.
- **Pieces, in Inspect mode:** a card with an *Inspect* switch. Off (the default), it only offers the switch and the phone behaves like the app. On, the card becomes *Components · <screen>*: the outlines show on the phone, pieces can be clicked there, and the *Structure* tree and *By origin* appear, as in *Inspector and code viewer*. Picking a piece opens the code viewer. Moving the phone to another step or state, or turning Inspect off, closes the viewer; so does leaving the Navigator.

`HudOpenItem` takes an optional `view` (and `state`) to sit on a screen; without it, the item goes to Summary.

### Events
Added Dec 3, 2026 (Christian), for prototypes that are one live screen rather than a list of steps, such as a chat you just talk to. The reviewer makes things happen around it: a push arrives, the member goes offline, a new day starts. Moved out of the rail on Dec 10, 2026 (Christian): they live in the sidebar on the other edge, the same place as the steps, so the panel never repeats what that sidebar shows.

- **Optional.** A view lists its events in `HudView(actions: [...])`; events for every view go in `HudContent.actions`.
- **Where they show:** a view with events and no steps sidebar gets the *Events sidebar* (`HudEventsPanel`) on the steps' edge: the title EVENTS with a hide button, and the events as chips. A view with both shows its events under its steps, in the steps sidebar. A view with none shows nothing. Hidden, it folds to the same handle as the steps (*Show events*, `bolt`), and the mode is shared with the steps sidebar.
- **An event is data:** `HudAction(id, label, {note, group, icon, view, state})`. The chips sit under one caption per `group`, in the order each group first comes; with no groups there is no caption. **Options only:** `note` stays in the data, but the sidebar does not show it.
- **The HUD only delivers it.** Tapping a chip calls `HudPrototype.fire(action)` through `hudFireAction`; the screen on the phone listens to `HudPrototype.fired`, a `ValueListenable<HudFired?>` with the action and a serial (the same event fired twice is heard twice), and plays it. Listening does not rebuild the shell.
- **An event on another screen** names its `view` (and `state`): the phone moves there first (keeping the state when that screen has it, else its first), and the event fires after the frame that mounts the new screen (`addPostFrameCallback`), so the screen that listens is there to hear it. An event on the screen already showing fires at once.
- **Chips:** they rise to layer 3 (`HudChip(onCard: true)`) and each answers taps in a 48 band (`target: true`); rows of chips sit 16 apart. The sidebar is as tall as its chips and scrolls only when they don't fit.

In the code: `HudAction` in `hud_content.dart`, `HudFired` and `fire` in `hud_prototype.dart`, `HudEventsPanel`, `hudFireAction` and the events under the steps in `hud_steps.dart`, and when each sidebar shows in `prototype_shell.dart`. First used in Health Coach Channels (*Buddy · Live chat*).

### States rail (retired Nov 12, 2026)
Replaced by the states unfolding in the Navigator's current row. What follows is the history.

Since Oct 19, 2026, **States is no longer a category** (Christian): picking the screen and its state is one decision, and jumping between two categories split it in two. A first attempt nested the states under their view inside Views, and the notes made everything warp.

Now, while the rail is on **Views** and the phone's view has states, **a secondary 280 rail opens next to the rail**, between the rail and the stage:
- At the top: `STATES · N`, the view's name (`h3`) and its note.
- Below: **each state is a card** with its title (`labelMdStrong`) and its note, always visible. The selected one has the `interactiveAccentOn` border and the ✓; on hover it lightens to `surfaceInverseL3`.
- Background `surfaceInverse`, one step darker than the rail, with a border on the right.
- It opens and folds like the code viewer (width on `flow`, content comes in when there is room) and the cards come in as a cascade. Leaving Views, or on a view without states, it closes and the stage gets its width back.
- In Summary, the *State* row goes to Views.
- **Groups (Oct 19, 2026):** a `HudState` can carry a `group` (for example *Today* and *Proposal*). The rail shows each group under its `labelSm` header with its count, in the order each group first appears, so what exists today and what is proposed never mix. With a group, the state's name does not repeat the prefix; where it appears alone, as in Summary, `fullLabel` is used (*Today · As it is*). A view without groups reads as a plain list.

In the code: `HudStatesRail` in `lib/src/hud_rail.dart`, the `browsingViews` flag in `HudPrototype` and the slot in `prototype_shell.dart`. First tried in the AI Health Coach prototype.

### User flows
Added Nov 5, 2026 (Christian), for prototypes that hold several flows of one product, such as *Create a goal* and *Change a goal*. Reviewing one at a time keeps Views and Journey short.

- **Optional.** A prototype declares them in `HudContent.userFlows` (`HudUserFlow`). Without them the HUD looks as it did.
- **A user flow is not a `HudFlow`.** A `HudFlow` is where a screen lives (the app, a partner site) and swaps the phone. A user flow is a task the member does, and it can cross several `HudFlow`s.
- **Each user flow has:**
  - an id (used in links: `?flow=create`; `?flow=all` shows every view). Without `flow` in the link the HUD opens on the first user flow, at its first step;
  - a label and an optional note;
  - the views it uses;
  - its own journey, with its title.
- **Navigator:** a dropdown above the steps, the same look and motion as the device picker but as wide as the panel. No note under it (dropped Nov 12, 2026: it took room and added little). The cards below only list the flow's views (an empty card is hidden). There is no *All views* option since Nov 12, 2026.
- **Picking a flow** sends the phone to its first step.
- **Journey** shows the picked flow's journey.
- **Summary** adds a *Flow* row that goes to Views.
- **Journey steps can name a state** (`HudJourneyStep(view, state:)`), so one view can be several steps (the chat at each question). A step with a state is current only when the phone is in that state; tapping it puts the phone there. It reads as the state's name, with the view's name under it.

### Inspector and code viewer
**Inspector**, in Components:
- A *Show on the phone* switch draws the outline of each marked piece over the phone, in its depth's color, like VS Code's bracket rainbow. Each name is labeled once.
- **Structure** is the screen's real tree:
  - It builds itself by reading what is on the phone.
  - Each piece sits under its parent, with indent guides in the same color and its origin on the right.
  - Repeated pieces are grouped (*List item ×12*).
- **By origin** counts the pieces of each origin, with the four categories of the *Design Handoff Guide*: *Aura*, *Aura, modified*, *New, goes to Aura*, *Local*.

**Picking a piece:**
- Pick it by tapping its row in the tree or, **only with Components open**, by clicking it on the phone.
- Hovering the phone highlights the piece underneath before the click.
- A click always picks the innermost piece.
- While picking, the screen's buttons don't react, but scrolling still works.

**Code viewer.** Picking a piece opens a 400 dark gray panel beside the sidebar's panel:
- **Header:** the piece's name, its origin, the file and the line.
- **Code:** the real one, read from the prototype's file. With line numbers, JetBrains Mono, and selectable.
- **Colors:**
  - Brackets in the same rainbow by level.
  - Aura components and tokens in bold teal.
  - Parameters in light blue.
  - Strings in peach.
  - Inspector marks, dimmed.
- **It closes** with its ✕, by tapping the piece again or by changing category.

**Marking pieces.** For the inspector to see them, each piece of the screen is wrapped by hand in `HudComponent(name:, origin:, child:)`. The screen's file is declared as an asset in `pubspec.yaml` so the viewer can read it. It is extra work when building the prototype, but it leaves the handoff's *Components* inventory ready.

**The rainbow** cycles gold, orchid, blue, green and teal, in a dark tone over the phone and a light one over the rail.

## HUD design system
The HUD's own tokens live in `lib/src/ds/hud_tokens.dart` (not exported, so a prototype's screens can't reach them). **Only colors come from Aura;** spacing (`HudSpace`), radii (`HudRadius`), sizes (`HudSize`), durations (`HudDuration`) and type (`HudType`) are the HUD's. HUD files use these, not `AuraSpacing` or `AuraMotion`, wherever a `Hud*` token exists; add a token rather than multiply one (`HudSpace.s48`, not `s32 * 1.5`).

**Chrome and glass (Dec 4, 2026, Christian):**
- `HudColors.chrome` (`surfaceInverse`): the darkest layer. The header, the sidebar, the steps sidebar and Summary's landing all use `HudGlass(tint: HudColors.chrome)`, solid.
- `HudColors.panel` (`surfaceInverseL2`): the panel beside the sidebar (Summary, Wireframes, Simulator, Settings), lighter than the chrome.
- Cards on the panel sit on layer 2; what is selected inside them on layer 3. A chip on a card rises to layer 3 (`HudColors.chipOnCard`).
- Text on the chrome: `text`, `textMuted` (80%), `textInverseSubtle` (60%) only on the chrome or layer 2, where it passes 4.5:1 (6.4:1 and 4.7:1). On layer 3 it is 3.8:1, so badges and labels there use `textMuted`.

**Sizes that matter:**
- `HudSize.target` (48): the least any pointer target takes in the new chrome (steps rows, Back and Next, the steps and events handles, event chips, the landing's button). `HudIconButton(target: HudSize.target)` keeps its 32 circle inside a 48 square.
- `HudSize.stageMin` (340): the least room the stage keeps for the phone. See *Narrow windows*.
- No text under 12; readable body in the steps sidebar is 14 (`HudType.body`).

**Sidebar:** the rail is a sidebar of categories (full with names, short with icons, hidden as one button) and the panel of the picked category beside it. The categories: Summary, Wireframes (only when the flow under review has wireframes), the Navigator (renamed per prototype, such as *Simulator*) and Settings at the foot (events live in the sidebar on the other edge, see *Events*), with the device picker. The *Rail width* and *Rail padding* sliders were removed (Dec 4, 2026): the sidebar and panel have fixed sizes; `LayoutSpec.railWidth` and `railPad` stay only so saved specs parse.

### Summary landing
Summary opens as a landing page that takes the stage (the phone steps back), unless the link names a view, state or flow. In order:
- **Intro:** `UPDATED <date>`, the prototype's name (`HudType.display`), its author and a short bar of the flows' accents.
- **The question:** with `HudContent.story` (a line or two, `\n` between them), the question leads in `HudType.question` (Instrument Serif italic, 26, lime) with the story muted under it and *Open the prototype*. Instrument Serif is the closest to a script face that ships offline: the app must bundle `InstrumentSerif-Italic.ttf` (the Aura example does), or google_fonts fetches it. Without a story, the question sits under *What we're testing* as before.
- **The flows**, under `HudContent.flowsTitle` (default *User flows*): one tile per user flow with its number in an accent (lime, success, info, warning, in turn) and its note; a tile opens the prototype on that flow.
- **Still open:** the `notFinal` items grouped by user flow, in the flows' order and with the same accents; items with no flow go last under *General*. An item's group is `HudOpenItem.flow` (a flow id), else the flow whose views hold its `view`. Each item is a title of a few plain words and one line of description (cut with an ellipsis). Order inside a group is the data's: what blocks a decision or needs real data, then copy to confirm, then prototype-only.
- **In numbers**, last and quiet.

### Wireframes
A category for views to look at one by one, outside the journey, such as every case of a feature (Dec 4, 2026). `HudContent.wireframes` or `HudUserFlow.wireframes` list `HudJourneyStep`s; the panel shows one card per `chapter` (`HudJourneyStep(chapter:)`) with a row per `entry` (the row sends the phone to that entry's first step; `lead` is its number). The rail shows the Wireframes icon only when the flow under review has wireframes (`wireframesOf(flow)`); picking a flow without them takes the panel back to the Navigator.

### Tabs
Journey steps can name a `tab` (`HudJourneyStep(tab: 'Overview')`). With two tabs or more, the Navigator shows them as a segmented choice above the steps and lists only the picked tab's steps, numbered from 1. The phone's step picks its tab.

### Versions
Versions of the prototype that each designer defines, such as *V2 · Dec* and *V1 · Nov* (Dec 9, 2026, Christian). The reviewer picks one at the sidebar's foot, right above the device picker.

- **Optional.** A prototype declares them in `PrototypeShell(versions: [...])`. With fewer than two, there is no picker and the HUD looks as it did.
- **A version is data:** `HudVersion(id, label, {note, content})`. The `id` goes in links (`?version=v1`); without it in the link, the HUD opens on the first version listed, so list the newest first. The `note` shows under the label in the picker.
- **What changes:** the screen reads the picked version in `HudPrototype.version` and draws accordingly. A version with its own `content` (a `HudContent`) also swaps the steps, states, flows and landing; without it, the version shares the shell's `content`.
- **Picking a version** keeps the phone on the same view when the version's flow has it, and on the same state when the view has it (else its first state). A view outside the flow goes to the flow's first step; a flow the version lacks gives way to its first flow, at its first step. A piece picked in Inspect is let go. The phone replays, as with any pick.
- **Links:** a link to a version whose content lacks the flow it names (`?version=v1&flow=cancel`) opens on that version's first flow. Links without `version` behave as before (`?flow=all` still shows every view).
- **The picker** is a sidebar item (`layers` icon, the version's label, a chevron) that opens a menu beside the sidebar with the HUD's liquid motion: one row per version, its note under it, and an *Active* badge in lime beside the picked one's label. In the short sidebar it shows as its icon, named in a tooltip.

### Steps sidebar
A sidebar on the edge opposite the rail (Dec 4, 2026) that walks the states of the view on the phone: the steps, grouped as the states are, the current one with its description, and Back and Next. **Opt-in** (`HudContent.hasSteps`):
- a view with a `HudView(guide: HudGuide(...))` always gets it;
- a view with two states or more gets it when the picked user flow sets `HudUserFlow(steps: true)` or, with no flow picked, `HudContent(steps: true)`;
- never on a page view (`page: true`, such as a gallery), unless that view brings its own guide (a page that draws its own phone, such as a lock screen walk-through).

Without it, the Navigator's current row unfolds the states as before, so other prototypes look as they did.

- **`HudGuide`:** `title` (the journey's name, default the view's label), `header` (controls above the steps, such as a platform choice), `detail` (the description under the current step, by state; use `HudStepDetail` for the HUD's look: `eyebrow`, `title`, `tag`, `meta`, `note`, `hint`) and `compact` (the same controls for the folded sidebar, one 48 column wide, such as an icon button that switches the platform).
- **`HudStepsMode`:** `expanded` (steps and description), `collapsed` (the title, the current step, Back and Next) and `hidden`, which folds it to a 48 handle that keeps *Show steps*, Back, *n/N*, Next and the guide's `compact`. The mode is kept across views.

### Narrow windows
The stage keeps at least `HudSize.stageMin` (340) for the phone. When the rail, its panel and the steps sidebar don't fit beside it, the sidebar shows as icons and the steps fold to their handle (the modes picked come back when there is room); if that is still not enough, the rail's panel overlaps the stage's edge rather than push the phone off. *Show steps* on a narrow window makes room on the rail's side: it closes the rail's panel and, if needed, turns the sidebar to icons. Checked at 800, 1024, 1100 and 1300.

## Motion: liquid

**Everything that is HUD moves like a liquid. The only thing that does not is what goes inside the phone**, which keeps Aura's motion because it has to look like the real app (Christian, Oct 9, 2026).

**The curves** are two springs, `HudMotion` in `hud_motion.dart`:

| Curve | How it moves | Where |
|---|---|---|
| `flow` | Starts with momentum, brakes long and settles without bounce | Sizes, fades, colors, folding the rail and the viewer, entrances |
| `wobble` | Arrives, overshoots a little and comes back, like a liquid settling | What travels or appears: the drop, labels, an option's dot, a button's bounce |

Durations are always `HudDuration` tokens.

**The drop** (`HudLiquidDrop`) marks the selection across the HUD:
- In the sidebar, the Navigator's steps, the Components tree, the Settings options and the switches' knob.
- When it moves, the leading edge goes first and stretches, and the trailing edge follows.
- While long it thins, and on arrival it gathers with a slight sway.
- If interrupted, it continues from the shape it has.
- In lists it carries the lime bar along.
- If the selection moves to another card, it fades out in one and appears in the other.

**Entrances** (`HudReveal`):
- When the category changes, cards rise a little as they appear, in a cascade.
- In the viewer, code lines come in as a quick cascade.

**Folding:** the rail and the viewer shrink, and their content fades and slides a little toward the edge.

**Changing flow: a new phone** (`HudPhoneSwap`, in `hud_prototype.dart`):
- **Each view belongs to a flow.** In the example: *In the app* (screens, sheets and modals) and *Partner site* (outside the app). Flows go in the order the person lives them.
- **Within the same flow,** the screen changes inside the phone, with the app's navigation.
- **When moving to another flow** from Views or Journey, the phone is swapped with the same physics as the drop:
  - **Chained timing:** the old phone starts first and leaves on `flow`, in `durationXSlow` (500). The new one starts a moment later (22% of the way), overshoots the center a little and comes back on `wobble`, in `durationXxSlow` (800).
  - **Stretch with speed:** while traveling, each phone stretches in the direction of motion and thins in the other, keeping its area. At rest it returns to its shape.
  - **Motion blur** proportional to speed, mostly horizontal.
  - It fades with its distance from the center.
- **Direction:** moving forward in the journey enters from the right; going back, from the left.

## Local components
No HUD piece is an Aura component with its own animation. All are local, with Aura tokens and the liquid curves.

| Piece | File | Replaces |
|---|---|---|
| `HudIconButton`: a circle that sinks and bounces when pressed | `hud_controls.dart` | `AuraIconButton` |
| `HudSwitch`: the knob travels as a drop and the track turns lime | `hud_controls.dart` | `AuraToggle` |
| `HudChoice`: every option visible, with the drop on the selected one and a lime dot. Two options sit side by side | `hud_controls.dart` | `AuraSelect` |
| `HudSlider`: the knob follows the mouse with liquid drag and grows while held | `hud_controls.dart` | Material `Slider` |
| `HudLiquidDrop` and `HudLiquidColumn`: the drop and the list that uses it | `hud_controls.dart` | — |
| `HudReveal`, `HudMotion` | `hud_motion.dart` | — |
| `HudInspector`, `HudComponent` | `hud_inspector.dart` | — |
| `HudCodeView` | `hud_code_view.dart` | — |

`AuraTag` and `AuraDivider`, which have no animation, are still Aura's.

## Rules

- **The HUD is in US English**, because engineering and product read it.
- **Tokens always:** from Aura only colors; spacing, radii, sizes, durations and type are the HUD's (`HudSpace`, `HudRadius`, `HudSize`, `HudDuration`, `HudType`). See *HUD design system*.
- **Deep links are mandatory:** every view and every state has its URL, for example `?view=page&state=offline&entry=semaglutide`. They are for:
  - review links;
  - the handoff;
  - automated captures (headless Chrome can't click).
- **The URL without a hash opens the prototype.** With a story hash, it opens the storybook.
- **The sidebar drives the feature, not the layout.** Measurements come from `LayoutSpec`, and their controls live in Settings.
- **The header date computes itself**, as month and year (*Oct 2026*), from when the prototype's code changed. **It is never today's date:** a prototype nobody touched in three months has to look three months old.
  - `tool/stamp_last_update.py` writes it to `lib/last_update.g.dart`.
  - In a git repo it uses the last commit that touched the prototype's folder, or the files' dates if there are uncommitted changes. Outside git, the newest file.
  - The dev watcher runs it on every change. **Run it before every build:** `python3 tool/stamp_last_update.py`.
  - Until Oct 9, 2026 it was a hand-written constant, and it was stuck in August without anyone noticing.
- **Lime (`interactiveAccentOn`) is only for what is active:**
  - the open category's icon;
  - the current step;
  - the selected row's bar;
  - the selected option's dot;
  - the switch when on;
  - the header line.

  That is exactly why strings in the code viewer are peach.
- **What is not in this guide is not added to a project's HUD** without updating the guide first. That way the copies don't drift apart again.

## DS gaps the HUD uses
Values that are not Aura semantic tokens because Aura doesn't have them. Noted here for reference; they are not requested from the DS.

| What | What is used today |
|---|---|
| Categorical palette (the rainbow) | Base colors: `amber`, `indigo`/`orchid`, `sky`, `emerald`, `teal` |
| Dark gray surface (the viewer) | `neutral950`, `neutral900`, `neutral800` |
| Monospace style | JetBrains Mono via `google_fonts`, at `labelSm`'s size |
| Spring curves | `HudMotion.flow` and `wobble` |
| Motion proportions | The drop thins 12% of what it stretches; the button sinks to 88%; the slider knob grows to 130%; the active icon, to 110%; content slides 4% when folding; when changing flow, the phone travels 110% of its width, stretches 5% per unit of speed (up to 22%) and blurs up to 12 px |

## Files

| File | What it is |
|---|---|
| `lib/src/prototype_shell.dart` | The assembly: header, sidebar, panel, steps sidebar, viewer, landing and stage, and the Settings controls |
| `lib/src/hud_rail.dart` | The sidebar's categories and their panels: Wireframes, the Navigator (flow pickers, tabs, entry point cards, steps, Inspect) and Settings |
| `lib/src/hud_controls.dart` | The local controls and the drop |
| `lib/src/hud_motion.dart` | The liquid curves and the cascading entrances |
| `lib/src/hud_inspector.dart` | The inspector: marks, tree, outlines and picking on the phone |
| `lib/src/hud_code_view.dart` | The code viewer |
| `lib/src/hud_content.dart` | The prototype as data: views, journey, user flows, states, Not final |
| `lib/src/hud_prototype.dart` | What the phone shows (view, flow, state) and the phone swap between flows |
| `lib/src/layout_spec.dart` | The layout as data: every measurement in one object |
| `lib/src/device_stage.dart` | The phone and the 1:1 scale |
| `lib/src/hud_devices.dart` | The devices and their picker, at the sidebar's foot. SE 375 × 667, 18 Pro 402 × 874, 18 Pro Max 440 × 956. Android comes in with `platform: 'Android'`. `HudDeviceScope.of(context)` tells the screen which device is on the stage |
| `tool/stamp_last_update.py` | Computes the header's date from the code |
| `tool/dev.sh` | Runs a prototype on a web server with hot reload on save, stamping the date each time (see the README) |
| `example/` | The HUD with a generic screen, to try changes to the HUD itself |

**Links:** `?view=<id>&state=<id>` opens the phone on that view and state, and `?device=se|18-pro|18-pro-max` on that device.

**The code viewer** opens beside the rail if it fits while leaving 360 for the phone; in a narrower window, it opens over the phone.
