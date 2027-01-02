// The start (lib/start), a picture a page, as a phone shows it.
//
//   OUT=<folder> flutter test --update-goldens tool/start_shots.dart
//
// TONGUE  the language it is in ('it' as built)
// ONLY    the pictures wanted, by name, separated by commas
// PHONES  the phones, by name, separated by commas: large (390 by 844, as
//         built), tall, small, android, text (the reader's letters at 1.4);
//         more than one and each has its own folder
// DPR     pixels a point (3)
// OFF     switches the server turns off, by name, separated by commas
// SET     numbers the server sets, name:value, separated by commas
// WALK    a film of the whole start, a finger going through it from the
//         welcome to the gift, as a new reader does: the file it is written
//         to (.mp4; ONLY=walk makes nothing else). It needs ffmpeg.
//
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer, debugDisableShadows;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/start/start_open.dart';
import 'package:astuto/start/start_flow.dart';
import 'package:astuto/start/start_model.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/personal_answers.dart';
import 'package:astuto/sync/account.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/launch_intro.dart';
import 'package:astuto/widgets/web/card_thumb.dart';

final Map<String, String> _env = Platform.environment;
double _number(String name, double otherwise) =>
    double.tryParse(_env[name] ?? '') ?? otherwise;

/// The phones: how wide and tall, their insets, the reader's text size.
const Map<String, (Size, double, double, double)> _phones = {
  'large': (Size(390, 844), 47, 34, 1),
  'tall': (Size(430, 932), 59, 34, 1),
  'small': (Size(375, 667), 20, 0, 1),
  'android': (Size(360, 740), 28, 16, 1),
  'text': (Size(390, 844), 47, 34, 1.4),
};

/// The cards' pictures and the covers from the site's own folder.
final Map<String, ImageProvider> _pictures = {};
ImageProvider _picture(Uri url) {
  final List<String> path = url.pathSegments;
  final String rel = path.sublist(path.indexOf('cards') + 1).join('/');
  return _pictures.putIfAbsent(rel, () {
    final File file = File('web/cards/$rel');
    return MemoryImage(
      file.existsSync() ? file.readAsBytesSync() : Uint8List(0),
    );
  });
}

/// An account nobody has signed in to yet, on a phone that can.
class _Door extends Account {
  _Door();

  @override
  bool get canSignIn => true;
  @override
  bool get signedInForReal => false;
}

Offering _onSale(String tongue) {
  const context = PresentedOfferingContext('default', null, null);
  final bool it = tongue != 'en';
  final year = Package(
    r'$rc_annual',
    PackageType.annual,
    StoreProduct(
      'com.astuto.app.plus.yearly',
      'Astute+',
      'Astute+',
      44.99,
      it ? '44,99 €' : '€44.99',
      'EUR',
      introductoryPrice: IntroductoryPrice(
        0,
        it ? '0,00 €' : '€0.00',
        'P2W',
        1,
        PeriodUnit.week,
        2,
      ),
    ),
    context,
  );
  return Offering('default', '', const {}, [year], annual: year);
}

Future<void> _fonts() async {
  final String icons =
      '${_env['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/'
      'MaterialIcons-Regular.otf';
  const String inter = '/usr/share/fonts/opentype/inter/Inter-';
  for (final MapEntry<String, List<String>> e in {
    'Fraunces': ['assets/fonts/Fraunces.ttf'],
    'Figtree': ['assets/fonts/Figtree.ttf'],
    // The phone's own letters, by their nearest kin on this machine.
    for (final String own in [
      'Roboto',
      'CupertinoSystemText',
      'CupertinoSystemDisplay',
    ])
      own: ['${inter}Regular.otf', '${inter}SemiBold.otf'],
    'MaterialIcons': [icons],
  }.entries) {
    final FontLoader face = FontLoader(e.key);
    for (final String path in e.value) {
      final File f = File(path);
      if (!f.existsSync()) continue;
      face.addFont(
        Future.value(
          ByteData.view(Uint8List.fromList(f.readAsBytesSync()).buffer),
        ),
      );
    }
    await face.load();
  }
}

