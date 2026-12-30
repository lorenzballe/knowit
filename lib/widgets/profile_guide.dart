/// Where the Profile tip's "Open Profile" lands (lib/widgets/profile_tip.dart):
/// Profile itself, not a page pushed over it. The tip showed three things —
/// subjects, skills, the reminder — and the reader arrives on exactly those,
/// in that order: the page glides until the subjects stand near the top, and
/// each of the three is lit in turn with a soft glow that fades by itself,
/// the page following gently so the next one is on screen when its turn
/// comes. Over it, a slim line says what this place is, and goes away on its
/// own (or at a tap). No sheet, nothing to dismiss before reading on: the
/// tab bar is the way back, as always.
///
/// [GuideCue] is the timeline, owned by the shell and started once per tap
/// on "Open Profile".
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../measure/screens.dart' show ScreenPresence;
import '../theme.dart';

/// The guide's timeline: which of the three is lit now (0 the subjects,
/// 1 the skills, 2 the reminder), or null. Kept outside the page, so a
/// section built only once the page has come to it still takes its turn.
class GuideCue extends ValueNotifier<int?> {
  GuideCue() : super(null);

  /// Counts the arrivals, so the line over the page knows a new one.
  int arrivals = 0;

  /// Where the line over the page ends, from the top of the screen, once it
  /// has been laid out: the first section is brought to just under it.
  double? bannerBottom;

  /// Whether the line over the page is up: while it is, nothing the guide
  /// lights is brought under it.
  bool bannerUp = false;

  /// Counts the times the guide was put away before its end: the reader
  /// took the page into their own hands, or left the tab. The line over the
  /// page goes with it.
  int stops = 0;
  final List<Timer> _steps = [];

  /// Whether the guide is still to play some of its turns.
  bool get running => _steps.any((t) => t.isActive);

  /// Starts the guide: the tab arrives, then each section's turn.
  void start() {
    _cancel();
    arrivals++;
    for (int i = 0; i < 3; i++) {
      _steps.add(Timer(kGuideArrive + kGuideStep * i, () => value = i));
    }
    _steps.add(Timer(kGuideArrive + kGuideStep * 3, () => value = null));
    value = null;
    // Told last, with its turns set: Profile keeps every section built
    // while there are any ([running]).
    notifyListeners();
  }

  /// Puts the guide away where it is: no more turns, nothing lit, nothing
  /// moved. Once the reader drags the page themselves, or leaves the tab, a
  /// page that went on gliding and lighting under their finger, or on a
  /// tab they are not looking at, is a page fighting them.
  void stop() {
    if (!running && value == null) return;
    _cancel();
    stops++;
    value = null;
    notifyListeners();
  }

  void _cancel() {
    for (final Timer t in _steps) {
      t.cancel();
    }
    _steps.clear();
  }

  @override
  void dispose() {
    for (final Timer t in _steps) {
      t.cancel();
    }
    super.dispose();
  }
}

/// How long the tab change takes before the guide starts.
const Duration kGuideArrive = Duration(milliseconds: 460);

/// How far apart the three glows start: the glide to a section and its
/// glow at its height, before the page moves on to the next one. At 900 the
/// next glide began while the last glow was still at its brightest, and a
/// lit section was carried up under the line over the page.
const Duration kGuideStep = Duration(milliseconds: 1250);

/// How far the glow reaches past the section it lights, the same on every
/// side. Less than half the 22 between the profile's sections, so a lit
/// section never reaches into its neighbour.
const double kGuideHalo = 10;

/// One of the sections the guide lights, [order] 0 first. The first one
/// brings the page to it; the others make sure they are on screen when
/// their turn comes, moving the page as little as they can.
class GuideSpot extends StatefulWidget {
  const GuideSpot({
    super.key,
    required this.guide,
    required this.order,
    required this.child,
  });

  final GuideCue? guide;
  final int order;
  final Widget child;

  @override
  State<GuideSpot> createState() => _GuideSpotState();
}

