import 'package:flutter/material.dart';

import '../data/reader_profile.dart' show ReaderProfile;
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../screens/loves_screen.dart';
import '../screens/mix_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'subject_icon.dart';
import 'ui.dart';

/// The subjects the reader loves, on Profile under Your topics: the three
/// in their colours, in the order they were picked, or a line inviting
/// some; the whole block opens the page that changes them, the first run's
/// own page with a way back and Save (LovesScreen).
///
/// The first run asks for them once, and says they can be changed here; a
/// reader who skipped finds the question again here, never asked of them
/// again anywhere else.
class ProfileLoves extends StatelessWidget {
  const ProfileLoves({super.key, required this.app});

  final AppState app;

  /// The subjects that can be loved: those in the reader's mix, as Your
  /// topics and the fine-tuning have left it — a subject left out of the
  /// mix is never dealt, and loving it would change nothing.
  static Set<String> offeredOf(AppState app) => {
    for (final MixSubject s in kMixSubjects)
      if (app.pickedTopics.contains(s.key) &&
          (app.topicWeights.isEmpty ||
              (app.topicWeights[s.key] ?? 0) > ReaderProfile.floor))
        s.key,
  };

  Future<void> _open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (route) => ScreenView(
        name: 'loves',
        child: LovesScreen(
          editing: true,
          initial: app.lovedTopics,
          offered: offeredOf(app),
          onBack: () => Navigator.of(route).pop(),
          onDone: (loved) async {
            await app.setLoved(loved, by: 'profile');
            if (route.mounted) Navigator.of(route).pop();
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final l = context.l10n;
      final Set<String> offered = offeredOf(app);
      final List<MixSubject> loved = [
        for (final String key in app.lovedTopics)
          if (offered.contains(key))
            ?kMixSubjects.where((s) => s.key == key).firstOrNull,
      ];
      return Semantics(
        container: true,
        button: true,
        label: l.lovesProfileTitle,
        hint: l.edit,
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('profile-loves'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _open(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Eyebrow(l.lovesProfileTitle)),
                  const SizedBox(width: 12),
                  Text(
                    l.edit,
                    style: AppText.body(
                      size: 12.5,
                      weight: FontWeight.w500,
                      color: context.p.link,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              if (loved.isEmpty)
                Text(
                  l.lovesProfileNone,
                  key: const ValueKey('profile-loves-none'),
                  style: AppText.body(
                    size: 13.5,
                    height: 1.4,
                    color: context.p.inkMuted,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  // As Your topics draws a subject in the mix: its colour,
                  // its mark and its name, here only the loved ones, in
                  // the order they were picked.
                  children: [
                    for (final MixSubject subject in loved)
                      Container(
                        key: ValueKey('profile-love-${subject.key}'),
                        padding: const EdgeInsets.fromLTRB(10, 9, 13, 9),
                        decoration: BoxDecoration(
                          color: subject.color,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SubjectIcon(
                              subject: subject.name,
                              size: 14,
                              ink: inkOn(subject.color),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l.subjectOf(subject.name),
                              style: AppText.body(
                                size: 12.5,
                                weight: FontWeight.w600,
                                color: inkOn(subject.color),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      );
    },
  );
}
