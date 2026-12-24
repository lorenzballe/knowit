import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/explore/catalogue.dart';
import 'package:astuto/explore/daily_rows.dart';
import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/explore/explore_event.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/widgets/explore/explore_engine.dart';

/// The themed rows the live document (remote/explore.json) puts on an
/// iPhone's Explore on each of 14 days running.
List<List<String>> _fortnight({required int build}) {
  final Map<String, Object?> part =
      jsonDecode(File('remote/explore.json').readAsStringSync())
          as Map<String, Object?>;
  final List<ExploreSection> sections = [
    for (final Object? s in part['sections']! as List)
      ExploreSection.fromJson(s! as Map<String, Object?>),
  ];
  return [
    for (var i = 0; i < 14; i++)
      () {
        final DateTime day = DateTime(2026, 12, 8 + i);
        final RemoteContext who = RemoteContext(
          platform: 'ios',
          build: build,
          language: 'it',
          plus: false,
          daysSinceInstall: 10,
          now: day,
        );
        bool reaches(ExploreSection s) =>
            kExploreBlocks.containsKey(s.block) &&
            !isReplaced(s) &&
            Audience.allows(s.audience, who, salt: s.id);
        return [
          for (final ExploreSection s in dayPage(
            sections,
            part,
            day,
            goalPicked: true,
            shown: reaches,
          ))
            if (kDailyPool.contains(s.block) && reaches(s)) s.block,
        ];
      }(),
  ];
}

/// How many themed rows a day the live document asks for; the app's own
/// three where it says nothing.
int get _each {
  final Map<String, Object?> part =
      jsonDecode(File('remote/explore.json').readAsStringSync())
          as Map<String, Object?>;
  final Object? rota = part['rota'];
  final Object? n = rota is Map ? rota['perDay'] : null;
  return n is int ? n : perDay;
}

void main() {
  for (final int build in [70, 0]) {
    test('14 days running (build $build): every themed row its fair share, '
        'never two days running', () {
      final List<List<String>> days = _fortnight(build: build);
      final Map<String, int> times = {};
      for (final List<String> d in days) {
        expect(d.length, _each);
        expect(d.toSet().length, d.length);
        for (final String b in d) {
          times[b] = (times[b] ?? 0) + 1;
        }
      }
      // As evenly as the places allow: at three a day, 42 over 13 rows,
      // none more than four times in a fortnight.
      final int fair = (14 * _each / kDailyPool.length).ceil();
      for (final MapEntry<String, int> e in times.entries) {
        expect(e.value, lessThanOrEqualTo(fair), reason: e.key);
      }
      expect(times['debates'] ?? 0, lessThanOrEqualTo(fair));
      for (var i = 1; i < days.length; i++) {
        expect(
          days[i].toSet().intersection(days[i - 1].toSet()),
          isEmpty,
          reason: 'day $i repeats a row of the day before',
        );
      }
    });
  }

  test('a build that did not read is not taken for an old one', () {
    final RemoteContext unknown = RemoteContext(
      platform: 'ios',
      build: 0,
      language: 'it',
      plus: false,
      daysSinceInstall: 10,
      now: DateTime(2026, 12, 18),
    );
    expect(
      Audience.allows({
        'all': [
          {
            'platforms': ['ios'],
          },
          {'maxBuild': 54},
        ],
      }, unknown),
      isFalse,
    );
  });

  test('a row the page places is passed over without turning the rota', () {
    for (var i = 0; i < 14; i++) {
      final DateTime day = DateTime(2026, 12, 8 + i);
      final DateTime next = day.add(const Duration(days: 1));
      final List<String> a = dailyBlocks(day, skip: {'debates'});
      final List<String> b = dailyBlocks(next);
      expect(a.toSet().intersection(b.toSet()), isEmpty);
    }
  });
}
