import 'package:aura_ds/aura_ds.dart' show AuraColors, AuraGradients;
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

/// The HUD design system's tokens.
///
/// **HUD only, never inside the phone.** What goes on the phone uses Aura as
/// it is. The HUD takes **only Aura's colors**; spacing, radii, type, sizes,
/// durations, glass and components are the HUD's own (Christian, Nov 26,
/// 2026). Not exported from the package, so a prototype's screens can't
/// reach them.
///
/// See *HUD design system* in GUIDE.md.
abstract final class HudColors {
  /// The HUD's outermost chrome: the header.
  static const Color chrome = AuraColors.surfaceInverse;

  /// The panel between the rails (Simulator, Wireframes…): darker than
  /// glass, lighter than [chrome] (Chris, 4 Dec).
  static const Color panel = AuraColors.surfaceInverseL2;

  /// Glass: the tint over what shows through, its edge, and its shadow.
  static final Color glass = AuraColors.surfaceInverse.withValues(alpha: 0.72);
  static final Color glassEdge = AuraColors.textInverse.withValues(alpha: 0.12);
  static final Color glassShadow = AuraColors.surfaceInverse.withValues(
    alpha: 0.28,
  );

  /// A raised layer on glass: the highlight under the selected item, a card.
  static final Color raised = AuraColors.textInverse.withValues(alpha: 0.10);

  /// Hover on glass.
  static final Color hover = AuraColors.textInverse.withValues(alpha: 0.06);

  /// A control (a chip), at rest and on hover.
  static const Color chip = AuraColors.surfaceInverseL2;
  static const Color chipHover = AuraColors.surfaceInverseL3;

  /// A chip on a card (the card is already [chip]'s layer), at rest and on
  /// hover.
  static const Color chipOnCard = AuraColors.surfaceInverseL3;
  static final Color chipOnCardHover = Color.alphaBlend(
    AuraColors.surfaceInverseRaised,
    AuraColors.surfaceInverseL3,
  );

  /// Text and icons on the chrome and on glass.
  static const Color text = AuraColors.textInverse;

  /// Text that only informs, a step down.
  static const Color textMuted = AuraColors.textInverseMuted;

  /// Icons at rest, a step down from [text].
  static const Color iconMuted = AuraColors.iconInverseSubtle;

  /// Hairlines and separators.
  static const Color divider = AuraColors.borderInverseSubtle;

  /// Only what is active. See the lime rule in GUIDE.md.
  static const Color accent = AuraColors.interactiveAccentOn;

  /// A count on an icon (dark text on the accent).
  static const Color onAccent = AuraColors.surfaceInverse;
}

/// The HUD's gradients.
abstract final class HudGradients {
  /// The 2 px line under the header.
  static const Gradient accentLine = AuraGradients.special;
}

/// The HUD's spacing, on a 4/8 grid.
abstract final class HudSpace {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  /// The gap between the landing's sections.
  static const double s48 = 48;
}

/// The HUD's radii. Concentric: a container's radius minus its padding is
/// the radius of what sits inside.
abstract final class HudRadius {
  /// A small mark: a code chip, a swatch.
  static const double xs = 6;

  /// A small control inside an item.
  static const double sm = 8;

  /// An item inside a 20 container with 8 of padding.
  static const double item = 12;

  /// Glass panels and cards.
  static const double panel = 20;

  /// Pills and circles.
  static const double full = 999;
}

/// The HUD's fixed sizes.
abstract final class HudSize {
  /// The header's band, without the accent line.
  static const double header = 56;

  /// The accent line under the header.
  static const double accentLine = 2;

  /// The wordmark's height.
  static const double wordmark = 20;

  /// The separator after the wordmark.
  static const double separator = 24;

  /// A control (a sidebar item): its height, and an icon-only one's width.
  static const double control = 40;

  /// The least a pointer target takes, whatever it draws: 48 (Aura's and
  /// WCAG's target size).
  static const double target = 48;

  /// The least room the stage keeps for the phone, however much floats
  /// over it. Below it the sidebar shows as icons, the steps sidebar folds
  /// to its handle, and only then does the rail's panel overlap the stage
  /// instead of squeezing the phone away.
  static const double stageMin = 340;

