import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/share_targets.dart';

void main() {
  testWidgets('Copy link says Copied for a moment, then Copy link again', (
    tester,
  ) async {
    final List<String> copied = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    shareCanOpen = (_) async => false;
    resetShareApps();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAstutoTheme(Brightness.dark),
        home: Scaffold(
          body: ShareTargets(
            message: 'Look\nhttps://astutetheapp.com/c/x',
            link: 'https://astutetheapp.com/c/x',
            onMore: () async {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Copy link'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('share-target-copy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(copied, ['https://astutetheapp.com/c/x']);
    expect(find.text('Copied'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.pump(kCopiedFor);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Copied'), findsNothing);
    expect(find.text('Copy link'), findsOneWidget);
    // Again, and again it comes back.
    await tester.tap(find.byKey(const ValueKey('share-target-copy')));
    await tester.pump();
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Copy link'), findsOneWidget);
  });

  test('every app opens with the message, its link in it', () {
    for (final app in [ShareApp.whatsapp, ShareApp.messages, ShareApp.telegram]) {
      expect(
        Uri.decodeComponent(shareAppUri(app, 'Hi https://a.b/c').toString()),
        contains('Hi https://a.b/c'),
      );
    }
  });
}
