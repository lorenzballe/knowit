/// A few pages to read, one idea on each and each a poster: its headline as
/// large as the page takes, or a figure across the whole of it, or somebody's
/// own words; the lines about it stand right under it. Every other page is the
/// chapter's colour from edge to edge. A tap on the right goes on, one on the
/// left goes back, and a finger drags them.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/l10n.dart';
import '../../remote/knobs.dart';
import '../../theme.dart';
import '../../widgets/balanced_text.dart';
import '../../widgets/scaled_text.dart';
import '../acts.dart';
import 'stage.dart';

/// How large the lines of a page to read are, at the most (`act.read`).
const RemoteNumber kActRead = RemoteNumber(
  'act.read',
  fallback: 24,
  min: 16,
  max: 30,
);

/// How large its headline can grow (`act.readTitle`).
const RemoteNumber kActReadTitle = RemoteNumber(
  'act.readTitle',
  fallback: 70,
  min: 32,
  max: 96,
);

/// Whether every other page is the chapter's colour (`act.readColour`).
const RemoteFlag kActReadColour = RemoteFlag('act.readColour', fallback: true);

/// Where a page's words stand between the bar and the arrow, of a hundred: 0
/// at the top, 100 at the foot (`act.readAt`). The headline and its lines are
/// one block: set apart, a hole stood between them.
const RemoteNumber kActReadAt = RemoteNumber(
  'act.readAt',
  fallback: 42,
  min: 0,
  max: 100,
);

class ReadPlay extends StatefulWidget {
  const ReadPlay({super.key, required this.act, required this.stage});

  final ReadAct act;
  final ActStage stage;

  @override
  State<ReadPlay> createState() => _ReadPlayState();
}

class _ReadPlayState extends State<ReadPlay> {
  final PageController _pages = PageController();
  int _on = 0;

  int get _count => widget.act.pages.length;

  bool _coloured(int i) =>
      i.isEven &&
      widget.act.pages[i].art == null &&
      kActReadColour.on(widget.stage.app.remoteHere);