  /// The steps sidebar folded to its handle: a column of targets.
  static const double stepsHandle = target;

  /// A chip.
  static const double chip = 32;

  /// A switch's track.
  static const double switchTrack = 44;

  /// An icon.
  static const double icon = 18;

  /// A small icon (a chevron).
  static const double iconSm = 14;

  /// The sidebar, with names (full) and icons only (short). Hidden, it is
  /// one [control] circle.
  static const double sidebarFull = 208;
  static const double sidebarShort = control + HudSpace.s8 * 2;

  /// The category panel beside the sidebar.
  static const double panel = 288;

  /// A menu that opens beside the sidebar, such as the version picker.
  static const double menu = 240;

  /// A fact on the landing (a number and what it counts).
  static const double fact = 140;
}

/// The HUD's durations. Motion curves are `HudMotion.flow` and `wobble`.
abstract final class HudDuration {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);

  /// A row unfolding its detail.
  static const Duration expand = Duration(milliseconds: 420);

  /// A press: a chip's or a thumb's quick give.
  static const Duration press = Duration(milliseconds: 100);

  /// A small change in place: a hover, a fade, a chevron.
  static const Duration change = Duration(milliseconds: 200);

  /// A control settling: a row's fill, a button's bounce back.
  static const Duration settle = Duration(milliseconds: 300);

  /// A switch's thumb travelling, a longer settle.
  static const Duration travel = Duration(milliseconds: 500);

  /// The phone swapping flows.
  static const Duration swap = Duration(milliseconds: 800);

  /// Shapes that change size, like the sidebar between its states.
  static const Duration morph = Duration(milliseconds: 600);
}

/// How long things wait in the HUD, beyond motion.
abstract final class HudTiming {
  /// How long a confirmation stays before the control goes back.
  static const Duration confirmation = Duration(seconds: 2);
}

/// The HUD's glass.
abstract final class HudGlassSpec {
  /// How much what shows through is blurred.
  static const double blur = 24;
}

/// The HUD's type roles, in Inter.
abstract final class HudType {
  static TextStyle _inter(
    double size,
    FontWeight weight, {
    double height = 1,
    double tracking = -0.13,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: tracking,
  );

  /// The landing's title: the prototype's name.
  static final TextStyle display = _inter(
    40,
    FontWeight.w600,
    height: 1.1,
    tracking: -0.8,
  );

  /// The landing's lead: the question the round tests. Wraps.
  static final TextStyle lead = _inter(
    24,
    FontWeight.w500,
    height: 1.3,
    tracking: -0.4,
  );

  /// The landing's open question, when a story leads the page: under the
  /// title, never competing with it. Set in italic where it is used.
  static final TextStyle hero = _inter(20, FontWeight.w500, height: 1.4);

  /// The open question on Summary: Instrument Serif italic, the closest to
  /// a script face that ships offline (the app must bundle
  /// InstrumentSerif-Italic.ttf, or google_fonts fetches it).
  static final TextStyle question = GoogleFonts.instrumentSerif(
    fontSize: 26,
    fontStyle: FontStyle.italic,
    height: 1.25,
  );

  /// A section's heading on the landing.
  static final TextStyle heading = _inter(16, FontWeight.w600);

  /// Running text. Wraps, so it carries paragraph rhythm.
  static final TextStyle body = _inter(14, FontWeight.w400, height: 1.4);

  /// A small uppercase label over a block.
  static final TextStyle eyebrow = _inter(12, FontWeight.w600, tracking: 0.6);

  /// A big number in the landing's facts.
  static final TextStyle figure = _inter(28, FontWeight.w600, tracking: -0.5);

  /// The project's name in the header.
  static final TextStyle title = _inter(16, FontWeight.w600);

  /// Who made the prototype, in the header.
  static final TextStyle author = _inter(14, FontWeight.w600);

  /// A sidebar item's name, a chip's label.
  static final TextStyle control = _inter(14, FontWeight.w500);

  /// Text that only informs: the header's date, a section title.
  static final TextStyle meta = _inter(12, FontWeight.w500);

  /// A short note under a label that can wrap, such as a version's note.
  static final TextStyle note = _inter(12, FontWeight.w400, height: 1.4);

  /// A count on an icon.
  static final TextStyle badge = _inter(12, FontWeight.w700);
}
