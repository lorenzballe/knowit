/// The window Astute opens over itself when what it has to say is worth a
/// picture: a newer version, and whatever the server wants said as the app
/// opens (lib/remote/remote_messages.dart, `window`).
///
/// One shape for all of them: the picture across the top, the words under
/// it, up to three lines of what is in it, the one button, and the way out
/// as quiet words. The picture is the onboarding's own, the twenty subjects
/// fanned out behind the A ([FanScene]), a subject's colour with its mark
/// ([SubjectScene]), or a photograph from our site ([PictureScene]).
///
/// [AstuteWindow] is what stands in the sheet; the update's full screen
/// (lib/screens/gate_screen.dart) sets the same pieces over the whole phone.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/topics.dart';
import '../remote/knobs.dart';
import '../screens/mix_screen.dart' show kMixSubjects;
import '../theme.dart';
import 'ambient.dart';
import 'astute_sheet.dart';
import 'balanced_text.dart';
import 'sheet_actions.dart';
import 'subject_icon.dart';

/// How tall the picture stands on a phone with room for it, in points.
const RemoteNumber kWindowPicture = RemoteNumber(
  'window.picture',
  fallback: 236,
  min: 120,
  max: 360,
);

/// The size of the window's title, in points.
const RemoteNumber kWindowTitle = RemoteNumber(
  'window.title',
  fallback: 30,
  min: 22,
  max: 38,
);

/// One line of what a window has to say: what it is, and a few words on it.
@immutable
class WindowPoint {
  const WindowPoint(this.title, [this.line]);

  final String title;
  final String? line;
}

/// Raises [window] on the app's own sheet: true when its button was
/// pressed, false or null when it was put away.
Future<bool?> showAstuteWindow(BuildContext context, AstuteWindow window) =>
    showAstuteSheet<bool>(context, builder: (_) => window);

/// The window itself, on the app's sheet.
class AstuteWindow extends StatelessWidget {
  const AstuteWindow({
    super.key,
    required this.title,
    required this.button,
    required this.later,
    this.kicker,
    this.body,
    this.points = const [],
    this.scene = const FanScene(),
    this.glow = const [],
    this.goKey,
    this.laterKey,
  });

  final String title;
  final String? kicker;
  final String? body;

  /// What is in it, three lines at most.
  final List<WindowPoint> points;

  /// The picture across its top.
  final Widget scene;

  /// The light at the top of the sheet behind the picture; none, the
  /// picture is the light.
  final List<Color> glow;

  /// The button's words, and the way out's.
  final String button;
  final String later;

  final Key? goKey;
  final Key? laterKey;

  @override
  Widget build(BuildContext context) {
    // What the phone has room for: a smaller one keeps the words and the
    // button on the screen and gives up some of the picture.
    final double tall = MediaQuery.sizeOf(context).height;
    final double picture = math.min(
      kWindowPicture.value.toDouble(),
      math.max(120, tall * .29),
    );
    return AstuteSheet(
      glow: glow,
      bleed: true,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(38),
              ),
              child: SizedBox(height: picture, child: scene),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 14, 26, 0),
              child: WindowWords(
                kicker: kicker,
                title: title,
                body: body,
                points: points,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: SheetActions(
                primaryKey: goKey,
                primary: button,
                onPrimary: () => Navigator.of(context).pop(true),
                secondaryKey: laterKey,
                secondary: later,
                onSecondary: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The words of a window: the title in Fraunces, a line under it, and what
/// is in it, each a few strong words and a quieter line.
class WindowWords extends StatelessWidget {
  const WindowWords({
    super.key,
    required this.title,
    this.kicker,
    this.body,
    this.points = const [],
    this.size,
    this.titleKey,
    this.bodyKey,
  });

  final String title;
  final String? kicker;
  final String? body;
  final List<WindowPoint> points;

  /// The title's size; none, the window's own.
  final double? size;
  final Key? titleKey;
  final Key? bodyKey;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (kicker != null) ...[
          Text(
            kicker!.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(size: 12, spacing: 1.2, color: p.inkMuted),
          ),
          const SizedBox(height: 8),
        ],
        BalancedText(
          title,
          key: titleKey,
          style: AppText.display(
            size: size ?? kWindowTitle.value.toDouble(),
            weight: FontWeight.w600,
            height: 1.1,
            spacing: -1,
            color: p.ink,
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: 10),
          BalancedText(
            body!,
            key: bodyKey,
            style: AppText.body(size: 16, height: 1.42, color: p.inkMuted),
          ),
        ],
        for (final (int i, WindowPoint point) in points.indexed) ...[
          SizedBox(height: i == 0 ? 18 : 14),
          Text(
            point.title,
            style: AppText.body(
              size: 17,
              weight: FontWeight.w600,
              height: 1.25,
              spacing: -.2,
              color: p.ink,
            ),
          ),
          if (point.line != null) ...[
            const SizedBox(height: 2),
            BalancedText(
              point.line!,
              style: AppText.body(size: 15, height: 1.35, color: p.inkMuted),
            ),
          ],
        ],
      ],
    );
  }
}

/// Plays once as it comes up, then keeps going round: the fan opens, and
/// from then on a wave runs along it, as in the onboarding. Still, and
/// open, for a phone that asks for less motion.
class _Opening extends StatefulWidget {
  const _Opening({required this.builder});

  /// How far it has opened, and how far round the wave's turn is.
  final Widget Function(BuildContext context, double open, double wave) builder;

  @override
  State<_Opening> createState() => _OpeningState();
}

class _OpeningState extends State<_Opening>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.builder(context, 1, 1);
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => _c.isCompleted
          ? AmbientLoop(
              period: const Duration(milliseconds: 5200),
              reverse: false,
              builder: (context, w) => widget.builder(context, 1, w),
            )
          : widget.builder(context, _c.value, 1),
    );
  }
}

