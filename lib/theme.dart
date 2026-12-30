import 'package:flutter/material.dart';

import 'books/dock_foot.dart' show DockedPageTransitionsBuilder;
import 'remote/style.dart';
import 'widgets/dress.dart' show Dress;

// What every page is opened, spaced and rounded with, handed on to whatever
// is drawn in this theme.
export 'widgets/dress.dart'
    show
        AstuteRoute,
        AstuteRouteBuilder,
        Dressed,
        Gap,
        NamedScreen,
        Pad,
        dressed,
        margins,
        rounded;

/// Every colour the chrome uses, named for its job rather than its value.
///
/// The app used to paint Today dark and the other tabs on paper, which meant
/// it changed skin between tabs. One palette, chosen once in settings, is
/// what an app does — so nothing outside this file should name a raw colour
/// for chrome again.
@immutable
class Palette extends ThemeExtension<Palette> {
  /// The page itself.
  final Color surface;

  /// Cards and panels sitting on the page.
  final Color surfaceRaised;

  /// Text, in three weights of presence.
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;

  /// Hairlines, and the heavier borders around inputs.
  final Color line;
  final Color lineStrong;

  /// A filled control that reverses the page: dark on light, light on dark.
  final Color inverse;
  final Color onInverse;

  /// Links and destructive text.
  final Color link;
  final Color alert;

  const Palette({
    required this.surface,
    required this.surfaceRaised,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.line,
    required this.lineStrong,
    required this.inverse,
    required this.onInverse,
    required this.link,
    required this.alert,
  });

  /// The day paper and the night black, with whatever the server says of
  /// them (`style.colours`, lib/remote/style.dart).
  static Palette get light => _of(_light, AppStyle.now.light);
  static Palette get dark => _of(_dark, AppStyle.now.dark);

  static final Map<Map<String, Color>, Palette> _dressed = Map.identity();

  static Palette _of(Palette built, Map<String, Color> said) =>
      said.isEmpty ? built : _dressed[said] ??= built.wearing(said);

  /// This one with the colours [said], by their names in the document.
  Palette wearing(Map<String, Color> said) => said.isEmpty
      ? this
      : copyWith(
          surface: said['surface'],
          surfaceRaised: said['raised'],
          ink: said['ink'],
          inkMuted: said['muted'],
          inkFaint: said['faint'],
          line: said['line'],
          lineStrong: said['lineStrong'],
          inverse: said['inverse'],
          onInverse: said['onInverse'],
          link: said['link'],
          alert: said['alert'],
        );

  /// Its colours by the names [wearing] reads them by: what a page of ours is
  /// told, to be drawn in the same ones (lib/widgets/web/page_messages.dart).
  Map<String, Color> get named => {
    'surface': surface,
    'raised': surfaceRaised,
    'ink': ink,
    'muted': inkMuted,
    'faint': inkFaint,
    'line': line,
    'lineStrong': lineStrong,
    'inverse': inverse,
    'onInverse': onInverse,
    'link': link,
    'alert': alert,
  };

  static const _light = Palette(
    surface: Color(0xFFF5F3EE),
    surfaceRaised: Color(0xFFFFFFFF),
    ink: Color(0xFF131316),
    inkMuted: Color(0xFF5C5C62),
    inkFaint: Color(0xFF707075),
    line: Color(0xFFE4E1DA),
    lineStrong: Color(0xFFD2CEC4),
    inverse: Color(0xFF131316),
    onInverse: Color(0xFFFFFFFF),
    link: Color(0xFF2B4BFF),
    alert: Color(0xFFD8341A),
  );

  static const _dark = Palette(
    surface: Color(0xFF000000),
    surfaceRaised: Color(0xFF121215),
    ink: Color(0xFFF2F1EC),
    inkMuted: Color(0xFF9E9EA6),
    inkFaint: Color(0xFF6A6A72),
    line: Color(0xFF1E1E22),
    lineStrong: Color(0xFF303038),
    inverse: Color(0xFFF2F1EC),
    onInverse: Color(0xFF08080A),
    link: Color(0xFF7D93FF),
    alert: Color(0xFFFF7A5E),
  );

  bool get isDark => surface.computeLuminance() < 0.5;

  /// A quiet panel on the page: a breath of light on the night black, clean
  /// white on the day paper, where a breath of ink is only a grey smudge.
  Color panel(double alpha) =>
      isDark ? ink.withValues(alpha: alpha) : surfaceRaised;

  @override
  Palette copyWith({
    Color? surface,
    Color? surfaceRaised,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? line,
    Color? lineStrong,
    Color? inverse,
    Color? onInverse,
    Color? link,
    Color? alert,
  }) => Palette(
    surface: surface ?? this.surface,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    line: line ?? this.line,
    lineStrong: lineStrong ?? this.lineStrong,
    inverse: inverse ?? this.inverse,
    onInverse: onInverse ?? this.onInverse,
    link: link ?? this.link,
    alert: alert ?? this.alert,
  );

