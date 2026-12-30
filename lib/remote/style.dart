/// How the whole app is dressed, from the server (`style`,
/// remote/style.json, docs/REMOTE.md): its colours by day and by night, its
/// subjects' colours, marks and order, how large its letters are set, how
/// wide its gaps and margins, how round its corners, how fast it moves. For
/// the whole app, and, where a thing belongs to one screen, screen by screen.
///
/// Everything here is said against what the build has: a size by the size it
/// takes the place of (`{"34": 30}`), a colour by its name. What is not said,
/// or cannot be read, is as built, and with no document the app is exactly
/// the build's.
///
/// Nothing is laid on by hand where a thing is drawn: the letters go through
/// [AppText] and the screen's own [LettersOf], the gaps through `Gap` and
/// `Pad` (lib/widgets/dress.dart), the corners through `rounded`, the colours
/// through [Palette] and `kTopics`. A thing written with a raw size, a raw
/// `SizedBox` or a raw colour is out of the server's reach.
library;

import 'dart:convert';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show immutable, mapEquals;
import 'package:flutter/painting.dart' show TextScaler;

import 'remote.dart';

/// Sizes told anew: each by the size it takes the place of, and, under `*`,
/// all the others by a share of their own.
@immutable
class Sizes {
  const Sizes(this.by, [this.all = 1]);

  static const Sizes same = Sizes({});

  final Map<double, double> by;
  final double all;

  bool get isSame => by.isEmpty && all == 1;

  double call(double size) => by[size] ?? (all == 1 ? size : size * all);

  /// How far a size may go from the build's, either way: past this it is a
  /// slip of the pen, not a choice, and the build's own stands.
  static const double _least = 0.4, _most = 2;

  /// Reads `{"34": 30, "*": 0.96}`; a bare number is the share of all.
  static Sizes read(Object? raw) {
    if (raw is num) return read({'*': raw});
    if (raw is! Map) return same;
    double all = 1;
    final Map<double, double> by = {};
    for (final MapEntry<Object?, Object?> e in raw.entries) {
      final Object? to = e.value;
      if (to is! num || !to.isFinite || to < 0) continue;
      if (e.key == '*') {
        if (to >= 0.7 && to <= 1.4) all = to.toDouble();
        continue;
      }
      final double? from = double.tryParse('${e.key}');
      if (from == null || from <= 0) continue;
      if (to != 0 && (to < from * _least || to > from * _most)) continue;
      by[from] = to.toDouble();
    }
    return by.isEmpty && all == 1 ? same : Sizes(by, all);
  }

  @override
  bool operator ==(Object other) =>
      other is Sizes && other.all == all && mapEquals(other.by, by);

  @override
  int get hashCode => Object.hash(
    all,
    Object.hashAllUnordered(by.entries.map((e) => Object.hash(e.key, e.value))),
  );
}

/// The reader's own letter size with a screen's sizes under it: what is set
/// at 34 on it is set at what the document says for 34, and then as large as
/// the reader's phone asks.
@immutable
class LettersOf extends TextScaler {
  const LettersOf(this.reader, this.sizes);

  /// [scaler] with [sizes] under it. A screen that stands in another has its
  /// own sizes, not the other's as well.
  static TextScaler on(TextScaler scaler, Sizes sizes) {
    final TextScaler reader = scaler is LettersOf ? scaler.reader : scaler;
    return sizes.isSame ? reader : LettersOf(reader, sizes);
  }

  final TextScaler reader;
  final Sizes sizes;

  @override
  double scale(double fontSize) => reader.scale(sizes(fontSize));

  @override
  // The reader's own, as everything that asks for one number means.
  // ignore: deprecated_member_use
  double get textScaleFactor => reader.textScaleFactor;

  @override
  bool operator ==(Object other) =>
      other is LettersOf && other.reader == reader && other.sizes == sizes;

  @override
  int get hashCode => Object.hash(reader, sizes);
}

/// What is said of one subject: its colour, the ink on it, its mark.
@immutable
class SubjectStyle {
  const SubjectStyle({this.colour, this.ink, this.mark});

  final Color? colour;
  final Color? ink;

  /// SVG path data on a 24-unit grid, as `kSubjectIcons` has it.
  final String? mark;
}

/// What is said of one screen, by the name it says it has (`ScreenView`).
@immutable
class ScreenStyle {
  const ScreenStyle({
    this.letters = Sizes.same,
    this.gaps = Sizes.same,
    this.margins = Sizes.same,
    this.light = const {},
    this.dark = const {},
    this.page,
  });

  static const ScreenStyle asBuilt = ScreenStyle();

  final Sizes letters;
  final Sizes gaps;
  final Sizes margins;

  /// Its colours, by the palette's names, over the app's own.
  final Map<String, Color> light;
  final Map<String, Color> dark;

