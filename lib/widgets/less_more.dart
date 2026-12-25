// "Less like this" and "more like this", on screen: the once-only hint that
// a card can be dragged down, the note that says what the drag did (and
// takes it back), "we got it" after a few, and the weekly suggestion under
// the finished day. The counting is AppState's (lib/state/less_more.dart);
// the looks are the approved round five (lib/retention/retention_v5.dart).
import 'dart:async' show Timer;
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/genre_names.dart';
import '../data/genres.dart';
import '../data/topics.dart';
import '../l10n/l10n.dart';
import '../remote/knobs.dart';
import '../screens/mix_screen.dart' show kMixSubjects;
import '../screens/tune_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'subject_icon.dart';
import 'ui.dart';

/// A subject's colour and name by topic key.
Color subjectColour(String key) =>
    kTopics[key]?.color ?? const Color(0xFF888888);

String _subjectName(BuildContext context, String key) =>
    context.l10n.subjectName(key);

/// A subject's own mark on a rounded square of its colour.
class SubjectTile extends StatelessWidget {
  const SubjectTile({super.key, required this.subject, this.size = 32});

  /// Topic key.
  final String subject;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color c = subjectColour(subject);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: SubjectIcon(
        subject: kTopics[subject]?.name ?? subject,
        size: size * 0.56,
        ink: inkOn(c),
      ),
    );
  }
}

// ── The hint, once ──────────────────────────────────────────────────────

/// The deck with the hint over it while [hint] is there. The hint leaves the
/// moment a finger lands on the card and comes back if the card is let go
/// of untried: it stands still while the card moves (owner, 22 December
/// 2026). The deck keeps its place
/// in the tree with or without a hint, so a card on its way down is not
/// built again as the hint goes.
class LessHintOver extends StatefulWidget {
  const LessHintOver({super.key, required this.hint, required this.child});

  final Widget? hint;
  final Widget child;

  @override
  State<LessHintOver> createState() => _LessHintOverState();
}

class _LessHintOverState extends State<LessHintOver> {
  bool _held = false;
  Timer? _back;

  void _hold(bool held) {
    _back?.cancel();
    if (held) {
      if (widget.hint != null && !_held) setState(() => _held = true);
      return;
    }
    if (!_held) return;
    // Once the card has sprung back to its place.
    _back = Timer(const Duration(milliseconds: 520), () {
      if (mounted) setState(() => _held = false);
    });
  }

  @override
  void dispose() {
    _back?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.none,
    children: [
      Listener(
        onPointerDown: (_) => _hold(true),
        onPointerUp: (_) => _hold(false),
        onPointerCancel: (_) => _hold(false),
        child: widget.child,
      ),
      // It comes and goes softly: put away, it was gone between two frames.
      IgnorePointer(
        ignoring: _held || widget.hint == null,
        child: AnimatedOpacity(
          opacity: _held ? 0 : 1,
          duration: Duration(milliseconds: _held ? 110 : 260),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: widget.hint ?? const SizedBox.expand(),
          ),
        ),
      ),
    ],
  );
}

/// On the card's foot on the hint's day: the gesture small, a fingertip
/// going down, and two lines beside it. The question and its answers stay in
/// sight and to be tapped; it goes once the drag is tried or it is put away.
class LessHint extends StatefulWidget {
  const LessHint({super.key, required this.subject, required this.onDone});

  /// The shown card's subject, by topic key.
  final String subject;
  final VoidCallback onDone;

  @override
  State<LessHint> createState() => _LessHintState();
}

