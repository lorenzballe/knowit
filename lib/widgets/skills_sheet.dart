/// What to learn the way the owner picked it, "un mix": a page like the
/// goal's question, one row under another, each skill with its badge, its
/// name and a line on what it covers, but more than one may be picked; a
/// page of its own, laid as the goal's question is (AimScreen), behind a
/// tap on the profile's box of the skills picked. The scores stay in Your journey, as they are, with the reading
/// of the answers under them: where the reader sees clearly, and their
/// blind spot (SkillsReading).
///
/// A tap on a row picks or lets go of a skill at once, as What to learn's
/// own screen does (lib/screens/skills_screen.dart), which stays where the
/// rest of the app opens it from.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../data/learn_reading.dart' show SkillTally;
import '../data/skills.dart';
import '../data/topics.dart' show inkOn;
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../screens/mix_screen.dart' show FirstRunButton;
import '../screens/personalize_screen.dart'
    show FirstRunHeader, FirstRunIn, FirstRunLights, kFirstRunLines;
import 'balanced_text.dart';
import '../remote/knobs.dart';
import 'fit_text.dart';
import 'quick_return.dart' show BackHeaderPage;
import 'sheet_actions.dart' show SheetPrimary;
import 'training.dart' show SkillBadge;
import 'ui.dart' show BackCircle, SkipCorner;

/// Opens What to learn's page over [context]'s, and says once, as it
/// closes, what changed, as What to learn's screen says on its way out.
/// With [asked], the app is asking: the page comes up from the foot of the
/// screen, with Skip ([SkillsSheet.asked]).
Future<void> showSkillsSheet(
  BuildContext context,
  AppState app, {
  String from = 'profile',
  bool asked = false,
}) {
  HapticFeedback.selectionClick();
  Analytics.capture('skills opened', {'from': from});
  final List<String> before = List.of(app.skills);
  return Navigator.of(context, rootNavigator: asked)
      .push(
        AstuteRoute<void>(
          screen: 'skills picker',
          fullscreenDialog: asked,
          builder: (page) => asked
              ? SkillsSheet.asked(
                  app: app,
                  onDone: () => Navigator.of(page).maybePop(),
                )
              : SkillsSheet(app: app),
        ),
      )
      .whenComplete(() {
        final List<String> now = app.skills;
        if (now.join(',') == before.join(',')) return;
        Analytics.capture('skills saved', {
          'skills': now.join(','),
          'count': now.length,
          'added': now.where((k) => !before.contains(k)).length,
          'removed': before.where((k) => !now.contains(k)).length,
        });
      });
}

/// The page, laid as the goal's question is (AimScreen): the way back, the
/// question large, what a pick does, the twelve one under another, and Done
/// at the foot; any number of them picked, each kept the moment it is.
class SkillsSheet extends StatelessWidget {
  const SkillsSheet({super.key, required this.app})
    : onDone = null,
      asked = false,
      last = true,
      page = 0,
      onBack = null;

  /// Asked by the app at the end of a day (AppState.skillsAskDue): the first
  /// run's page in the app's own colours, no question before it or after,
  /// and a line on what a pick does and where to change it.
  const SkillsSheet.asked({
    super.key,
    required this.app,
    required VoidCallback this.onDone,
  }) : asked = true,
       last = true,
       page = 0,
       onBack = null;

  /// The first run's last question: the same list on the first run's black,
  /// Skip in the corner while nothing is picked.
  const SkillsSheet.firstRun({
    super.key,
    required this.app,
    required VoidCallback this.onDone,
    this.last = true,
    this.page = 5,
    this.onBack,
  }) : asked = false;

  final AppState app;

  /// The first run going on, or the evening's question put away; null on the
  /// profile, where Done goes back.
  final VoidCallback? onDone;

  /// Whether the app asks it at the end of a day.
  final bool asked;

  /// Whether the day comes next, and the button says so.
  final bool last;

  /// Which question of the first run it is, for the dots, and the way back
  /// to the one before.
  final int page;
  final VoidCallback? onBack;

  double _side(BuildContext context) =>
      onDone == null || MediaQuery.sizeOf(context).width < 380 ? 20 : 24;

  /// Picks or lets go of a skill; the areas they serve become the reader's
  /// goals (AppState.setSkills).
  void _toggle(Skill s) {
    HapticFeedback.selectionClick();
    final List<String> next = List.of(app.skills);
    if (!next.remove(s.name)) next.add(s.name);
    app.setSkills(next);
  }

