/// The reader's notes, all of them: each card's question over what the
/// reader wrote on it, the note written last first. A tap opens the card's
/// own page, where its note is changed or taken away, the other noted cards
/// a swipe away.
library;

import 'package:flutter/material.dart';

import '../analytics.dart';
import '../data/pill_bank.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/fanned.dart';
import '../widgets/fit_text.dart';
import '../widgets/subject_icon.dart';
import '../widgets/quick_return.dart' show BackHeaderPage;
import '../widgets/ui.dart' show BackCircle, ScreenView;
import 'pill_detail_screen.dart';
import '../widgets/balanced_text.dart' show countsHeld;

class NotesScreen extends StatelessWidget implements NamedScreen {
  const NotesScreen({super.key, required this.app});

  final AppState app;

  static Future<void> open(BuildContext context, AppState app) {
    Analytics.capture('notes opened', {'notes': app.notedIds.length});
    return Navigator.of(context)
        .push(AstuteRoute<void>(builder: (_) => NotesScreen(app: app)));
  }

  @override
  String get screenName => 'notes';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return ScreenView(
      name: 'notes',
      child: Scaffold(
        backgroundColor: p.surface,
        body: SafeArea(
          top: false,
          bottom: false,
          child: ListenableBuilder(
            listenable: app,
            builder: (context, _) {
              final List<Pill> cards = [
                for (final String id in app.notedIds)
                  if (PillBank.byId(id) case final Pill pill) pill,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: BackHeaderPage(
                      side: 20,
                      header: Row(
                        children: [
                          BackCircle(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          const Gap.across(12),
                          Expanded(
                            child: FitText(
                              l.notesTitle,
                              maxLines: 1,
                              minSize: 20,
                              style: AppText.display(
                                size: 27,
                                weight: FontWeight.w600,
                                height: 1,
                                spacing: -0.8,
                                color: p.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      builder: (context, top) => cards.isEmpty
                          // An empty page said as the saved shelf says its
                          // own: a filled mark in the middle of the room,
                          // what goes here under it, not a grey line at the
                          // top of an empty screen.
                          ? Pad(
                              padding: EdgeInsets.fromLTRB(32, top, 32, 0),
                              child: Center(
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Fanned.cards(
                                        Icons.edit_rounded,
                                        left: const Color(0xFFFF7A1A),
                                        right: const Color(0xFFFF2D6B),
                                        front: const Color(0xFFFFE600),
                                        ink: const Color(0xFF17130A),
                                      ),
                                      const Gap(22),
                                      Text(
                                        l.notesEmpty,
                                        key: const ValueKey('notes-empty'),
                                        textAlign: TextAlign.center,
                                        style: AppText.body(
                                          size: 16,
                                          height: 1.5,
                                          color: p.inkMuted,
                                        ),
                                      ),
                                      // A touch above the middle, where the
                                      // eye lands.
                                      const Gap(64),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: margins(context, EdgeInsets.fromLTRB(
                                20,
                                top + 18,
                                20,
                                40,
                              )),
                              itemCount: cards.length,
                              separatorBuilder: (_, _) =>
                                  const Gap(10),
                              itemBuilder: (context, i) => _NoteRow(
                                key: ValueKey('note-row-${cards[i].id}'),
                                pill: cards[i],
                                note: app.noteOn(cards[i].id) ?? '',
                                onTap: () => Navigator.of(context).push(
                                  AstuteRoute<void>(
                                    builder: (_) => PillDetailScreen(
                                      pill: cards[i],
                                      app: app,
                                      among: cards,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A note: its card's subject and question, and what the reader wrote.
class _NoteRow extends StatelessWidget {
  const _NoteRow({
    super.key,
    required this.pill,
    required this.note,
    required this.onTap,
  });

  final Pill pill;
  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final TopicStyle? style = kTopics[topicKeyForName(pill.topic) ?? ''];
    // The subject's own colour, walked darker on paper where it is pale:
    // its ink (white on most) was lost on the raised white card, mark and
    // rule both.
    final Color? accent = style == null
        ? null
        : legibleOn(style.color, p.surfaceRaised);
    return Material(
      color: p.surfaceRaised,
      borderRadius: rounded(16),
      child: InkWell(
        borderRadius: rounded(16),
        onTap: onTap,
        child: Pad(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (style != null) ...[
                    SubjectIcon(
                      subject: style.name,
                      size: 14,
                      ink: accent!,
                    ),
                    const Gap.across(6),
                  ],
                  Expanded(
                    child: Text(
                      l.subjectOf(pill.topic).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label(
                        size: 12,
                        weight: FontWeight.w700,
                        spacing: 1.1,
                        color: p.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(6),
              Text(
                countsHeld(pill.question),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 14.5,
                  weight: FontWeight.w700,
                  height: 1.3,
                  color: p.ink,
                ),
              ),
              const Gap(10),
              Container(
                padding: margins(context, const EdgeInsets.only(left: 12)),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: style == null
                          ? p.lineStrong
                          : accent!,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  note,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 14, height: 1.4, color: p.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