/// What a picture is of: the page, what was said before it, and how long it
/// is given.
class _Shot {
  const _Shot(
    this.name,
    this.page, {
    this.say,
    this.wait = 30,
    this.read = 0,
    this.at,
    this.lay,
    this.film = 0,
    this.walk = false,
    this.hold = false,
    this.tap,
  });

  final String name;

  /// The page it opens on; null for the welcome.
  final StartPage? page;
  final void Function(StartModel m)? say;

  /// Frames of a tenth of a second.
  final int wait;

  /// The cards of today already read.
  final int read;

  /// The welcome's page, and between; and, on the first, how far the ring has
  /// become the wall.
  final double? at;
  final double? lay;

  /// Taken with a finger on the button that is held.
  final bool hold;

  /// Touched once the page stands, and taken a moment after.
  final String? tap;

  /// How many frames of it to keep, a twentieth of a second apart, as the
  /// phone goes by itself: FILM=1 makes them, for a video.
  final int film;

  /// The whole start, walked by a finger and filmed: WALK says where to.
  final bool walk;
}

/// Where the finger is in the film, and how much of it is there.
final ValueNotifier<(Offset, double)> _finger = ValueNotifier((Offset.zero, 0));

class _Finger extends StatelessWidget {
  const _Finger();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ValueListenableBuilder(
      valueListenable: _finger,
      builder: (context, now, _) => CustomPaint(
        size: Size.infinite,
        painter: _FingerPainter(now.$1, now.$2),
      ),
    ),
  );
}

class _FingerPainter extends CustomPainter {
  const _FingerPainter(this.at, this.there);

  final Offset at;
  final double there;

  @override
  void paint(Canvas canvas, Size size) {
    if (there <= 0) return;
    final double r = 21 + 9 * (1 - there);
    canvas
      ..drawCircle(
        at,
        r,
        Paint()..color = Colors.white.withValues(alpha: 0.34 * there),
      )
      ..drawCircle(
        at,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.black.withValues(alpha: 0.3 * there),
      );
  }

  @override
  bool shouldRepaint(_FingerPainter old) => old.at != at || old.there != there;
}

/// A finger going through the whole start. Every frame goes straight to
/// ffmpeg: nothing is kept but the film.
class _Walk {
  _Walk(this.tester, this.decode, this.flow);

  final WidgetTester tester;
  final Future<void> Function() decode;
  final StartFlowState flow;

  static const int _fps = 30;
  late final Process _to;
  int _taken = 0;

  Future<void> begin(String out) async {
    final Size s = tester.view.physicalSize;
    _to = (await tester.runAsync(
      () => Process.start('ffmpeg', [
        ...['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba'],
        ...['-s', '${s.width.round()}x${s.height.round()}', '-r', '$_fps'],
        ...['-i', '-', '-c:v', 'libx264', '-crf', '18', '-preset', 'fast'],
        ...['-pix_fmt', 'yuv420p', '-movflags', '+faststart', out],
      ]),
    ))!;
    unawaited(_to.stdout.drain<void>());
    unawaited(_to.stderr.forEach((e) => debugPrint(String.fromCharCodes(e))));
  }

  Future<void> end() async {
    await tester.runAsync(() async {
      await _to.stdin.close();
      debugPrint('WALK $_taken frames, ffmpeg said ${await _to.exitCode}');
    });
  }

  /// The phone left alone for [frames].
  Future<void> wait(int frames) async {
    for (int i = 0; i < frames; i++) {
      if (_taken % 15 == 0) await decode();
      await tester.pump(const Duration(microseconds: 1000000 ~/ _fps));
      final RenderObject all = tester.binding.renderViews.first;
      await tester.runAsync(() async {
        final ui.Image image = await (all.debugLayer! as OffsetLayer).toImage(
          all.paintBounds,
        );
        final ByteData? raw = await image.toByteData();
        image.dispose();
        _to.stdin.add(raw!.buffer.asUint8List());
        await _to.stdin.flush();
      });
      _taken++;
    }
  }