  @override
  Widget build(BuildContext context) => onDone == null || asked
      ? _page(context)
      : Theme(
          data: buildAstutoTheme(Brightness.dark),
          child: Builder(builder: _page),
        );

  /// The list under the page's head: the app's own soft header from Profile;
  /// in the first run it fades out under the dots, the lights left whole.
  Widget _runUnder(
    BuildContext context, {
    required bool first,
    required Widget Function(BuildContext context, double top) builder,
  }) {
    if (!first) {
      return BackHeaderPage(
        header: Row(
          children: [
            BackCircle(onPressed: () => Navigator.of(context).maybePop()),
          ],
        ),
        builder: builder,
      );
    }
    final double head = math.max(MediaQuery.paddingOf(context).top, 12) + 4;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (box) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0x00000000), Color(0xFF000000)],
        stops: [(head + 34) / box.height, (head + 52) / box.height],
      ).createShader(box),
      child: builder(context, 0),
    );
  }

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final double foot = MediaQuery.paddingOf(context).bottom;
    final VoidCallback? on = onDone;
    // Whether a line under the title says what a pick does.
    final bool lined = on == null || asked || kFirstRunLines.value == 1;
    return Scaffold(
      key: const ValueKey('profile-skills-sheet'),
      backgroundColor: p.surface,
      body: Stack(
        children: [
          // The questions' lights, taking the colours picked.
          if (on != null &&
              !asked &&
              FirstRunLights.kEverywhere.on(app.remoteHere))
            Positioned.fill(
              child: ListenableBuilder(
                listenable: app,
                builder: (context, _) => FirstRunLights(
                  colors: FirstRunLights.of([
                    for (final String k in app.skills)
                      if (Skill.of(k) case final Skill s) s.colour,
                  ]),
                ),
              ),
            ),
          // The page runs up under the way back to the top of the screen,
          // going soft there, as Tune your mix does (BackHeaderPage), and
          // down under Done, which floats on a soft fade of the page.
          Positioned.fill(
            child: _runUnder(
              context,
              first: on != null,
              builder: (context, top) => ListView(
                key: const ValueKey('profile-skills-list'),
                padding: margins(
                  context,
                  EdgeInsets.fromLTRB(
                    _side(context),
                    // The first run's question stands right under Skip, as the
                    // page of the subjects before it.
                    on == null
                        ? top + 18
                        : math.max(MediaQuery.paddingOf(context).top, 12) +
                              4 +
                              math.max(40, SkipCorner.heightOf(context)) +
                              12,
                    _side(context),
                    (foot > 0 ? foot : 16) + SheetPrimary.height + 36,
                  ),
                ),
                children: [
                  Semantics(
                    header: true,
                    child: FitText(
                      l.skillsRowTitle,
                      maxLines: on == null ? 2 : 1,
                      minSize: 20,
                      style: AppText.display(
                        size: on == null ? 30 : 38,
                        weight: FontWeight.w600,
                        height: 1.12,
                        spacing: on == null ? -0.5 : -1,
                        color: p.ink,
                      ),
                    ),
                  ),
                  if (lined) ...[
                    const Gap(10),
                    Text(
                      on == null
                          ? l.trainingEmpty
                          : asked
                          ? l.skillsAskLine
                          : l.skillsPickLine,
                      style: AppText.body(
                        size: 15,
                        height: 1.4,
                        color: p.ink.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                  Gap(lined ? 24 : 20),
                  ListenableBuilder(
                    listenable: app,
                    builder: (context, _) => SkillRows(
                      picked: app.skills,
                      onTap: _toggle,
                      arrive: on != null,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (on != null)
            Positioned(
              top: math.max(MediaQuery.paddingOf(context).top, 12) + 4,
              left: _side(context),
              right: _side(context),
              child: ListenableBuilder(
                listenable: app,
                builder: (context, _) => asked
                    ? app.skills.isEmpty
                          ? SkipCorner(
                              key: const ValueKey('skills-skip'),
                              onTap: on,
                              inset: _side(context),
                            )
                          : const SizedBox.shrink()
                    : FirstRunHeader(
                        page: page,
                        count: page + 1,
                        onBack: onBack,
                        skipKey: const ValueKey('skills-skip'),
                        onSkip: app.skills.isEmpty ? on : null,
                      ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                height: (foot > 0 ? foot : 16) + SheetPrimary.height + 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    // Whole before the button ends: nothing of the row under
                    // it shows below.
                    stops: const [0, 0.5, 1],
                    colors: [
                      p.surface.withValues(alpha: 0),
                      p.surface,
                      p.surface,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: _side(context),
            right: _side(context),
            bottom: (foot > 0 ? foot : 16) + (on == null ? 0 : 4),
            child: ListenableBuilder(
              listenable: app,
              builder: (context, _) {
                final int n = app.skills.length;
                if (on != null && !asked) {
                  return FirstRunButton(
                    key: const ValueKey('profile-skills-done'),
                    label: last ? l.startReading : l.pathContinue,
                    onTap: on,
                  );
                }
                return SheetPrimary(
                  key: const ValueKey('profile-skills-done'),
                  label: l.skillsDone,
                  // How many are picked, quietly, beside the word.
                  leading: n == 0 ? null : _Count(n),
                  onTap: on ?? () => Navigator.of(context).maybePop(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The number picked, in a small disc of the button's own ink.
class _Count extends StatelessWidget {
  const _Count(this.n);

  final int n;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: margins(context, const EdgeInsets.symmetric(horizontal: 6)),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.onInverse.withValues(alpha: 0.14),
        borderRadius: rounded(11),
      ),
      child: Text(
        '$n',
        style: AppText.body(
          size: 13,
          weight: FontWeight.w700,
          color: p.onInverse,
        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

/// The head of the sheet: the reader's answers read, the skill they answer
/// best and the one they slip on most, each with its badge and its count;
/// before there are answers enough, what will be here.
class SkillsReading extends StatelessWidget {
  const SkillsReading({super.key, this.best, this.blind, this.onTap});

  /// Opens the skill tapped.
  final ValueChanged<Skill>? onTap;

  final SkillTally? best;
  final SkillTally? blind;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final SkillTally? b = best;
    Widget row(String label, SkillTally t) => GestureDetector(
      key: ValueKey('reading-${t.skill.name}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null ? null : () => onTap!(t.skill),
      child: Row(
        children: [
          SkillBadge(skill: t.skill, size: 40),
          const Gap.across(13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: AppText.label(
                    size: 12,
                    weight: FontWeight.w700,
                    spacing: 1.1,
                    color: p.inkMuted,
                  ),
                ),
                const Gap(3),
                Text(
                  l.skillName(t.skill.name),
                  style: AppText.display(
                    size: 19,
                    weight: FontWeight.w600,
                    height: 1.12,
                    color: p.ink,
                  ),
                ),
                const Gap(2),
                Text(
                  l.answersRightOf(t.right, t.answers),
                  style: AppText.body(size: 13, color: p.inkMuted),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: p.ink.withValues(alpha: 0.6),
            ),
        ],
      ),
    );
    // What it says is in the two labels: no title over them, and the same
    // ground as the boxes above.
    return Container(
      key: const ValueKey('profile-skills-reading'),
      padding: margins(context, const EdgeInsets.fromLTRB(16, 16, 10, 16)),
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: 0.06),
        borderRadius: rounded(22),
      ),
      child: b == null
          ? Text(
              l.readEmpty,
              style: AppText.body(size: 14, height: 1.4, color: p.inkMuted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row(l.strengthsBest, b),
                if (blind case final SkillTally w) ...[
                  Pad(
                    padding: const EdgeInsets.fromLTRB(0, 14, 6, 14),
                    child: Container(
                      height: 1,
                      color: p.ink.withValues(alpha: 0.08),
                    ),
                  ),
                  row(l.readBlind, w),
                ],
              ],
            ),
    );
  }
}

/// The twelve, one under another as the goal's six are, names at one size
/// and lines at one, the largest at which every word of the twelve fits a
/// line of its own beside the badge and the ring; where they would have to
/// go below four fifths of it, under them instead, the row's whole width
/// theirs.
class SkillRows extends StatelessWidget {
  const SkillRows({
    super.key,
    required this.picked,
    required this.onTap,
    this.arrive = false,
    this.tag = 'profile-skills',
  });

  /// What its rows' keys begin with.
  final String tag;

  /// Whether the rows come up one after the other, as the questions of the
  /// first run do.
  final bool arrive;

  final List<String> picked;
  final ValueChanged<Skill> onTap;

  static const double gap = 8;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l = context.l10n;
      final TextScaler scaler = MediaQuery.textScalerOf(context);
      final TextDirection direction = Directionality.of(context);
      // Measured as drawn: the page's own style under the row's.
      final TextStyle base = DefaultTextStyle.of(context).style;
      final List<String> names = [
        for (final Skill s in Skill.values) l.skillName(s.name),
      ];
      final List<String> lines = [
        for (final Skill s in Skill.values) l.skillLine(s.name),
      ];
      double? fit(
        List<String> texts,
        TextStyle Function(double) style,
        double room,
        double from,
        double least,
      ) => FitText.oneSize(
        texts,
        (size) => base.merge(style(size)),
        room,
        from: from,
        least: least,
        scaler: scaler,
        direction: direction,
      );
      final double beside = box.maxWidth - SkillRow.around;
      final double? name = fit(
        names,
        SkillRow.nameStyle,
        beside,
        SkillRow.largestName,
        SkillRow.largestName * 0.8,
      );
      final double? line = fit(
        lines,
        SkillRow.lineStyle,
        beside,
        SkillRow.largestLine,
        SkillRow.largestLine * 0.8,
      );
      final bool stacked = name == null || line == null;
      final double under = box.maxWidth - 2 * SkillRow.inset;
      final double nameSize = stacked
          ? fit(names, SkillRow.nameStyle, under, SkillRow.largestName, 8) ?? 8
          : name;
      final double lineSize = stacked
          ? fit(lines, SkillRow.lineStyle, under, SkillRow.largestLine, 7) ?? 7
          : line;
      // Every row as tall as the tallest, whatever its line's length (owner,
      // 23 December 2026).
      final double room = stacked ? under : beside;
      double tall(String text, TextStyle style) {
        final TextPainter painter = TextPainter(
          text: TextSpan(text: text, style: base.merge(style)),
          textDirection: direction,
          textScaler: scaler,
        )..layout(maxWidth: room);
        final double h = painter.height;
        painter.dispose();
        return h;
      }

      double words = 0;
      for (int i = 0; i < names.length; i++) {
        words = math.max(
          words,
          tall(names[i], SkillRow.nameStyle(nameSize)) +
              SkillRow.between +
              tall(lines[i], SkillRow.lineStyle(lineSize)),
        );
      }
      Widget come(int i, Widget row) => arrive
          ? FirstRunIn(
              delay: Duration(milliseconds: 80 + 55 * i),
              child: row,
            )
          : row;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (int i, Skill s) in Skill.values.indexed) ...[
            if (i > 0) const SizedBox(height: gap),
            come(
              i,
              SkillRow(
                key: ValueKey('$tag-${s.name}'),
                skill: s,
                on: picked.contains(s.name),
                onTap: () => onTap(s),
                nameSize: nameSize,
                lineSize: lineSize,
                stacked: stacked,
                words: words.ceilToDouble(),
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// One skill: its mark on a disc of its colour, its name in the
/// display face, its line, and a check that fills with its colour when it
/// is picked. No edge: a calm raised row, all its colour when
/// picked.
class SkillRow extends StatelessWidget {
  const SkillRow({
    super.key,
    required this.skill,
    required this.on,
    required this.onTap,
    this.nameSize = largestName,
    this.lineSize = largestLine,
    this.stacked = false,
    this.words = 0,
  });

  final Skill skill;
  final bool on;
  final VoidCallback onTap;
  final double nameSize;
  final double lineSize;

  /// The words under the badge and the ring rather than between them.
  final bool stacked;

  /// How tall the room for its words is, at least: the list gives every row
  /// the tallest's.
  final double words;

  /// Between the name and the line.
  static const double between = 3;

  static const double largestName = 17;
  static const double largestLine = 13;

  /// The room inside the row, the same picked or not.
  static const double inset = 14;
  static const double _badge = 40;
  static const double _ring = 24;

  /// The room a row keeps around its words, across.
  static const double around = 2 * inset + _badge + 14 + 12 + _ring;

  static TextStyle nameStyle(double size) =>
      AppText.display(size: size, weight: FontWeight.w600, height: 1.15);

  static TextStyle lineStyle(double size) =>
      AppText.body(size: size, height: 1.33);

  static const Duration _turn = Duration(milliseconds: 260);

  /// How a row stands once picked: 0 one flat colour, 1 the row as it
  /// was, edged with its colour and a breath of it within, 2 the skill's two hues.
  static const RemoteNumber kPickedLook = RemoteNumber(
    'skills.pickedLook',
    fallback: 1,
    min: 0,
    max: 2,
  );

  /// How strong that breath is, in hundredths.
  static const RemoteNumber kPickedLight = RemoteNumber(
    'skills.pickedLight',
    fallback: 16,
    min: 0,
    max: 100,
  );

  /// How much of the page's ink the empty place for its check shows, in
  /// hundredths.
  static const RemoteNumber kRing = RemoteNumber(
    'skills.ring',
    fallback: 0,
    min: 0,
    max: 30,
  );

  /// Whether its mark stands on a disc of its colour (1), or bare, in the
  /// colour itself (0).
  static const RemoteNumber kDisc = RemoteNumber(
    'skills.disc',
    fallback: 0,
    min: 0,
    max: 1,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.p;
    final bool dark = p.isDark;
    // Picked, the whole row takes the skill's colour, flat and clean, and
    // everything on it its ink; not picked, the colour is in the disc alone,
    // whole too, never a tint of it.
    final Color full = skill.hues.first;
    final Color over = inkOn(full);
    final int look = kPickedLook.value;
    // Lit rather than filled, the row keeps the page's ink.
    final bool lit = on && look == 1;
    final bool filled = on && !lit;
    final Color ink = filled ? over : p.ink;
    final String name = l.skillName(skill.name);
    final String line = l.skillLine(skill.name);
    final Widget ring = AnimatedContainer(
      duration: _turn,
      curve: Curves.easeOutCubic,
      width: _ring,
      height: _ring,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Nothing until picked, then a disc of its colour.
        color: filled
            ? over
            : lit
            ? full
            : p.ink.withValues(alpha: kRing.value / 100),
      ),
      child: AnimatedSwitcher(
        duration: _turn,
        transitionBuilder: (child, a) =>
            ScaleTransition(scale: a, child: child),
        child: on
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey('on'),
                size: 17,
                color: lit ? over : full,
              )
            : const SizedBox.shrink(key: ValueKey('off')),
      ),
    );
    final Widget words = ConstrainedBox(
      constraints: BoxConstraints(minHeight: this.words),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: nameStyle(nameSize).copyWith(color: ink)),
          const SizedBox(height: between),
          BalancedText(
            line,
            style: lineStyle(lineSize)
                .copyWith(color: ink.withValues(alpha: on ? 0.82 : 0.58)),
          ),
        ],
      ),
    );
    final bool disc = kDisc.value == 1;
    final Widget badge = Container(
      width: _badge,
      height: _badge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: !disc
            ? null
            : filled
            ? over.withValues(alpha: 0.16)
            : full,
      ),
      child: CustomPaint(
        size: Size.square(_badge * (disc ? 0.55 : 0.82)),
        painter: SkillGlyph(
          skill,
          disc || filled
              ? over
              : p.isDark
              ? full
              : skill.onPaper,
        ),
      ),
    );
    final Color ground = p.surfaceRaised;
    final double light = kPickedLight.value / 100;
    // Always a gradient, so that picking one turns it on rather than swaps
    // it: the row's own ground while it is not picked.
    final List<Color> colours = !on
        ? [ground, ground, ground]
        : switch (look) {
            0 => [full, full, full],
            2 => [full, full, skill.hues.last],
            _ => [
              Color.alphaBlend(full.withValues(alpha: light), ground),
              Color.alphaBlend(full.withValues(alpha: light * 0.5), ground),
              Color.alphaBlend(full.withValues(alpha: light * 0.2), ground),
            ],
          };
    return Semantics(
      button: true,
      selected: on,
      label: '$name. $line',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: _turn,
          curve: Curves.easeOutCubic,
          padding: margins(context, const EdgeInsets.all(inset - 1.6)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              stops: const [0, 0.45, 1],
              colors: colours,
            ),
            borderRadius: rounded(20),
            border: Border.all(
              color: full.withValues(alpha: lit ? 1 : 0),
              width: 1.6,
            ),
            boxShadow: dark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [badge, const Spacer(), ring]),
                    const Gap(10),
                    words,
                  ],
                )
              : Row(
                  children: [
                    badge,
                    const Gap.across(14),
                    Expanded(child: words),
                    const Gap.across(12),
                    ring,
                  ],
                ),
        ),
      ),
    );
  }
}
