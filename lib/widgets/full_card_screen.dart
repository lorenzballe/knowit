/// A card of the day on the whole screen (`present: full`,
/// lib/remote/today_plan.dart): opened from its cover, the card grows to
/// the screen on its own colour, is answered and turned there as on the
/// deck, and goes back to the deck read once its back has been reached.
///
/// A card whose face is a page (the bank's drawn cards, and the ones the
/// server publishes, lib/remote/remote_cards.dart) is the page here as on
/// the deck, and speaks to the app through the same bridge: its answer is
/// recorded once by the app's own road, its three words, Go deeper, a turn
/// it asks for, and its end. A page is the whole card, back and all, so a
/// stray tap does not turn it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/subject_icons.dart';
import '../data/topics.dart';
import '../state/music_sound.dart';

import '../l10n/l10n.dart';
import '../models/pill.dart';
import '../models/place.dart';
import '../theme.dart';
import 'flip_card.dart';
import 'deeper_sheet.dart';
import 'glass_round.dart';
import 'hard_ring.dart';
import 'pill_card.dart';
import 'source_foot.dart';
import 'web/page_messages.dart';
import 'web/page_turn.dart';
import 'web/web_card_page.dart';
import 'web/web_surface.dart';

/// Opens [pill] on the whole screen; true once it was read there (its back
/// reached), false when it was closed before.
Future<bool> openFullCard(
  BuildContext context, {
  required Pill pill,
  required Answer? Function(String id) answerFor,
  required void Function(
    String id,
    String response,
    int? confidence,
    String? reason,
  )
  onAnswer,
  bool isReview = false,
  bool isOwn = false,
  Place? home,
  bool Function(String id)? isSaved,
  void Function(Pill pill)? onSave,
  void Function(Pill pill)? onShare,
  bool Function(String id)? isLiked,
  void Function(Pill pill)? onLike,
  void Function(String id, Reaction reaction)? onReact,
}) async {
  final bool? read = await Navigator.of(context).push<bool>(
    AstuteRouteBuilder<bool>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => FullCardScreen(
        pill: pill,
        answerFor: answerFor,
        onAnswer: onAnswer,
        isReview: isReview,
        isOwn: isOwn,
        home: home,
        isSaved: isSaved,
        onSave: onSave,
        onShare: onShare,
        isLiked: isLiked,
        onLike: onLike,
        onReact: onReact,
      ),
      transitionsBuilder: (_, animation, _, child) {
        final Animation<double> eased = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: eased,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1).animate(eased),
            child: child,
          ),
        );
      },
    ),
  );
  return read ?? false;
}

/// The card, on the whole screen.
class FullCardScreen extends StatefulWidget implements NamedScreen {
  const FullCardScreen({
    super.key,
    required this.pill,
    required this.answerFor,
    required this.onAnswer,
    this.isReview = false,
    this.isOwn = false,
    this.home,
    this.isSaved,
    this.onSave,
    this.onShare,
    this.isLiked,
    this.onLike,
    this.onReact,
  });

  final Pill pill;
  final Answer? Function(String id) answerFor;
  final void Function(
    String id,
    String response,
    int? confidence,
    String? reason,
  )
  onAnswer;
  final bool isReview;
  final bool isOwn;
  final Place? home;
  final bool Function(String id)? isSaved;
  final void Function(Pill pill)? onSave;
  final void Function(Pill pill)? onShare;
  final bool Function(String id)? isLiked;
  final void Function(Pill pill)? onLike;

  /// What the reader said the card did for them, on its page (Kit.react).
  final void Function(String id, Reaction reaction)? onReact;

  @override
  String get screenName => 'full card';

  @override
  State<FullCardScreen> createState() => _FullCardScreenState();
}

class _FullCardScreenState extends State<FullCardScreen> {
  bool _flipped = false;
  bool _answeredHere = false;

  /// Whether the back has been reached once: the card is read.
  bool _read = false;