class _LessHintState extends State<LessHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              ExcludeSemantics(
                child: CustomPaint(
                  size: const Size(36, 56),
                  painter: _Gesture(_c, p.ink, p.surfaceRaised),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.lessHintTitle,
                        style: AppText.display(
                          size: 19,
                          spacing: -0.3,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l.lessHintBody(_subjectName(context, widget.subject)),
                        style: AppText.body(
                          size: 13.5,
                          height: 1.35,
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: l.lessHintOk,
                child: GestureDetector(
                  key: const ValueKey('less-hint-ok'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    widget.onDone();
                  },
                  child: SizedBox.square(
                    dimension: 52,
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: p.inkMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fingertip pressed, drawn down and lifted, its trail fading behind it.
class _Gesture extends CustomPainter {
  _Gesture(this.t, this.ink, this.ground) : super(repaint: t);

  final Animation<double> t;
  final Color ink;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    const double r = 14;
    final double x = size.width / 2, top = r + 1;
    // Press (0–.15), drag (.15–.7), lift and rest (.7–1).
    final double press = (t.value / 0.15).clamp(0.0, 1.0);
    final double drag = Curves.easeInOutCubic.transform(
      ((t.value - 0.15) / 0.55).clamp(0.0, 1.0),
    );
    final double alpha = press * (1 - ((t.value - 0.7) / 0.15).clamp(0.0, 1.0));
    if (alpha <= 0) return;
    final double y = top + (size.height - 2 * top) * drag;
    if (drag > 0) {
      final Rect trail = Rect.fromLTRB(x - 4, top, x + 4, y);
      canvas.drawRRect(
        RRect.fromRectAndRadius(trail, const Radius.circular(4)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ink.withValues(alpha: 0),
              ink.withValues(alpha: 0.35 * alpha),
            ],
          ).createShader(trail),
      );
    }
    canvas.drawCircle(
      Offset(x, y),
      r,
      Paint()..color = ink.withValues(alpha: alpha),
    );
    // The arrow inside the fingertip.
    final Paint stroke = Paint()
      ..color = ground.withValues(alpha: alpha)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(x, y - 5)
        ..lineTo(x, y + 5)
        ..moveTo(x - 4, y + 1)
        ..lineTo(x, y + 5)
        ..lineTo(x + 4, y + 1),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_Gesture old) => old.ink != ink || old.ground != ground;
}

// ── The note after a drag ───────────────────────────────────────────────

/// "Fewer Sport cards · From tomorrow · Undo": floating glass, the subject
/// named by its own tile and its undo in its colour.
class LessToast extends StatelessWidget {
  const LessToast({super.key, required this.subject, required this.onUndo});

  /// Topic key.
  final String subject;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final bool dark = p.isDark;
    final BorderRadius round = BorderRadius.circular(20);
    final Color ground = dark
        ? const Color(0xFF2A2A2C).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.82);
    final Color undo = legibleOn(
      subjectColour(subject),
      dark ? const Color(0xFF2A2A2C) : Colors.white,
      min: 3.6,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: round,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.35 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: round,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 6, 9),
            color: ground,
            child: Row(
              children: [
                SubjectTile(subject: subject, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.lessToast(_subjectName(context, subject)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      Text(
                        l.lessToastWhen,
                        style: AppText.body(size: 13, color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  child: GestureDetector(
                    key: const ValueKey('less-undo'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onUndo();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Text(
                        l.undo,
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w700,
                          color: undo,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── We got it ───────────────────────────────────────────────────────────

/// How many subjects stand in the fan on "we got it" (`less.fanCards`).
const RemoteNumber kLessFanCards = RemoteNumber(
  'less.fanCards',
  fallback: 9,
  min: 3,
  max: 15,
);

/// How large that fan's cards are, in percent (`less.fanPct`).
const RemoteNumber kLessFanPct = RemoteNumber(
  'less.fanPct',
  fallback: 100,
  min: 60,
  max: 140,
);

/// Whether "we got it" is on its way in, up, or being answered: each drag's
/// note may ask for it, and two at once left a second one under the first
/// (owner, 25 December 2026).
bool _understoodUp = false;

/// Opens "we got it" over the app when enough drags are in. Answered or
/// closed, the count starts again.
Future<void> showUnderstood(BuildContext context, AppState app) async {
  final plan = app.understood;
  if (plan == null || _understoodUp) return;
  _understoodUp = true;
  final bool? kept;
  try {
    // A later drag's note would lie over the page's buttons.
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    kept = await Navigator.of(context).push<bool>(
      PageRouteBuilder<bool>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => UnderstoodScreen(
          less: plan.less,
          before: plan.before,
          after: plan.after,
          wheel: plan.wheel,
        ),
        transitionsBuilder: (_, a, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
    await app.answerUnderstood(keep: kept == true);
  } finally {
    _understoodUp = false;
  }
  if (kept == false && context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TuneScreen(app: app, picked: app.pickedTopics),
      ),
    );
  }
}

/// "Less Psychology." The reader's subjects as the welcome's fan of cards,
/// the one thrown down in the middle: it sinks out of the row and goes dark
/// while the others stay lit. Under the title, the one fact: how many a
/// month from tomorrow, and how many until now.
class UnderstoodScreen extends StatelessWidget {
  const UnderstoodScreen({
    super.key,
    required this.less,
    required this.before,
    required this.after,
    required this.wheel,
  });

  /// Topic key.
  final String less;

  /// About how many of its cards a month brings, until now and from tomorrow.
  final int before;
  final int after;

  /// The subjects on the reader's wheel, by topic key.
  final List<String> wheel;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    const EdgeInsets side = EdgeInsets.symmetric(horizontal: 24);
    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Padding(
              padding: side,
              child: Align(
                alignment: Alignment.centerLeft,
                child: BackCircle(
                  onPressed: () => Navigator.of(context).pop(null),
                ),
              ),
            ),
            const SizedBox(height: 26),
            Padding(
              padding: side,
              child: Text(
                l.understoodLess(_subjectName(context, less)),
                key: const ValueKey('understood-title'),
                style: AppText.display(
                  size: 42,
                  height: 1.04,
                  spacing: -1.3,
                  color: p.ink,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: side,
              child: Text(
                l.understoodMonth(after, before),
                style: AppText.body(size: 17, height: 1.4, color: p.inkMuted),
              ),
            ),
            Expanded(
              child: ExcludeSemantics(
                child: _LessFan(less: less, wheel: wheel),
              ),
            ),
            Padding(
              padding: side,
              child: PrimaryButton(
                key: const ValueKey('understood-ok'),
                label: l.understoodOk,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              button: true,
              child: GestureDetector(
                key: const ValueKey('understood-mix'),
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(false),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    l.understoodChange,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

/// The fan: the wheel's subjects in the rainbow's order, [less] in the
/// middle. It opens from the middle, rests a moment whole, and then the
/// middle card goes down and out. With less motion, as it ends.
class _LessFan extends StatefulWidget {
  const _LessFan({required this.less, required this.wheel});

  final String less;
  final List<String> wheel;

  @override
  State<_LessFan> createState() => _LessFanState();
}

class _LessFanState extends State<_LessFan>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  )..forward();

  /// The subjects shown, each with its place from the middle one.
  late final List<({String key, int at})> _cards = _fan();

  List<({String key, int at})> _fan() {
    final List<String> ring = [
      for (final s in kMixSubjects)
        if (s.key == widget.less || widget.wheel.contains(s.key)) s.key,
    ];
    final int mid = ring.indexOf(widget.less);
    if (mid < 0) return [(key: widget.less, at: 0)];
    final int n = math.min(kLessFanCards.value, ring.length);
    return [
      for (int at = -((n - 1) ~/ 2); at <= n ~/ 2; at++)
        (key: ring[(mid + at) % ring.length], at: at),
    ];
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final double t = still ? 1 : _c.value;
          double part(double a, double b, Curve c) =>
              c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
          final double open = part(0, .42, Curves.easeOutCubic);
          final double down = part(.55, .95, Curves.easeInOutCubic);
          // The card's height: a good part of the room there is, and never
          // so large that three cards fill a narrow phone.
          final double h =
              math.min(box.maxHeight * .5, box.maxWidth * .4) *
              kLessFanPct.value /
              100;
          final double w = h * .72;
          final double r = h * 2.7;
          final double top = (box.maxHeight - h * 1.42) / 2;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final c in _cards)
                _card(
                  c.key,
                  angle: c.at * 9.4 * open * math.pi / 180,
                  // About the arc's own centre, far under the cards.
                  centre: Offset(box.maxWidth / 2, top + h / 2 + r),
                  radius: r - (c.at == 0 ? h * .42 * down : 0),
                  size: Size(w, h),
                  out: c.at == 0 ? down : 0,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(
    String key, {
    required double angle,
    required Offset centre,
    required double radius,
    required Size size,
    required double out,
  }) {
    final Palette p = context.p;
    final Color hue = subjectColour(key);
    final Color paper = Color.lerp(hue, p.surfaceRaised, out)!;
    final Color ink = Color.lerp(
      inkOn(hue),
      legibleOn(hue, p.surfaceRaised),
      out,
    )!;
    return Positioned(
      left: centre.dx + math.sin(angle) * radius - size.width / 2,
      top: centre.dy - math.cos(angle) * radius - size.height / 2,
      width: size.width,
      height: size.height,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          key: ValueKey('understood-card-$key'),
          alignment: Alignment.topLeft,
          padding: EdgeInsets.all(size.width * .11),
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(size.width * .13),
            border: Border.all(
              color: p.ink.withValues(alpha: .1 * out),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: SubjectIcon(
            subject: kTopics[key]?.name ?? key,
            size: size.width * .27,
            ink: ink,
          ),
        ),
      ),
    );
  }
}

// ── The weekly suggestion ───────────────────────────────────────────────

/// One small card under the finished day, at most once a week: the theme
/// the reader read to the end most, and whether to deal more of it.
class WeeklySuggestion extends StatefulWidget {
  const WeeklySuggestion({super.key, required this.app, this.padding});

  final AppState app;
  final EdgeInsetsGeometry? padding;

  @override
  State<WeeklySuggestion> createState() => _WeeklySuggestionState();
}

class _WeeklySuggestionState extends State<WeeklySuggestion> {
  ({String genre, int n})? _pick;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _pick = widget.app.weeklySuggestion;
  }

  void _answer(bool yes) {
    final pick = _pick;
    if (pick == null) return;
    HapticFeedback.selectionClick();
    setState(() => _answered = true);
    widget.app.answerSuggestion(pick.genre, yes: yes);
  }

  @override
  Widget build(BuildContext context) {
    final pick = _pick;
    final Genre? genre = pick == null ? null : genreById(pick.genre);
    if (pick == null || genre == null) return const SizedBox.shrink();
    final Palette p = context.p;
    final l = context.l10n;
    final String subject = genre.id.split('.').first;
    final Color hue = subjectColour(subject);
    final Color tone = legibleOn(hue, p.surfaceRaised);
    final String name = themeName(genre, languageOf(l));
    final Widget body = _answered
        ? Row(
            key: const ValueKey('suggest-done'),
            children: [
              SubjectTile(subject: subject, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.suggestDone(name),
                  style: AppText.body(
                    size: 15,
                    weight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          )
        : Column(
            key: const ValueKey('suggest-ask'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.suggestEyebrow,
                          style: AppText.body(
                            size: 13,
                            weight: FontWeight.w700,
                            color: tone,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l.suggestLine(pick.n, name),
                          style: AppText.display(
                            size: 18,
                            height: 1.18,
                            color: p.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SubjectTile(subject: subject, size: 40),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _Pill(
                      key: const ValueKey('suggest-yes'),
                      label: l.suggestMore(name),
                      fill: hue,
                      ink: inkOn(hue),
                      onTap: () => _answer(true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _Pill(
                    key: const ValueKey('suggest-no'),
                    label: l.suggestNo,
                    fill: p.ink.withValues(alpha: 0.07),
                    ink: p.ink,
                    onTap: () => _answer(false),
                  ),
                ],
              ),
            ],
          );
    return Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
          decoration: BoxDecoration(
            color: p.surfaceRaised,
            borderRadius: BorderRadius.circular(22),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: body,
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.label,
    required this.fill,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final Color fill;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body(size: 15, weight: FontWeight.w700, color: ink),
        ),
      ),
    ),
  );
}
