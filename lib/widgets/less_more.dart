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

/// Opens "we got it" over the app when enough drags are in. Answered or
/// closed, the count starts again.
Future<void> showUnderstood(BuildContext context, AppState app) async {
  final plan = app.understood;
  if (plan == null) return;
  final bool? kept = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => UnderstoodScreen(
        less: plan.less,
        more: plan.more,
        before: plan.before,
        after: plan.after,
      ),
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    ),
  );
  await app.answerUnderstood(keep: kept == true);
  if (kept == false && context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TuneScreen(app: app, picked: app.pickedTopics),
      ),
    );
  }
}

/// "We got it: less Sport, more History." Next week drawn as its cards, one
/// small card per card, coloured by subject: until now above, from tomorrow
/// below, so the change is seen rather than read.
class UnderstoodScreen extends StatelessWidget {
  const UnderstoodScreen({
    super.key,
    required this.less,
    required this.more,
    required this.before,
    required this.after,
  });

  final String less;
  final String more;
  final Map<String, int> before;
  final Map<String, int> after;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final l = context.l10n;
    final String lessName = _subjectName(context, less);
    final String moreName = _subjectName(context, more);
    // The two subjects that change, each with its week before and after as
    // a row of cards: the whole week as thirty-five squares hid the one
    // that moved among the thirty-four that did not, and ran off the foot
    // of the page (owner, 21 December 2026).
    Widget week(String subject, int cards, int most, String text) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          SizedBox(
            width: 108,
            child: Text(
              text,
              style: AppText.body(
                size: 14,
                weight: FontWeight.w600,
                color: p.inkMuted,
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (int i = 0; i < most; i++)
                  Container(
                    width: 26,
                    height: 32,
                    decoration: BoxDecoration(
                      color: i < cards
                          ? subjectColour(subject)
                          : p.ink.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
              ],
            ),
          ),
          Text('$cards', style: AppText.display(size: 22, color: p.ink)),
        ],
      ),
    );
    Widget change(String subject, String name) {
      final int was = before[subject] ?? 0;
      final int will = after[subject] ?? 0;
      final int most = math.max(was, will);
      return Container(
        key: ValueKey('understood-$subject'),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: BoxDecoration(
          color: p.ink.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SubjectTile(subject: subject, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: AppText.body(
                      size: 17,
                      weight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            week(subject, was, most, l.understoodBefore),
            week(subject, will, most, l.understoodAfter),
          ],
        ),
      );
    }

    final Color lessTone = legibleOn(subjectColour(less), p.surface);
    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: BackCircle(
                  onPressed: () => Navigator.of(context).pop(null),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  SubjectTile(subject: less, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    l.understoodEyebrow,
                    style: AppText.body(
                      size: 15,
                      weight: FontWeight.w600,
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l.understoodTitle(lessName, moreName),
                style: AppText.display(
                  size: 34,
                  height: 1.06,
                  spacing: -1,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.understoodLine,
                style: AppText.body(size: 16, color: p.inkMuted),
              ),
              const SizedBox(height: 22),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      change(less, lessName),
                      const SizedBox(height: 12),
                      change(more, moreName),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: lessTone,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.understoodStays(lessName),
                              style: AppText.body(
                                size: 14,
                                height: 1.4,
                                color: p.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                key: const ValueKey('understood-ok'),
                label: l.understoodOk,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 6),
              GestureDetector(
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
            ],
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
