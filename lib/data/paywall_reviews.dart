/// Readers' reviews the paywall quotes, as left on a store: the server's
/// (`reviews` in remote/paywall.json, PaywallRemote.reviews), of which there
/// are none until there are real ones.
///
/// Every entry is quoted only as written (or translated, with [original]
/// naming the language it was written in), with its real star rating and
/// the reviewer's first name and initial.
class PaywallReview {
  const PaywallReview({
    required this.stars,
    required this.quote,
    required this.name,
    this.store = 'google',
    this.original,
    this.placeholder = false,
  });

  final int stars;
  final String quote;

  /// "First L."
  final String name;

  /// The store it was left on, `apple` or `google`, named under it. Each is
  /// shown on that store's own phones, and all of them on the web: Apple
  /// takes no app that names another store.
  final String store;

  /// The language code the review was written in, when it is shown
  /// translated; null when shown as written.
  final String? original;

  /// A stand-in to see the layout. Never shown in a release build.
  final bool placeholder;
}

// PLACEHOLDER — never shown in a release build: the real ones come from the
// server.
const List<PaywallReview> kPaywallReviews = [
  PaywallReview(
    stars: 5,
    quote: 'Placeholder review text: a short line about the daily cards.',
    name: 'Reader A.',
    original: 'it',
    placeholder: true,
  ),
  PaywallReview(
    stars: 5,
    quote:
        'Placeholder review text: a second line, a little longer, to see '
        'how two lines sit.',
    name: 'Reader B.',
    placeholder: true,
  ),
  PaywallReview(
    stars: 4,
    quote: 'Placeholder review text: a third.',
    name: 'Reader C.',
    original: 'it',
    placeholder: true,
  ),
];