  Offset _on(String key, double x, double y) {
    final Rect box = tester.getRect(find.byKey(ValueKey(key)));
    return Offset(box.left + box.width * x, box.top + box.height * y);
  }

  Future<void> _comes(Offset at) async {
    for (int i = 1; i <= 4; i++) {
      _finger.value = (at, i / 4);
      await wait(1);
    }
  }

  Future<void> _goes(Offset at) async {
    for (int i = 5; i >= 0; i--) {
      _finger.value = (at, i / 6);
      await wait(1);
    }
  }

  Future<void> tap(
    String key, {
    double x = 0.5,
    double y = 0.5,
    int held = 3,
    int then = 0,
  }) async {
    final Offset at = _on(key, x, y);
    await _comes(at);
    final TestGesture finger = await tester.startGesture(at);
    await wait(held);
    await finger.up();
    await _goes(at);
    await wait(then);
  }

  Future<void> drag(Offset from, Offset to, {int over = 11}) async {
    await _comes(from);
    final TestGesture finger = await tester.startGesture(from);
    Offset at = from;
    for (int i = 1; i <= over; i++) {
      at = Offset.lerp(from, to, Curves.easeInOut.transform(i / over))!;
      _finger.value = (at, 1);
      await finger.moveTo(at, timeStamp: Duration(milliseconds: 33 * i));
      await wait(1);
    }
    await finger.up(timeStamp: Duration(milliseconds: 33 * over + 16));
    await _goes(at);
  }

  Future<void> swipe() => drag(const Offset(312, 520), const Offset(96, 512));

  /// On from a page, once it has been looked at.
  Future<void> on({int looked = 34}) async {
    await wait(looked);
    await tap('start-go');
  }

  Future<void> whole() async {
    // The welcome: the ring, the wall, the twenty subjects, and the rest.
    await wait(178);
    await swipe();
    await wait(132);
    for (final int looked in const [66, 62, 66]) {
      await swipe();
      await wait(looked);
    }
    await tap('intro-start');

    await wait(44);
    await tap('start-why-curiosity');
    await on(looked: 46);

    await wait(44);
    for (final String k in ['history', 'space', 'psychology']) {
      await tap('start-loves-$k', then: 6);
    }
    await on(looked: 22);

    await wait(52);
    await tap('start-level-history-2', then: 16);
    await tap('start-level-space-0', then: 16);
    await on(looked: 30);

    await wait(44);
    for (final String k in ['decisions', 'people', 'focus']) {
      await tap('start-skill-$k', then: 6);
    }
    await on(looked: 34);

    await wait(44);
    await tap('start-brake-time');
    await on(looked: 66);

    await on(looked: 138);

    await wait(44);
    await tap('start-minutes', x: 0.5, then: 40);
    await tap('start-minutes', x: 0.84, then: 40);
    await on(looked: 30);

    await wait(40);
    await tap('start-when-evening');
    await on(looked: 84);


    await wait(44);
    await tap('start-goal', x: 0.625, then: 34);
    await tap('start-hold', held: 46);
    await on(looked: 84);

    // The first five are chosen by themselves.
    for (int i = 0; i < 400 && flow.model.page == StartPage.making; i++) {
      await wait(1);
    }
    await on(looked: 138);

    await wait(84);
    await tap('start-skip');
    await wait(128);
    await tap('start-skip');
    await wait(120);
  }
}

void _all(StartModel m) {
  m
    ..why = LearnWhy.curiosity
    ..loved = ['history', 'space', 'psychology']
    ..skills = ['decisions', 'people', 'focus']
    ..lastSkill = 'focus'
    ..reminded = true
    ..promised = true
    ..seconds = 74;
}