  Pill get pill => widget.pill;

  /// Whether the card is drawn by its page here, which then is the whole
  /// card: it turns itself, and only when it asks to.
  bool _page = false;

  @override
  void initState() {
    super.initState();
    _page = pill.hasPage && WebSurfaces.available;
    // A page that asks nothing is read as soon as it is open: there is no
    // answer to wait for, and its back is its own.
    if (_page && !pill.asksSomething) _read = true;
  }

  /// The card's page while it is open here, made once the card's size is
  /// known, let go when the screen closes.
  WebCardPage? _webPage;
  Size _pageSize = Size.zero;

  @override
  void dispose() {
    _webPage?.dispose();
    super.dispose();
  }

  /// The page of the card at [size]: made the first time, told of a new
  /// size after. Shown at once: the card is in front of the reader.
  WebCardPage? _pageAt(BuildContext context, Size size) {
    if (!_page || size.isEmpty) return _webPage;
    final PageEnv env = _envFor(context, size);
    if (_webPage == null) {
      _webPage = WebCardPage(pill, env, held: true)..show();
    } else if (size != _pageSize) {
      _webPage!.update(env);
    }
    _pageSize = size;
    return _webPage;
  }

  /// Where the page is shown, as the deck tells its own (PillCardStack).
  PageEnv _envFor(BuildContext context, Size size) => PageEnv(
    dark: context.p.isDark,
    language: Localizations.localeOf(context).languageCode,
    calm: MediaQuery.disableAnimationsOf(context),
    sound: MusicSound.on.value,
    touch: pill.web?.touch ?? WebTouch.taps,
    platform: kIsWeb
        ? 'web'
        : defaultTargetPlatform == TargetPlatform.android
        ? 'android'
        : 'ios',
    size: size,
    corner: kCardCorner,
    subject: PageSubject(
      key: topicKeyForName(pill.topic) ?? '',
      name: context.l10n.subjectOf(pill.topic),
      colour: pill.color,
      ink: pill.ink,
      icon: kSubjectIcons[pill.topic] ?? '',
    ),
    past: switch (widget.answerFor(pill.id)) {
      null => null,
      Answer() when !pill.isGraded => 'said',
      final Answer a => pill.challenge.accepts(a.response) ? 'right' : 'wrong',
    },
    sure: SureAsk.of(pill),
    turns: kCardTurnMs.value > 0,
    foot: sourceFoot.name,
    deeper: context.l10n.deeperTitle,
    hard: HardRing.pageOf(context, pill),
  );

  /// What the page asks of the card, through the kit's bridge.
  void _fromPage(PageMessage message) {
    if (!mounted) return;
    switch (message) {
      case final PageAnswer answer:
        if (widget.answerFor(pill.id) != null && !widget.isReview) {
          // Answered before: the first answer stands.
          setState(() => _read = true);
          return;
        }
        if (_answeredHere) return;
        final String? response = pageResponse(pill.challenge, answer);
        if (response == null) return;
        if (pill.isGraded && !pill.challenge.accepts(response)) {
          HapticFeedback.lightImpact();
        } else {
          HapticFeedback.mediumImpact();
        }
        widget.onAnswer(
          pill.id,
          response,
          answer.sure == null ? null : nearestConfidence(answer.sure!),
          null,
        );
        setState(() {
          _answeredHere = true;
          _read = true;
        });
      case PageFlip():
        setState(() {
          _flipped = !_flipped;
          _read = true;
        });
      case PageReact(:final reaction):
        widget.onReact?.call(pill.id, reaction);
      case PageDeeper():
        GoDeeper.open?.call(context, pill);
      case PageDone():
        setState(() => _read = true);
      default:
        break;
    }
  }

