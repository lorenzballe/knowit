/// Cards laid over the bank: the ones the server published since the build
/// (lib/remote/remote_cards.dart), new or in place of the bank's own.
///
/// The bank ([PillBank]) reads its layer through [PillBank.layerSource] at
/// every question, and starts its lists again whenever the layer is a
/// different one, so a card the server publishes answers by id the moment
/// the document that names it is taken up, everywhere an id is looked up:
/// a day played by hand, a shelf of Explore, a saved card, an answer.
library;

import 'package:flutter/foundation.dart';

import '../models/pill.dart';

@immutable
class CardLayer {
  const CardLayer({
    this.added = const {},
    this.replaced = const {},
    this.kept = const {},
    this.dealt = const {},
  });

  /// Cards the bank does not have, by id, in the order published. Each
  /// answers by id and is among the cards a reader has met ([PillBank.live]);
  /// it is dealt only when [dealt] names it.
  final Map<String, Pill> added;

  /// The bank's cards as the server rewrote them, by id: each takes the
  /// place of the bank's own wherever it is, in the same place in every list.
  final Map<String, Pill> replaced;

  /// Cards the server published once and no longer does: they still open
  /// where a reader kept them, and are never dealt or offered again, as a
  /// card retired from the bank.
  final Map<String, Pill> kept;

  /// Which of [added] join the deal, among the bank's own.
  final Set<String> dealt;

  static const CardLayer empty = CardLayer();

  bool get isEmpty => added.isEmpty && replaced.isEmpty && kept.isEmpty;
}