final List<_Shot> _shots = [
  if (Platform.environment['WALK'] != null)
    const _Shot('00-walk', null, wait: 0, walk: true),
  if (Platform.environment['FILM'] != null)
    const _Shot('00-film', null, film: 350),
  if (Platform.environment['FILM'] != null)
    const _Shot('12-film', StartPage.goal, say: _all, film: 212),
  const _Shot('01-welcome-0-ring', null, wait: 24, lay: 0),
  const _Shot('01-welcome-1-open', null, wait: 24, lay: 0.42),
  const _Shot('01-welcome-2-land', null, wait: 24, lay: 0.78),
  const _Shot('01-welcome-3-wall', null, wait: 24, at: 0),
  const _Shot('01-welcome-4-gather', null, wait: 24, at: 0.27),
  const _Shot('01-welcome-5-ribbon', null, wait: 24, at: 0.5),
  const _Shot('01-welcome-6-settle', null, wait: 24, at: 0.77),
  const _Shot('01-welcome-7-names', null, wait: 24, at: 1),
  const _Shot('01-welcome-8-sure', null, wait: 24, at: 2),
  const _Shot('01-welcome-9-source', null, wait: 24, at: 3),
  const _Shot('01-welcome-9-tomorrow', null, wait: 24, at: 4),
  const _Shot('02-back', null, wait: 46),
  const _Shot('03-why-none', StartPage.why),
  for (final LearnWhy w in LearnWhy.values)
    _Shot('03-why-${w.name}', StartPage.why, say: (m) => m.sayWhy(w)),
  const _Shot('04-three', StartPage.three, say: _all),
  _Shot(
    '04-three-none',
    StartPage.three,
    say: (m) {
      for (final String k in [...m.loved]) {
        m.toggleLoved(k);
      }
    },
  ),
  _Shot(
    '05-level',
    StartPage.level,
    say: (m) {
      _all(m);
      m
        ..sayLevel('history', 2)
        ..sayLevel('space', 0);
    },
  ),
  const _Shot('06-cards', StartPage.cards, say: _all, wait: 60),
  const _Shot('07-kept', StartPage.kept, say: _all, read: 3, wait: 44),
  _Shot(
    '08-book',
    StartPage.book,
    read: 3,
    say: (m) {
      _all(m);
      m.book = m.books.firstOrNull?.id;
      m.touch();
    },
  ),
  _Shot(
    '09-skills-none',
    StartPage.skills,
    say: (model) {
      _all(model);
      model.skills = [];
    },
  ),
  const _Shot('09-skills', StartPage.skills, say: _all),
  const _Shot('10-brake', StartPage.brake, say: _all),
  for (final Brake b in Brake.values)
    _Shot(
      '10-brake-${b.name}',
      StartPage.brake,
      wait: 44,
      say: (m) {
        _all(m);
        m.sayBrake(b);
      },
    ),
  const _Shot('10-proof', StartPage.proof, say: _all, wait: 50),
  const _Shot('10-proof-mid', StartPage.proof, say: _all, wait: 19),
  for (final int m in const [2, 5, 10])
    _Shot(
      '10-minutes-$m',
      StartPage.minutes,
      say: (model) {
        _all(model);
        model.sayMinutes(m);
      },
    ),
  const _Shot('11-when', StartPage.when, say: _all),
  for (final ReadWhen w in ReadWhen.values)
    _Shot(
      '11-when-${w.name}',
      StartPage.when,
      say: _all,
      tap: 'start-when-${w.name}',
    ),
  const _Shot('11-found-none', StartPage.found, say: _all),
  _Shot(
    '11-found-friend',
    StartPage.found,
    say: (m) {
      _all(m);
      m.sayFound(FoundBy.friend);
    },
  ),
  const _Shot('12-goal', StartPage.goal, say: _all),
  _Shot(
    '12-goal-30',
    StartPage.goal,
    say: (m) {
      _all(m);
      m.sayGoal(30);
    },
  ),
  const _Shot('13-promised', StartPage.promised, say: _all, wait: 50),
  const _Shot('12-goal-hold', StartPage.goal, say: _all, hold: true),
  const _Shot('14-making', StartPage.making, say: _all, wait: 20),
  const _Shot('14-ready', StartPage.ready, say: _all, wait: 60),
  const _Shot('15-save', StartPage.save, say: _all),
  for (final Brake? b in [null, ...Brake.values])
    _Shot(
      '16-offer${b == null ? '' : '-${b.name}'}',
      StartPage.offer,
      say: (m) {
        _all(m);
        if (b != null) m.sayBrake(b);
      },
    ),
  const _Shot('17-gift', StartPage.gift, say: _all, wait: 40),
];