  @override
  Palette lerp(covariant Palette? other, double t) {
    if (other == null) return this;
    return Palette(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      inverse: Color.lerp(inverse, other.inverse, t)!,
      onInverse: Color.lerp(onInverse, other.onInverse, t)!,
      link: Color.lerp(link, other.link, t)!,
      alert: Color.lerp(alert, other.alert, t)!,
    );
  }
}

extension PaletteOf on BuildContext {
  /// The palette in force. Every colour the chrome paints comes from here:
  /// the app's, and over it whatever is said of the screen this is in.
  Palette get p {
    final Palette own = Theme.of(this).extension<Palette>() ?? Palette.light;
    final ScreenStyle here = Dress.of(this);
    if (here.light.isEmpty && here.dark.isEmpty) return own;
    return own.wearing(own.isDark ? here.dark : here.light);
  }
}

/// The app's two faces, in its three voices. Every size asked for here is
/// one the server can tell anew (`style.letters`, lib/remote/style.dart).
class AppText {
  /// Questions, titles, numbers — the voice of the app. A warm editorial
  /// serif rather than a geometric sans, which read as machine-set.
  ///
  /// Fraunces is a variable font: [soft] rounds the terminals and [wonk]
  /// turns on its quirkier letterforms. Both stay low here — enough warmth to
  /// lose the mechanical feel without turning into a novelty face.
  static TextStyle display({
    required double size,
    FontWeight weight = FontWeight.w600,
    double? height,
    double? spacing,
    Color? color,
  }) {
    size = AppStyle.now.display(size);
    return TextStyle(
      fontFamily: 'Fraunces',
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: color,
      fontVariations: [
        FontVariation('wght', weight.value.toDouble()),
        // Optical size follows the type size, so large headings get the
        // tighter, more dramatic cut and small text stays readable.
        FontVariation('opsz', size.clamp(9, 144).toDouble()),
        const FontVariation('SOFT', 30),
        const FontVariation('WONK', 0),
      ],
    );
  }

  /// Something long to read: the serif in the cut made for small sizes, whose
  /// strokes are even and whose letters stand open, as on a book's page.
  static TextStyle reading({
    required double size,
    FontWeight weight = FontWeight.w400,
    double height = 1.52,
    Color? color,
  }) => TextStyle(
    fontFamily: 'Fraunces',
    fontSize: AppStyle.now.body(size),
    fontWeight: weight,
    height: height,
    letterSpacing: -0.003 * size,
    color: color,
    fontVariations: [
      FontVariation('wght', weight.value.toDouble()),
      const FontVariation('opsz', 14),
      const FontVariation('SOFT', 0),
      const FontVariation('WONK', 0),
    ],
  );

  /// Running text.
  static TextStyle body({
    required double size,
    FontWeight weight = FontWeight.w400,
    double? height,
    double? spacing,
    Color? color,
  }) => TextStyle(
    fontFamily: 'Figtree',
    fontSize: AppStyle.now.body(size),
    fontWeight: weight,
    height: height,
    letterSpacing: spacing,
    color: color,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
  );

  /// Small uppercase meta — topic names, section eyebrows, counters. Spaced
  /// out rather than set in a monospace, which looked like terminal output.
  static TextStyle label({
    required double size,
    FontWeight weight = FontWeight.w600,
    double? spacing,
    double? height,
    Color? color,
  }) => TextStyle(
    fontFamily: 'Figtree',
    fontSize: AppStyle.now.label(size),
    fontWeight: weight,
    letterSpacing: spacing ?? 1.2,
    height: height,
    color: color,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
  );
}

ThemeData buildAstutoTheme(Brightness brightness) {
  final palette = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.surface,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.inverse,
      brightness: brightness,
    ),
  );
  return base.copyWith(
    extensions: [palette],
    textTheme: base.textTheme.apply(
      fontFamily: 'Figtree',
      bodyColor: palette.ink,
      displayColor: palette.ink,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.inverse,
      contentTextStyle: AppText.body(
        size: 13.5,
        height: 1.35,
        color: palette.onInverse,
      ),
      actionTextColor: palette.onInverse,
      insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        // The web build should slide like the phone build, not fade like
        // desktop Chrome would by default.
        TargetPlatform.android: DockedPageTransitionsBuilder(),
        TargetPlatform.iOS: DockedPageTransitionsBuilder(),
        TargetPlatform.macOS: DockedPageTransitionsBuilder(),
        TargetPlatform.windows: DockedPageTransitionsBuilder(),
        TargetPlatform.linux: DockedPageTransitionsBuilder(),
      },
    ),
  );
}
