/// The one way everything in the app is shared: a sheet with a grabber and
/// a rounded top ([ShareSheetFrame]), and under what is being sent, a row of
/// round targets ([ShareTargets]) — WhatsApp, Messages, Instagram, Telegram,
/// Copy link, More — each sending a message that is ready to go, its link
/// in it.
///
/// An app that is not on the phone is not shown: a target that opens
/// nothing is worse than none. Copy link says Copied for a moment, with a
/// tick, and then says Copy link again.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../theme.dart';
import 'brand_marks.dart';

/// The apps a message can be handed to directly.
enum ShareApp { whatsapp, messages, telegram, instagram }

/// Where each app is opened with [text] already typed.
Uri shareAppUri(ShareApp app, String text) {
  final String t = Uri.encodeComponent(text);
  return switch (app) {
    ShareApp.whatsapp => Uri.parse('whatsapp://send?text=$t'),
    // iOS reads `sms:&body=`, Android `sms:?body=`.
    ShareApp.messages => Uri.parse(
      defaultTargetPlatform == TargetPlatform.iOS
          ? 'sms:&body=$t'
          : 'sms:?body=$t',
    ),
    ShareApp.telegram => Uri.parse('tg://msg?text=$t'),
    ShareApp.instagram => Uri.parse('instagram-stories://share'),
  };
}

/// The bare scheme of each app, as the phone is asked whether it has it.
Uri _probe(ShareApp app) => switch (app) {
  ShareApp.whatsapp => Uri.parse('whatsapp://send'),
  ShareApp.messages => Uri.parse('sms:'),
  ShareApp.telegram => Uri.parse('tg://msg'),
  ShareApp.instagram => Uri.parse('instagram-stories://share'),
};

/// Whether the phone can open [uri]. A test or a shot puts its own here.
@visibleForTesting
Future<bool> Function(Uri uri) shareCanOpen = canLaunchUrl;

/// Opens [uri] in its app. A test puts its own here.
@visibleForTesting
Future<bool> Function(Uri uri) shareOpen = (uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Which apps the phone has, asked once per run.
final Map<ShareApp, bool> _installed = {};

/// Forgets what was asked, for a test that changes [shareCanOpen].
@visibleForTesting
void resetShareApps() => _installed.clear();

Future<void> _ask() async {
  if (kIsWeb) return;
  for (final ShareApp app in ShareApp.values) {
    if (_installed.containsKey(app)) continue;
    bool has;
    try {
      has = await shareCanOpen(_probe(app));
    } catch (_) {
      // No plugin behind the channel: a desktop, a test.
      has = false;
    }
    _installed[app] = has;
  }
}

/// How long Copy link says Copied.
const Duration kCopiedFor = Duration(milliseconds: 1600);

/// The sheet every share opens in: its colour, the top rounded, the grabber,
/// and the phone's own room at the foot.
class ShareSheetFrame extends StatelessWidget {
  const ShareSheetFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(22, 10, 22, 0),
    this.foot = 20,
  });

  final Widget child;
  final EdgeInsets padding;

  /// Room under the content, over the phone's own.
  final double foot;

  /// The sheet's colour: the page's on paper; at night a lifted black, so
  /// the sheet reads as a sheet over the page behind it.
  static Color colorOf(BuildContext context) =>
      context.p.isDark ? const Color(0xFF16161A) : context.p.surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 30,
            offset: Offset(0, -6),
          ),
        ],
      ),
      padding: padding.copyWith(
        bottom: padding.bottom + MediaQuery.paddingOf(context).bottom + foot,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: context.p.lineStrong,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// A title for a share sheet, centred, as a system sheet's is.
class ShareSheetTitle extends StatelessWidget {
  const ShareSheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppText.display(
      size: 19,
      weight: FontWeight.w600,
      spacing: -0.5,
      color: context.p.ink,
    ),
  );
}