/// The twenty subjects as a fan of cards in the rainbow's order, held behind
/// the app's mark: the logo, opened. [folded] tucks the cards away behind
/// the mark, their tips still out: the app at rest.
class FanScene extends StatelessWidget {
  const FanScene({super.key, this.folded = false});

  final bool folded;

  /// How far the outermost card turns from upright, either way, open and
  /// folded, and how much of a card stands out of the mark when folded.
  static const double _spread = 66, _tucked = 24, _out = .6;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final double w = box.maxWidth, h = box.maxHeight;
          // The cards are pinned a little under the picture's foot and
          // reach for its top; a wide picture never makes them giants.
          final double long = math.min(h - 6, math.min(w * .78, 330));
          final Offset pin = Offset(w / 2, h + long * .12);
          final double mark = long * .34;
          final int n = kMixSubjects.length;
          return _Opening(
            builder: (context, open, wave) => Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // The cards' feet go into the ground, whatever it is, so the
                // words under them start from it and not from a cut edge.
                Positioned.fill(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) => LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: const [
                        Color(0x00000000),
                        Color(0xFF000000),
                        Color(0xFF000000),
                      ],
                      stops: [0, math.min(1, long * .34 / h), 1],
                    ).createShader(rect),
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        for (int i = 0; i < n; i++)
                          _card(i, n, pin, long, open: open, wave: wave),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: pin.dx - mark / 2,
                  bottom: long * .05,
                  child: Transform.scale(
                    scale: .9 + .1 * Curves.easeOutBack.transform(open),
                    child: _Mark(size: mark),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(
    int i,
    int n,
    Offset pin,
    double long, {
    required double open,
    required double wave,
  }) {
    final subject = kMixSubjects[i];
    final double wide = long * .158;
    final double tall = folded ? long * _out : long;
    final double spread = folded ? _tucked : _spread;
    // The next card lies on this one's right: the mark stands in the middle
    // of what is left to see.
    final double seen = math.min(
      wide,
      2 * spread / (n - 1) * math.pi / 180 * tall,
    );
    // Each opens on its own beat, round the wheel from yellow.
    final double own = Curves.easeOutCubic.transform(
      ((open - i * .012) / .74).clamp(0.0, 1.0),
    );
    final double side = i / (n - 1) * 2 - 1;
    final double angle = side * spread * own * math.pi / 180;
    // The wave runs from one end to the other in the first part of each
    // turn, then the fan rests.
    final double crest = wave * 2.6 - .2;
    final double near = 1 - ((i / (n - 1) - crest).abs() / .17).clamp(0.0, 1.0);
    final double lift = folded || wave >= 1
        ? 0
        : long * .055 * Curves.easeInOut.transform(near);
    final Color ink = inkOn(subject.color);
    return Positioned(
      left: pin.dx - wide / 2,
      top: pin.dy - tall,
      child: Transform(
        // Turned about the pin, at the card's foot.
        alignment: Alignment.bottomCenter,
        transform: Matrix4.rotationZ(angle)..translateByDouble(0, -lift, 0, 1),
        child: Container(
          width: wide,
          height: tall,
          padding: EdgeInsets.only(
            top: wide * .34,
            right: i == n - 1 ? 0 : wide - seen,
          ),
          alignment: Alignment.topCenter,
          decoration: BoxDecoration(
            color: subject.color,
            borderRadius: BorderRadius.circular(wide * .26),
            border: Border.all(
              color: Colors.black.withValues(alpha: .32),
              width: .7,
            ),
          ),
          child: folded
              ? null
              : SubjectIcon(
                  subject: subject.name,
                  size: math.min(wide * .5, seen * .72),
                  ink: ink.withValues(alpha: .92),
                ),
        ),
      ),
    );
  }
}

/// The app's icon as it stands on the phone: the A on its lit ground.
class _Mark extends StatelessWidget {
  const _Mark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .235),
      border: Border.all(color: const Color(0x24FFFFFF), width: .8),
      boxShadow: const [
        BoxShadow(
          color: Color(0x99000000),
          blurRadius: 34,
          offset: Offset(0, 12),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Image.asset(
      'assets/brand/mark-dark.png',
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
    ),
  );
}

/// A subject's colour across the window's top, its mark as large as it
/// holds.
class SubjectScene extends StatelessWidget {
  const SubjectScene({super.key, required this.topic});

  final TopicStyle topic;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColoredBox(
      color: topic.color,
      child: LayoutBuilder(
        builder: (context, box) => Center(
          child: SubjectIcon(
            subject: topic.name,
            size: box.maxHeight * .52,
            ink: inkOn(topic.color),
            stroke: 1.5,
          ),
        ),
      ),
    ),
  );
}

/// A picture from our site across the window's top. The window waits for it
/// before it opens ([ready]), and falls back to [instead] when it does not
/// come.
class PictureScene extends StatelessWidget {
  const PictureScene({
    super.key,
    required this.url,
    this.instead = const FanScene(),
  });

  final Uri url;
  final Widget instead;

  /// The picture at an address; a camera swaps it for a file's.
  static ImageProvider Function(Uri url) source = _network;
  static ImageProvider _network(Uri url) => NetworkImage(url.toString());

  /// Fetches the picture before the window is raised, for [wait] at most:
  /// whether it is here.
  static Future<bool> ready(
    BuildContext context,
    Uri url, {
    Duration wait = const Duration(seconds: 4),
  }) async {
    bool came = true;
    try {
      await precacheImage(
        source(url),
        context,
        onError: (_, _) => came = false,
      ).timeout(wait);
    } on TimeoutException {
      return false;
    }
    return came;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image(
      image: source(url),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => instead,
    ),
  );
}