class _GuideSpotState extends State<GuideSpot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  @override
  void initState() {
    super.initState();
    widget.guide?.addListener(_arrived);
    // Built only as the page came to it, its turn already here.
    if (widget.guide?.value == widget.order) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  @override
  void didUpdateWidget(GuideSpot old) {
    super.didUpdateWidget(old);
    if (old.guide != widget.guide) {
      old.guide?.removeListener(_arrived);
      widget.guide?.addListener(_arrived);
    }
  }

  @override
  void dispose() {
    widget.guide?.removeListener(_arrived);
    _glow.dispose();
    super.dispose();
  }

  void _arrived() {
    if (widget.guide?.value == widget.order) {
      _play();
    } else if (_glow.isAnimating || (_glow.value > 0 && _glow.value < 1)) {
      // Its turn is over (the next one's glide is starting, or the guide was
      // put away): the glow goes quickly rather than riding the page up.
      _glow.animateTo(
        1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  /// Whether the tab this is on is the one in front: a guide never moves or
  /// lights a page nobody is looking at.
  bool get _inFront => ScreenPresence.maybeOf(context)?.showing ?? true;

  Future<void> _play() async {
    if (!mounted || !_inFront) return;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final ScrollableState? scroll = Scrollable.maybeOf(context);
    final Duration glide = still
        ? Duration.zero
        : const Duration(milliseconds: 620);
    final RenderObject? box = context.findRenderObject();
    final RenderAbstractViewport? viewport = box == null
        ? null
        : RenderAbstractViewport.maybeOf(box);
    if (scroll != null && box != null && viewport != null) {
      final ScrollPosition at = scroll.position;
      final EdgeInsets safe = MediaQuery.paddingOf(context);
      // The first: its top just under the guide's line, the rest of the
      // page following below it. The others: only as far as it takes to
      // have them whole on screen, clear of the tab bar.
      // Where the first must stand: its glow clear under the line over the
      // page, with room to breathe. The line's own height, measured, since
      // it wraps to two lines in some languages and at large text.
      final double under =
          (widget.guide?.bannerBottom ?? safe.top + 8 + 64) + 14 + kGuideHalo;
      // The others never under the line while it is up, nor under the
      // status bar: if the whole of one cannot be shown, its top is.
      final double clear = widget.guide?.bannerUp ?? false
          ? under
          : safe.top + 12 + kGuideHalo;
      final double top = viewport.getOffsetToReveal(box, 0).offset;
      final double to = widget.order == 0
          ? top - under
          : math.min(
              math.max(
                at.pixels,
                viewport.getOffsetToReveal(box, 1).offset +
                    safe.bottom +
                    24 +
                    kGuideHalo,
              ),
              top - clear,
            );
      final double clamped = to.clamp(at.minScrollExtent, at.maxScrollExtent);
      if ((clamped - at.pixels).abs() > 1) {
        if (glide == Duration.zero) {
          at.jumpTo(clamped);
        } else {
          await at.animateTo(
            clamped,
            duration: glide,
            curve: Curves.easeInOutCubic,
          );
        }
      }
    }
    // Put away during the glide: the reader has the page now.
    if (!mounted || widget.guide?.value != widget.order || !_inFront) return;
    HapticFeedback.selectionClick();
    _glow.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final Color tint = context.p.link;
    return AnimatedBuilder(
      animation: _glow,
      child: widget.child,
      builder: (context, child) {
        final double t = _glow.value;
        // Up quickly, held a moment, down slowly: a breath, not a blink.
        final double a = t == 0
            ? 0
            : t < 0.18
            ? Curves.easeOut.transform(t / 0.18)
            : t < 0.45
            ? 1
            : 1 - Curves.easeInOut.transform((t - 0.45) / 0.55);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (a > 0)
              Positioned.fill(
                left: -kGuideHalo,
                right: -kGuideHalo,
                top: -kGuideHalo,
                bottom: -kGuideHalo,
                child: IgnorePointer(
                  // A wash of the link colour, a lit edge and a wide soft
                  // bloom: the guide must be seen, so this is the one place
                  // a line is kept (the owner, 17 December 2026).
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.08 * a),
                      borderRadius: rounded(20),
                      border: Border.all(
                        color: tint.withValues(alpha: 0.45 * a),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: tint.withValues(alpha: 0.12 * a),
                          blurRadius: 30,
                          blurStyle: BlurStyle.outer,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            child!,
          ],
        );
      },
    );
  }
}

/// The slim line over Profile as the reader arrives from the tip: what this
/// place is, and what is lit below. It slides down from under the status
/// bar, stays a few seconds and slides away; a tap puts it away sooner.
class GuideBanner extends StatefulWidget {
  const GuideBanner({super.key, required this.guide});

  final GuideCue? guide;

  @override
  State<GuideBanner> createState() => _GuideBannerState();
}

class _GuideBannerState extends State<GuideBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    reverseDuration: const Duration(milliseconds: 300),
  );
  Timer? _out;
  int _seen = 0;
  final GlobalKey _body = GlobalKey();

  /// Tells the cue where the line ends on screen, after this frame.
  void _measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderObject? r = _body.currentContext?.findRenderObject();
      if (!mounted || r is! RenderBox || !r.hasSize) return;
      final RenderObject? self = context.findRenderObject();
      if (self is! RenderBox || !self.attached) return;
      widget.guide?.bannerBottom =
          self.localToGlobal(Offset.zero).dy + r.size.height;
    });
  }

  /// How long it stays: read, then out of the way before the page moves on
  /// to the reminder.
  static const Duration _stay = Duration(milliseconds: 2600);

  /// The tab this is on, told when it stops being the one in front.
  ScreenPresence? _presence;
  int _stopsSeen = 0;

  @override
  void initState() {
    super.initState();
    widget.guide?.addListener(_arrived);
    _stopsSeen = widget.guide?.stops ?? 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScreenPresence? presence = ScreenPresence.maybeOf(context);
    if (presence == _presence) return;
    _presence?.removeListener(_away);
    _presence = presence?..addListener(_away);
  }

  @override
  void didUpdateWidget(GuideBanner old) {
    super.didUpdateWidget(old);
    if (old.guide != widget.guide) {
      old.guide?.removeListener(_arrived);
      widget.guide?.addListener(_arrived);
      _stopsSeen = widget.guide?.stops ?? 0;
    }
  }

  @override
  void dispose() {
    widget.guide?.removeListener(_arrived);
    _presence?.removeListener(_away);
    _out?.cancel();
    _show.dispose();
    super.dispose();
  }

  /// The tab left mid-guide: the guide is put away, and the line with it,
  /// so nothing goes on moving behind the reader's back.
  void _away() {
    if (_presence?.showing ?? true) return;
    widget.guide?.stop();
    _hide();
  }

  void _arrived() {
    final GuideCue? cue = widget.guide;
    if (cue == null) return;
    if (cue.stops != _stopsSeen) {
      _stopsSeen = cue.stops;
      _hide();
      return;
    }
    if (cue.value != 0 || cue.arrivals == _seen) return;
    if (!(_presence?.showing ?? true)) return;
    _seen = cue.arrivals;
    _out?.cancel();
    cue.bannerUp = true;
    _show.forward();
    _out = Timer(_stay, _hide);
  }

  void _hide() {
    _out?.cancel();
    widget.guide?.bannerUp = false;
    if (mounted) _show.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bool still = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _show,
      builder: (context, child) {
        final double raw = _show.value;
        final double t = still
            ? (raw > 0 ? 1 : 0)
            : Curves.easeOutCubic.transform(raw);
        // Solid early, as iOS's own banners are: faded in over the whole of
        // its rise, its words were read through, over the page's words.
        final double solid = still
            ? t
            : Curves.easeOut.transform((raw * 2.2).clamp(0.0, 1.0));
        _measure();
        // One shape of tree at every value, so the line is never taken out
        // and put back between frames.
        return Offstage(
          offstage: t == 0,
          child: IgnorePointer(
            ignoring: t < 1 && _show.status != AnimationStatus.forward,
            child: Opacity(
              opacity: solid,
              child: Transform.translate(
                offset: Offset(0, -18 * (1 - t)),
                child: child,
              ),
            ),
          ),
        );
      },
      child: Semantics(
        key: _body,
        liveRegion: true,
        container: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const ValueKey('profile-guide'),
            borderRadius: rounded(18),
            onTap: _hide,
            child: Container(
              padding: margins(
                context,
                const EdgeInsets.fromLTRB(16, 12, 10, 12),
              ),
              decoration: BoxDecoration(
                color: context.p.inverse,
                borderRadius: rounded(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 20,
                    color: context.p.onInverse,
                  ),
                  const Gap.across(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.profileGuideTitle,
                          style: AppText.body(
                            size: 14.5,
                            weight: FontWeight.w700,
                            height: 1.2,
                            color: context.p.onInverse,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          l.profileGuideLine,
                          style: AppText.body(
                            size: 12.5,
                            height: 1.3,
                            color: context.p.onInverse.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l.profileGuideClose,
                    excludeSemantics: true,
                    child: SizedBox.square(
                      dimension: 40,
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: context.p.onInverse.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