/// The row of round targets.
///
/// [message] is what an app is opened with — a line, and the link in it.
/// [link] is what Copy link copies. [onMore] opens the system's own sheet;
/// [onImage], when given, sends the picture (to Instagram, where it is on
/// the phone; with [imageAlways], under "As an image" where it is not).
/// [onSent] hears where each went: `whatsapp`, `messages`, `telegram`,
/// `instagram`, `image`, `copy`, `more`.
class ShareTargets extends StatefulWidget {
  const ShareTargets({
    super.key,
    required this.message,
    required this.link,
    required this.onMore,
    this.onImage,
    this.imageAlways = false,
    this.onSent,
    this.copyKey,
    this.moreKey,
    this.imageKey,
    this.busy = false,
  });

  final String message;
  final String link;
  final Future<void> Function() onMore;
  final Future<void> Function()? onImage;
  final bool imageAlways;
  final void Function(String target)? onSent;
  final Key? copyKey;
  final Key? moreKey;
  final Key? imageKey;

  /// A picture is being made: its target waits.
  final bool busy;

  @override
  State<ShareTargets> createState() => _ShareTargetsState();
}

class _ShareTargetsState extends State<ShareTargets>
    with SingleTickerProviderStateMixin {
  bool _copied = false;

  /// The row coming in, one target after the other.
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  )..forward();
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    if (_installed.length < ShareApp.values.length) {
      _ask().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _arrive.dispose();
    super.dispose();
  }

  bool _has(ShareApp app) => _installed[app] ?? false;

  Future<void> _open(ShareApp app) async {
    HapticFeedback.lightImpact();
    bool opened;
    try {
      opened = await shareOpen(shareAppUri(app, widget.message));
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      await widget.onMore();
      widget.onSent?.call('more');
      return;
    }
    widget.onSent?.call(app.name);
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.link));
    HapticFeedback.mediumImpact();
    widget.onSent?.call('copy');
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(kCopiedFor, () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final Color plain = p.isDark ? const Color(0xFF2A2A30) : Colors.white;
    final bool insta = _has(ShareApp.instagram);
    final List<Widget> targets = [
      if (_has(ShareApp.whatsapp))
        _Target(
          key: const ValueKey('share-target-whatsapp'),
          label: 'WhatsApp',
          mark: const BrandMark(BrandMarkKind.whatsapp, size: _kMark),
          onTap: () => _open(ShareApp.whatsapp),
        ),
      if (_has(ShareApp.messages))
        _Target(
          key: const ValueKey('share-target-messages'),
          label: l.shareTargetMessages,
          mark: BrandMark(
            defaultTargetPlatform == TargetPlatform.android
                ? BrandMarkKind.messagesGoogle
                : BrandMarkKind.messagesApple,
            size: _kMark,
          ),
          onTap: () => _open(ShareApp.messages),
        ),
      if (widget.onImage != null && (insta || widget.imageAlways))
        _Target(
          key: widget.imageKey ?? const ValueKey('share-target-image'),
          label: insta ? 'Instagram' : l.shareAsImage,
          mark: insta
              ? const BrandMark(BrandMarkKind.instagram, size: _kMark)
              : null,
          fill: _Fill(plain, outline: p.line),
          icon: Icons.image_outlined,
          iconColor: insta ? Colors.white : p.ink,
          waiting: widget.busy,
          onTap: widget.busy
              ? null
              : () async {
                  HapticFeedback.lightImpact();
                  await widget.onImage!();
                  widget.onSent?.call(insta ? 'instagram' : 'image');
                },
        ),
      if (_has(ShareApp.telegram))
        _Target(
          key: const ValueKey('share-target-telegram'),
          label: 'Telegram',
          mark: const BrandMark(BrandMarkKind.telegram, size: _kMark),
          onTap: () => _open(ShareApp.telegram),
        ),
      _Target(
        key: widget.copyKey ?? const ValueKey('share-target-copy'),
        label: _copied ? l.shareCopied : l.shareCopyLink,
        fill: _Fill(
          _copied ? p.ink : plain,
          outline: _copied ? null : p.line,
        ),
        icon: _copied ? Icons.check_rounded : Icons.link_rounded,
        iconColor: _copied ? ShareSheetFrame.colorOf(context) : p.ink,
        onTap: _copy,
      ),
      _Target(
        key: widget.moreKey ?? const ValueKey('share-target-more'),
        label: l.more,
        fill: _Fill(plain, outline: p.line),
        icon: Icons.more_horiz_rounded,
        iconColor: p.ink,
        onTap: () async {
          HapticFeedback.lightImpact();
          await widget.onMore();
          widget.onSent?.call('more');
        },
      ),
    ];
    for (var i = 0; i < targets.length; i++) {
      targets[i] = _Arrive(
        controller: _arrive,
        index: i,
        count: targets.length,
        child: targets[i],
      );
    }
    // Spread across the sheet while they fit, as a system sheet's are; a
    // row longer than the sheet scrolls sideways.
    return LayoutBuilder(
      builder: (context, box) {
        const double each = 58;
        final bool fits = targets.length * each <= box.maxWidth;
        if (fits) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final Widget t in targets) Expanded(child: t)],
          );
        }
        return SizedBox(
          height: 102,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final Widget t in targets)
                Padding(padding: const EdgeInsets.only(right: 4), child: t),
            ],
          ),
        );
      },
    );
  }
}