void main() {
  setUpAll(() async {
    await _fonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });
  final String out = _env['OUT'] ?? 'shots/start';
  final String tongue = _env['TONGUE'] ?? 'it';
  final List<String> only = [
    for (final String n in (_env['ONLY'] ?? '').split(','))
      if (n.trim().isNotEmpty) n.trim(),
  ];
  final double dpr = _number('DPR', 3);
  final Subscription before = Subscription.instance;

  final List<String> phones = (_env['PHONES'] ?? 'large').split(',');
  for (final (String phone, _Shot shot) in [
    for (final String p in phones)
      for (final _Shot s in _shots) (p, s),
  ]) {
    if (only.isNotEmpty && !only.any((o) => shot.name.contains(o))) continue;
    final (Size size, double top, double bottom, double letters) =
        _phones[phone]!;
    testWidgets('$phone ${shot.name}', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      CardThumb.image = _picture;
      debugDisableShadows = false;
      final view = tester.view
        ..physicalSize = size * dpr
        ..devicePixelRatio = dpr
        ..padding = FakeViewPadding(top: top * dpr, bottom: bottom * dpr);
      view.viewPadding = view.padding;
      tester.platformDispatcher
        ..localesTestValue = [Locale(tongue)]
        ..localeTestValue = Locale(tongue)
        ..textScaleFactorTestValue = letters;
      Subscription.useForTest(
        Subscription(keyOverride: '')
          ..answerForTest(offering: _onSale(tongue))
          ..holdForTest(null),
      );
      SharedPreferences.setMockInitialValues({});
      LaunchIntro.played = false;
      final AppState app = AppState(
        hasPermission: () async => true,
        askPermission: () async => true,
        arm: (_) async {},
        disarm: () async {},
        pushWidget: (_) async {},
      );
      await tester.runAsync(app.init);
      if (_env['OFF'] != null || _env['SET'] != null) {
        final RemoteConfig now = Remote.config;
        final Map<String, Object?> said = {
          ...?now['app'] as Map<String, Object?>?,
        };
        Remote.adopt(
          RemoteConfig(
            hash: 'off',
            schema: kRemoteSchema,
            parts: {
              ...now.parts,
              'app': {
                ...said,
                'flags': {
                  ...?said['flags'] as Map<String, Object?>?,
                  for (final String name in (_env['OFF'] ?? '').split(','))
                    if (name.isNotEmpty) name: false,
                },
                'tunables': {
                  ...?said['tunables'] as Map<String, Object?>?,
                  for (final String one in (_env['SET'] ?? '').split(','))
                    if (one.isNotEmpty)
                      one.split(':').first: int.parse(one.split(':').last),
                },
              },
            },
          ),
        );
      }
      // A walk begins as a phone does: nothing said yet.
      if (!shot.walk) {
        await tester.runAsync(
          () => app.setLoved(['history', 'space', 'psychology']),
        );
        await tester.runAsync(app.openFirstMorning);
      }
      for (int i = 0; i < shot.read; i++) {
        await tester.runAsync(() => app.advance());
      }
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(tongue),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAstutoTheme(Brightness.dark),
          debugShowCheckedModeBanner: false,
          builder: shot.walk
              ? (context, child) => Stack(
                  fit: StackFit.expand,
                  children: [child!, const _Finger()],
                )
              : null,
          home: StartFlow(
            app: app,
            account: _Door(),
            onLeftWelcome: () async {},
            onDone: () async {},
            askToNotify: () async => true,
            begin: shot.page,
          ),
        ),
      );
      await tester.pump();
      final StartFlowState flow = tester.state(find.byType(StartFlow));
      if (shot.name.contains('back')) {
        await tester.pump(const Duration(seconds: 4));
        await tester.tap(find.byKey(const ValueKey('intro-sign-in')));
      }
      shot.say?.call(flow.model);
      flow.model.touch();
      Future<void> decode() async {
        final Set<ImageProvider> shown = {
          const AssetImage('assets/brand/mark-light.png'),
          const AssetImage('assets/brand/launch-a.png'),
          for (final Image i in tester.widgetList<Image>(
            find.byType(Image, skipOffstage: false),
          ))
            i.image,
        };
        final BuildContext context = tester.element(find.byType(StartFlow));
        await tester.runAsync(() async {
          for (final ImageProvider p in shown) {
            await precacheImage(
              p,
              context,
              onError: (_, _) {},
            ).timeout(const Duration(seconds: 6), onTimeout: () {});
          }
        });
      }

      if (shot.walk) {
        final _Walk walk = _Walk(tester, decode, flow);
        await walk.begin(_env['WALK']!);
        await walk.whole();
        await walk.end();
      }
      TestGesture? held;
      for (int f = 0; f < shot.film; f++) {
        if (f % 40 == 0) await decode();
        if (shot.page != null) {
          // The goal held to its end, and on from there.
          if (f == 12) {
            held = await tester.startGesture(
              tester.getCenter(find.byKey(const ValueKey('start-hold'))),
            );
          }
          if (f == 44) await held?.up();
          if (f == 100)
            await tester.tap(find.byKey(const ValueKey('start-go')));
        }
        // The finger, page after page.
        const Map<int, int> turns = {126: 1, 214: 2, 262: 3, 300: 4};
        if (shot.page == null && turns[f] != null) {
          final int page = turns[f]!;
          final StartWelcomeState w = tester.state(find.byType(StartWelcome));
          unawaited(w.go(page));
        }
        await tester.pump(const Duration(milliseconds: 50));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$out/film/${'$f'.padLeft(3, '0')}.png'),
        );
      }
      for (int f = 0; f < shot.wait; f++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (f == 2 || f == 12 || f == shot.wait - 3) await decode();
      }
      if (shot.lay != null || shot.at != null) {
        final StartWelcomeState w = tester.state(find.byType(StartWelcome));
        // By way of every moment before it, as the phone goes.
        for (double k = 0; k < (shot.lay ?? 1); k += 0.05) {
          w.lay.value = k;
          await tester.pump(const Duration(milliseconds: 60));
        }
        w.lay.value = shot.lay ?? 1;
        for (double k = 0; k < (shot.at ?? 0); k += 0.05) {
          w.at.value = k;
          await tester.pump(const Duration(milliseconds: 60));
        }
        w.at.value = shot.at ?? 0;
        await tester.pump(const Duration(milliseconds: 16));
        if (w.at.value >= 1) {
          await decode();
          for (int f = 0; f < 50; f++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }
      }
      if (shot.hold) {
        final TestGesture finger = await tester.startGesture(
          tester.getCenter(find.byKey(const ValueKey('start-hold'))),
        );
        for (int f = 0; f < 70; f++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        addTearDown(finger.removePointer);
      }
      if (shot.tap case final String key) {
        await tester.tap(find.byKey(ValueKey(key)));
        for (int f = 0; f < 16; f++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      // Said, or a page out of its room would pass for a page.
      final Object? wrong = tester.takeException();
      if (wrong != null) debugPrint('WRONG $phone ${shot.name}: $wrong');
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '$out/${phones.length > 1 ? '$phone/' : ''}${shot.name}.png',
        ),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 8));
      debugDisableShadows = true;
      debugDefaultTargetPlatformOverride = null;
      view.reset();
      tester.platformDispatcher.clearAllTestValues();
      Subscription.useForTest(before);
    });
  }
}