  /// The page of ours shown in its place (lib/remote/remote_pages.dart).
  final String? page;

  static ScreenStyle read(Object? raw) {
    if (raw is! Map) return asBuilt;
    final Object? page = raw['page'];
    return ScreenStyle(
      letters: Sizes.read(raw['letters']),
      gaps: Sizes.read(raw['gaps']),
      margins: Sizes.read(raw['margins']),
      light: coloursOf(raw['light']),
      dark: coloursOf(raw['dark']),
      page: page is String && page.isNotEmpty ? page : null,
    );
  }
}

/// `#rrggbb` as a colour, or null.
Color? colourOf(Object? raw) {
  if (raw is! String || !_hex.hasMatch(raw)) return null;
  return Color(0xFF000000 | int.parse(raw.substring(1), radix: 16));
}

final RegExp _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

Map<String, Color> coloursOf(Object? raw) => {
  if (raw is Map)
    for (final MapEntry<Object?, Object?> e in raw.entries)
      if (e.key is String)
        if (colourOf(e.value) case final Color c) e.key! as String: c,
};

/// What the document in force says of how the app is dressed.
@immutable
class AppStyle {
  const AppStyle({
    this.light = const {},
    this.dark = const {},
    this.subjects = const {},
    this.order = const [],
    this.display = Sizes.same,
    this.body = Sizes.same,
    this.label = Sizes.same,
    this.gaps = Sizes.same,
    this.margins = Sizes.same,
    this.corners = Sizes.same,
    this.pace = 100,
    this.screens = const {},
  });

  /// The app as built.
  static const AppStyle asBuilt = AppStyle();

  /// The palette's colours, by name, by day and by night.
  final Map<String, Color> light;
  final Map<String, Color> dark;

  /// The subjects', by key (`kTopics`).
  final Map<String, SubjectStyle> subjects;

  /// The subjects' order, by key; the ones it leaves out come after, in the
  /// build's own.
  final List<String> order;

  /// The letters, by voice (`AppText`).
  final Sizes display;
  final Sizes body;
  final Sizes label;

  final Sizes gaps;
  final Sizes margins;
  final Sizes corners;

  /// How fast what moves moves: 100 as built, 120 a fifth faster.
  final int pace;

  final Map<String, ScreenStyle> screens;

  ScreenStyle screen(String name) => screens[name] ?? ScreenStyle.asBuilt;

  static RemoteConfig? _of;
  static String _said = '{}';
  static AppStyle _now = asBuilt;

  /// The one in force. Read once for each document, and the same one for as
  /// long as the documents say the same: what is drawn from it is drawn again
  /// when it changes, and only then.
  static AppStyle get now {
    final RemoteConfig config = Remote.config;
    if (!identical(config, _of)) {
      _of = config;
      final Map<String, Object?> raw = config.part('style');
      final String said = jsonEncode(raw);
      if (said != _said) {
        _said = said;
        _now = read(raw);
      }
    }
    return _now;
  }

  static AppStyle read(Map<String, Object?> raw) {
    if (raw.isEmpty) return asBuilt;
    final Object? colours = raw['colours'], letters = raw['letters'];
    final Object? subjects = raw['subjects'], screens = raw['screens'];
    final Object? order = raw['order'], pace = raw['pace'];
    return AppStyle(
      light: coloursOf(colours is Map ? colours['light'] : null),
      dark: coloursOf(colours is Map ? colours['dark'] : null),
      subjects: {
        if (subjects is Map)
          for (final MapEntry<Object?, Object?> e in subjects.entries)
            if (e.key is String && e.value is Map)
              e.key! as String: SubjectStyle(
                colour: colourOf((e.value! as Map)['colour']),
                ink: colourOf((e.value! as Map)['ink']),
                mark: switch ((e.value! as Map)['mark']) {
                  final String d when _path.hasMatch(d) => d,
                  _ => null,
                },
              ),
      },
      order: [if (order is List) ...order.whereType<String>()],
      display: Sizes.read(letters is Map ? letters['display'] : null),
      body: Sizes.read(letters is Map ? letters['body'] : null),
      label: Sizes.read(letters is Map ? letters['label'] : null),
      gaps: Sizes.read(raw['gaps']),
      margins: Sizes.read(raw['margins']),
      corners: Sizes.read(raw['corners']),
      pace: pace is num && pace >= 60 && pace <= 160 ? pace.round() : 100,
      screens: {
        if (screens is Map)
          for (final MapEntry<Object?, Object?> e in screens.entries)
            if (e.key is String) e.key! as String: ScreenStyle.read(e.value),
      },
    );
  }

  /// SVG path data, and nothing that could close the attribute it is in.
  static final RegExp _path = RegExp(r'^[MmLlHhVvCcSsQqTtAaZz0-9 ,.+\-eE]+$');
}
