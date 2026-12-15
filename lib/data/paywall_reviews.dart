/// Readers' reviews the paywall quotes, as left on Google Play.
///
/// Every entry is quoted only as written (or translated, with [original]
/// naming the language it was written in), with its real star rating and
/// the reviewer's first name and initial.
class PaywallReview {
  const PaywallReview({
    required this.stars,
    required this.quote,
    required this.name,
    this.original,
    this.placeholder = false,
  });

  final int stars;
  final String quote;

  /// "First L."
  final String name;

  /// The language code the review was written in, when it is shown
  /// translated; null when shown as written.
  final String? original;

  /// A stand-in to see the layout. Never shown in a release build.
  final bool placeholder;
}

// PLACEHOLDER — replace with real Google Play reviews before release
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
