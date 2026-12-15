/// A story among Today's cards.
///
/// Some days, never more than one card of the five, one of Today's cards
/// is a true story written to be played ([StoryScene]): its front is a
/// cover (the story's first frame, its title, "Story · n frames"), a tap
/// plays it full screen in the story player, and playing it to its end
/// counts the card read.
///
/// The dealer is not changed for it: a day dealt on the phone is dealt as
/// always, then [withDayStory] swaps one card dealt at random (never one of
/// the reader's own, never the card about where they live) for an unread
/// story from a subject the reader kept on, on the days [storyDayOn]
/// allows. A card that is a story in a deck dealt any other way (the
/// server's, a day restored) is shown as one all the same ([dayStoryId]).
library;

import 'daily.dart' show Deal;
import 'pill_bank.dart';
import 'pills_repository.dart' show dealableOn;
import 'topics.dart' show kTopics;
import '../models/pill.dart';

/// One day in [kStoryDayEvery] has a story among its cards.
const int kStoryDayEvery = 3;

/// Whether [date] is a day with a story among its cards: the same for
/// every reader, decided by the date alone.
bool storyDayOn(DateTime date) {
  final int n = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(2026)).inDays;
  return n % kStoryDayEvery == 0;
}

/// Whether [p] is told as a story, a frame at a time.
bool isStoryCard(Pill p) => p.scene is StoryScene;

/// The one card of [deck] shown as a story: the first written to be
/// played, or none.
String? dayStoryId(List<Pill> deck) {
  for (final Pill p in deck) {
    if (isStoryCard(p)) return p.id;
  }
  return null;
}

/// [deal], with one of its cards swapped for a story on a day that has one.
///
/// The story is one the reader has not read ([exclude]), from a subject
/// they kept on ([topics], by key; all when null), dealable on [date]. It takes the
/// place of the last card dealt at random; on a day with none, the deal
/// stands. A deal that already holds a story keeps it and gets no other.
Deal withDayStory(
  Deal deal,
  DateTime date, {
  Set<String> exclude = const {},
  Set<String>? topics,
  Iterable<Pill>? pool,
}) {
  if (!storyDayOn(date) || deal.cards.isEmpty) return deal;
  if (dayStoryId(deal.cards) != null) return deal;
  final Set<String> dealt = {for (final Pill p in deal.cards) p.id};
  // The reader's subjects are keys; a card names its subject.
  final Set<String>? kept = topics == null
      ? null
      : {for (final String key in topics) ?kTopics[key]?.name};
  final List<Pill> stories = [
    for (final Pill p in pool ?? PillBank.cards)
      if (isStoryCard(p) &&
          !exclude.contains(p.id) &&
          !dealt.contains(p.id) &&
          (kept == null || kept.contains(p.topic)) &&
          dealableOn(p, date))
        p,
  ];
  if (stories.isEmpty) return deal;
  int slot = -1;
  for (int i = deal.cards.length - 1; i >= 0; i--) {
    final Pill p = deal.cards[i];
    if (!deal.own.contains(p.id) && p.id != deal.local?.id) {
      slot = i;
      break;
    }
  }
  // A day all the reader's own (Astute+): the story takes the last of
  // them, and is one of theirs, from a subject they keep.
  bool mine = false;
  if (slot < 0) {
    for (int i = deal.cards.length - 1; i >= 0 && slot < 0; i--) {
      if (deal.cards[i].id != deal.local?.id) slot = i;
    }
    mine = true;
  }
  if (slot < 0) return deal;
  final int seed =
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      86400000;
  final Pill story = stories[seed % stories.length];
  return Deal(
    cards: [...deal.cards]..[slot] = story,
    own: mine
        ? {
            ...deal.own.difference({deal.cards[slot].id}),
            story.id,
          }
        : deal.own,
    local: deal.local,
  );
}