/// How large a target's circle is.
const double _kMark = 52;

class _Fill {
  const _Fill(this.color, {this.outline});
  final Color color;
  final Color? outline;
}

/// One target rising into its place, a moment after the one before it.
class _Arrive extends StatelessWidget {
  const _Arrive({
    required this.controller,
    required this.index,
    required this.count,
    required this.child,
  });

  final AnimationController controller;
  final int index;
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double start = (index * 0.07).clamp(0.0, 0.6);
    final Animation<double> a = CurvedAnimation(
      parent: controller,
      curve: Interval(start, (start + 0.55).clamp(0.0, 1.0),
          curve: Curves.easeOutBack),
    );
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) => Opacity(
        opacity: a.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - a.value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _Target extends StatefulWidget {
  const _Target({
    super.key,
    required this.label,
    required this.onTap,
    this.fill = const _Fill(Colors.transparent),
    this.icon = Icons.circle,
    this.mark,
    this.iconColor = Colors.white,
    this.waiting = false,
  });

  final String label;
  final _Fill fill;
  final IconData icon;
  final Widget? mark;
  final Color iconColor;
  final VoidCallback? onTap;
  final bool waiting;

  @override
  State<_Target> createState() => _TargetState();
}

class _TargetState extends State<_Target> {
  bool _down = false;

  void _press(bool down) {
    if (widget.onTap == null || _down == down) return;
    if (down) HapticFeedback.selectionClick();
    setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final _Fill fill = widget.fill;
    final Widget circle = widget.mark != null && !widget.waiting
        ? widget.mark!
        : AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: _kMark,
            height: _kMark,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill.color,
              border: fill.outline == null
                  ? null
                  : Border.all(color: fill.outline!, width: 1),
            ),
            alignment: Alignment.center,
            child: widget.waiting
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: widget.iconColor,
                    ),
                  )
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, a) => ScaleTransition(
                      scale: a,
                      child: FadeTransition(opacity: a, child: child),
                    ),
                    child: Icon(
                      widget.icon,
                      key: ValueKey(widget.icon),
                      size: 25,
                      color: widget.iconColor,
                    ),
                  ),
          );
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: widget.onTap,
        child: SizedBox(
          width: 64,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: _down ? 0.9 : 1,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: circle,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 11.5,
                  weight: FontWeight.w500,
                  height: 1.2,
                  spacing: -0.1,
                  color: context.p.ink.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