  @override
  void initState() {
    super.initState();
    _pages.addListener(_wash);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _wash();
      _reached(0);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// The ground turns while a page is on its way, in the middle of it: two
  /// colours mixed for the whole of it were a third one, and a muddy one.
  void _wash() {
    final double at = (_pages.hasClients ? _pages.page : null) ?? 0;
    final int from = at.floor().clamp(0, _count - 1);
    final int to = (from + 1).clamp(0, _count - 1);
    final double t = ((at - from - 0.36) / 0.28).clamp(0, 1).toDouble();
    final double a = _coloured(from) ? 1 : 0, b = _coloured(to) ? 1 : 0;
    widget.stage.wash.value = a + (b - a) * t;
  }

  void _reached(int i) {
    _on = i;
    if (i == _count - 1) {
      widget.stage.done();
    } else {
      widget.stage.at(i + 1);
    }
    if (mounted) setState(() {});
  }

  void _turn(int by) {
    final int to = _on + by;
    if (to < 0) return;
    if (to >= _count) return widget.stage.leave();
    HapticFeedback.selectionClick();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(to);
    } else {
      _pages.animateToPage(
        to,
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeInOutCubicEmphasized,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final ActStage stage = widget.stage;
    final bool last = _on == _count - 1;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTapUp: (tap) =>
                  _turn(tap.localPosition.dx < box.maxWidth * 0.3 ? -1 : 1),
              child: PageView.builder(
                key: const ValueKey('read-pages'),
                controller: _pages,
                onPageChanged: _reached,
                itemCount: _count,
                itemBuilder: (context, i) => _Page(
                  page: widget.act.pages[i],
                  stage: stage,
                  coloured: _coloured(i),
                ),
              ),
            ),
          ),
        ),
        Pad(
          padding: const EdgeInsets.symmetric(horizontal: kActPad),
          child: ValueListenableBuilder<double>(
            valueListenable: stage.wash,
            builder: (context, wash, _) => SizedBox(
              height: actFoot(context),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedOpacity(
                      opacity: last && widget.act.source != null ? 1 : 0,
                      duration: const Duration(milliseconds: 240),
                      child: ActWords(
                        text: widget.act.source ?? '',
                        min: 12,
                        max: 13.5,
                        colour: Color.lerp(
                          p.inkMuted,
                          stage.look.ink.withValues(alpha: 0.72),
                          wash,
                        )!,
                      ),
                    ),
                  ),
                  const Gap.across(16),
                  ActGo(
                    label: context.l10n.pathContinue,
                    colour: Color.lerp(
                      stage.look.colour,
                      stage.look.ink,
                      wash,
                    )!,
                    ink: Color.lerp(stage.look.ink, stage.look.colour, wash)!,
                    onTap: () => _turn(1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.page,
    required this.stage,
    required this.coloured,
  });

  final ReadPage page;
  final ActStage stage;
  final bool coloured;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final bool low = MediaQuery.sizeOf(context).height < 640;
    final Color ink = coloured ? stage.look.ink : p.ink;
    // The one thing on the page that wears the colour, where the page itself
    // does not.
    final Color struck = coloured
        ? stage.look.ink
        : struckOn(context, stage.look.colour);
    final double most = kActRead.value.toDouble();
    TextStyle lines(double size) => AppText.body(
      size: size,
      weight: FontWeight.w500,
      height: 1.36,
      spacing: -0.012 * size,
      color: ink,
    );
    TextStyle headline(double size) => AppText.display(
      size: size,
      weight: FontWeight.w600,
      height: size > 44 ? 1.0 : 1.08,
      spacing: -0.032 * size,
      color: ink,
    );
    return Pad(
      padding: EdgeInsets.fromLTRB(kActPad, low ? 14 : 28, kActPad, 0),
      child: LayoutBuilder(
        builder: (context, box) {
          final double wide = box.maxWidth, tall = box.maxHeight;
          final String? text = page.text;
          final ({double size, double height}) said = text == null
              ? (size: most, height: 0)
              : typeFor(
                  context,
                  text,
                  styleFor: lines,
                  max: most,
                  min: 14,
                  width: wide,
                  height: tall * (page.art != null ? 0.36 : 0.5),
                );
          final Widget? body = text == null
              ? null
              : ProseText(text, style: lines(said.size));
          final String? head = page.quote ?? page.title;
          final bool drawn = page.art != null;
          final Widget column = Column(
            mainAxisSize: drawn ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (page.figure case final String figure) ...[
                // Across the page, whatever it is.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: tall * 0.34,
                    maxWidth: wide,
                  ),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                    child: Text(
                      figure,
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: AppText.display(
                        size: 120,
                        weight: FontWeight.w600,
                        height: 1,
                        spacing: -5,
                        color: struck,
                      ),
                    ),
                  ),
                ),
                Gap(low ? 10 : 22),
              ],
              if (page.art case final String art) ...[
                Expanded(
                  flex: 3,
                  child: Center(
                    child: SvgPicture.string(art, fit: BoxFit.contain),
                  ),
                ),
                Gap(low ? 12 : 24),
              ],
              if (page.quote != null)
                Text(
                  '\u201c',
                  textScaler: TextScaler.noScaling,
                  style: AppText.display(
                    size: low ? 72 : 104,
                    weight: FontWeight.w600,
                    height: 0.78,
                    color: struck,
                  ),
                ),
              Flexible(
                flex: 2,
                fit: drawn ? FlexFit.tight : FlexFit.loose,
                child: head == null
                    ? const SizedBox.shrink()
                    : ScaledText(
                        text: head,
                        min: 22,
                        max: switch (page) {
                          (
                            figure: != null,
                            title: _,
                            text: _,
                            quote: _,
                            by: _,
                            art: _,
                          ) ||
                          (
                            art: != null,
                            title: _,
                            text: _,
                            quote: _,
                            by: _,
                            figure: _,
                          ) => 40,
                          (
                            quote: != null,
                            title: _,
                            text: _,
                            figure: _,
                            by: _,
                            art: _,
                          ) =>
                            46,
                          _ => kActReadTitle.value.toDouble(),
                        },
                        alignment: Alignment.topLeft,
                        even: true,
                        hug: !drawn,
                        styleFor: headline,
                      ),
              ),
              if (page.by case final String by)
                Pad(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: Text(
                    by,
                    style: AppText.body(
                      size: 15.5,
                      weight: FontWeight.w600,
                      height: 1.3,
                      color: coloured
                          ? ink.withValues(alpha: 0.78)
                          : p.inkMuted,
                    ),
                  ),
                ),
              if (body != null) ...[Gap(low ? 14 : 24), body],
              Gap(low ? 2 : 8),
            ],
          );
          return drawn
              ? column
              : SizedBox(
                  width: wide,
                  height: tall,
                  child: Align(
                    alignment: Alignment(-1, kActReadAt.value / 50 - 1),
                    child: column,
                  ),
                );
        },
      ),
    );
  }
}
