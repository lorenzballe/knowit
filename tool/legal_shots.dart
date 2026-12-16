// Photographs the four places a subscription can be started — the paywall,
// the first run's offer and the first week's and month's pages — with the
// store's plans on sale, so the words beside each button (price, period,
// free days, renewal, how to cancel, the terms) can be read as a reader
// reads them.
//
//   LEGAL_SHOTS=/some/dir flutter test tool/legal_shots.dart --update-goldens

// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/screens/paywall_screen.dart';
import 'package:astuto/state/app_state.dart';
import 'package:astuto/state/first_offers.dart';
import 'package:astuto/sync/subscription.dart';
import 'package:astuto/theme.dart';

import '../test/explore/core_harness.dart' show loadFonts;

final String _out = Platform.environment['LEGAL_SHOTS'] ?? 'shots/legal';

const Size _size = Size(402, 874);
const EdgeInsets _insets = EdgeInsets.only(top: 62, bottom: 34);
const double _ratio = 3;

Offering _onSale(Locale locale) {
  final bool it = locale.languageCode == 'it';
  const context = PresentedOfferingContext('default', null, null);
  final year = Package(
    r'$rc_annual',
    PackageType.annual,
    StoreProduct(
      'com.astuto.app.plus.yearly',
      'Astute+',
      'Astute+',
      29.99,
      it ? '29,99 €' : '€29.99',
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
  final month = Package(
    r'$rc_monthly',
    PackageType.monthly,
    StoreProduct(
      'com.astuto.app.plus.monthly',
      'Astute+',
      'Astute+',
      3.99,
      it ? '3,99 €' : '€3.99',
      'EUR',
    ),
    context,
  );
  return Offering(
    'default',
    '',
    const {},
    [year, month],
    annual: year,
    monthly: month,
  );
}

Future<void> _settle(WidgetTester tester, [int frames = 24]) async {
  for (int f = 0; f < frames; f++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

void main() {
  setUpAll(() async {
    await loadFonts();
    PillBank.fetch = (url) async => null;
    Remote.fetch = (url) async => null;
  });

  final Subscription before = Subscription.instance;

  Future<AppState> phone(WidgetTester tester, Locale locale) async {
    final view = tester.view;
    view.physicalSize = _size * _ratio;
    view.devicePixelRatio = _ratio;
    view.padding = FakeViewPadding(
      top: _insets.top * _ratio,
      bottom: _insets.bottom * _ratio,
    );
    view.viewPadding = view.padding;
    tester.platformDispatcher.localesTestValue = [locale];
    tester.platformDispatcher.localeTestValue = locale;
    addTearDown(() {
      view.reset();
      tester.platformDispatcher.clearLocalesTestValue();
      tester.platformDispatcher.clearLocaleTestValue();
      Subscription.useForTest(before);
      Remote.reset();
    });
    Subscription.useForTest(
      Subscription(keyOverride: '')
        ..answerForTest(offering: _onSale(locale))
        ..holdForTest(null),
    );
    SharedPreferences.setMockInitialValues({
      'knowit.onboarded': true,
      'knowit.plus': false,
    });
    final AppState app = AppState(
      hasPermission: () async => true,
      askPermission: () async => true,
      arm: (_) async {},
      disarm: () async {},
      pushWidget: (_) async {},
    );
    await app.init();
    return app;
  }

  Future<void> shoot(
    WidgetTester tester,
    Locale locale,
    String name,
    Widget Function(AppState) home, {
    Brightness brightness = Brightness.dark,
  }) async {
    final AppState app = await phone(tester, locale);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(brightness),
        debugShowCheckedModeBanner: false,
        home: home(app),
      ),
    );
    await _settle(tester);
    await expectLater(
      find.byType(MaterialApp).first,
      matchesGoldenFile('$_out/$name-${locale.languageCode}.png'),
    );
    await tester.pumpWidget(const SizedBox());
  }

  for (final Locale locale in const [Locale('en'), Locale('it'), Locale('de')]) {
    testWidgets('paywall ${locale.languageCode}', (tester) async {
      await shoot(
        tester,
        locale,
        'paywall',
        (app) => PaywallScreen(app: app, source: 'see the plans'),
      );
    });
    testWidgets('trial offer ${locale.languageCode}', (tester) async {
      await shoot(
        tester,
        locale,
        'trial-offer',
        (app) => TrialOfferScreen(app: app, onDone: () {}),
      );
    });
    testWidgets('first week ${locale.languageCode}', (tester) async {
      await shoot(
        tester,
        locale,
        'first-week',
        (app) => FirstOfferScreen(
          app: app,
          which: FirstOffer.week,
          numbers: FirstOfferNumbers.sample(FirstOffer.week),
          preview: true,
        ),
      );
    });
  }
}