  /// A tap on the card turns it, as on the deck: a card that asks turns
  /// once it is answered, never on a stray tap; a page, never. A card whose
  /// page did not come is read, as on the deck.
  void _tap() {
    final bool lost = _webPage?.failed ?? false;
    if (_page && !lost) return;
    final bool mustAnswer =
        widget.answerFor(pill.id) == null || widget.isReview;
    if (pill.asksSomething && !lost && mustAnswer && !_answeredHere) return;
    HapticFeedback.selectionClick();
    _webPage?.settle();
    setState(() {
      _flipped = !_flipped;
      if (_flipped) _read = true;
    });
  }

  void _answer(String response, int? confidence, String? reason) {
    if (pill.isGraded && !pill.challenge.accepts(response)) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    widget.onAnswer(pill.id, response, confidence, reason);
    setState(() {
      _answeredHere = true;
      _flipped = true;
      _read = true;
    });
  }

  void _close() => Navigator.of(context).pop(_read);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Color ground = pill.color;
    final Color ink = pill.ink;
    final bool light =
        ThemeData.estimateBrightnessForColor(ground) == Brightness.light;
    final Answer? given = widget.answerFor(pill.id);
    final bool saved = widget.isSaved?.call(pill.id) ?? false;
    final bool liked = widget.isLiked?.call(pill.id) ?? false;
    final bool canAnswer = given == null || widget.isReview || _answeredHere;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: PopScope<bool>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close();
        },
        child: Material(
          key: ValueKey('full-card-${pill.id}'),
          color: ground,
          child: SafeArea(
            child: Column(
              children: [
                Pad(
                  padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        const Spacer(),
                        GlassRound(
                          symbol: GlassRound.close,
                          label: l.closeLabel,
                          onPressed: _close,
                          fallback: Semantics(
                            button: true,
                            label: l.closeLabel,
                            child: GestureDetector(
                              key: const ValueKey('full-card-close'),
                              behavior: HitTestBehavior.opaque,
                              onTap: _close,
                              child: SizedBox.square(
                                dimension: 44,
                                child: Center(
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ink.withValues(alpha: 0.12),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 19,
                                      color: ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Pad(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                    child: GestureDetector(
                      key: const ValueKey('full-card-face'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _tap,
                      child: LayoutBuilder(
                        builder: (context, box) => FlipCard(
                          showBack: _flipped,
                          front: PillCard(
                            pill: pill,
                            page: _pageAt(context, box.biggest),
                            flipped: false,
                            isReview: widget.isReview,
                            isOwn: widget.isOwn,
                            home: widget.home,
                            given: given,
                            saved: saved,
                            onSave: widget.onSave == null
                                ? null
                                : () => setState(() => widget.onSave!(pill)),
                            liked: liked,
                            onLike: widget.onLike == null
                                ? null
                                : () => setState(() => widget.onLike!(pill)),
                            onShare: widget.onShare == null
                                ? null
                                : () => widget.onShare!(pill),
                            onAnswer: canAnswer ? _answer : null,
                            onPageMessage: _fromPage,
                          ),
                          back: PillCard(
                            pill: pill,
                            flipped: true,
                            isReview: widget.isReview,
                            isOwn: widget.isOwn,
                            home: widget.home,
                            given: given,
                            saved: saved,
                            onSave: widget.onSave == null
                                ? null
                                : () => setState(() => widget.onSave!(pill)),
                            liked: liked,
                            onLike: widget.onLike == null
                                ? null
                                : () => setState(() => widget.onLike!(pill)),
                            onShare: widget.onShare == null
                                ? null
                                : () => widget.onShare!(pill),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Read, the way back to the day, said: the card goes on.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: _read
                      ? Pad(
                          key: const ValueKey('full-card-on'),
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                          child: SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: FilledButton(
                              key: const ValueKey('full-card-continue'),
                              style: FilledButton.styleFrom(
                                backgroundColor: ink,
                                foregroundColor: ground,
                                shape: const StadiumBorder(),
                                textStyle: AppText.body(
                                  size: 16,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              onPressed: _close,
                              child: Text(l.todayFullContinue),
                            ),
                          ),
                        )
                      : const Gap(14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
