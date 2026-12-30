import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../books/dock_foot.dart' show DockFootless;
import '../data/pill_bank.dart' show PillBank;
import '../data/topics.dart' show kTopics;
import '../l10n/l10n.dart';
import '../measure/screens.dart';
import '../models/pill.dart';
import '../remote/page_answers.dart';
import '../remote/remote_messages.dart' show MessageAction;
import '../remote/remote_pages.dart';
import '../remote/style.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/remote_action.dart';
import '../widgets/ui.dart';
import '../widgets/web/page_messages.dart';
import '../widgets/web/web_surface_view.dart';

/// Opens the page of ours [id] (lib/remote/remote_pages.dart), where it is on
/// this phone; does nothing where it is not.
Future<void> openRemotePage(
  BuildContext context,
  AppState app,
  String id, {
  required String from,
}) async {
  final RemotePage? page = RemotePages.ready(id);
  if (page == null) return;
  await Navigator.of(context).push(
    AstuteRoute<void>(
      builder: (_) => RemotePageScreen(app: app, page: page, from: from),
    ),
  );
}

/// How far [app]'s reader is, as a page of ours is told it.
PageReader pageReaderOf(AppState app) {
  final Map<String, int> subjects = {};
  int read = 0;
  for (final String id in app.seenIds) {
    read++;
    final Pill? p = PillBank.byId(id);
    if (p == null) continue;
    for (final MapEntry(:key, :value) in kTopics.entries) {
      if (value.name != p.topic) continue;
      subjects[key] = (subjects[key] ?? 0) + 1;
      break;
    }
  }
  return PageReader(
    plus: app.isPlus,
    trial: app.remoteContext('en').trial,
    days: app.daysSinceInstall,
    streak: app.streak,
    read: read,
    subjects: subjects,
  );
}

/// A page of ours as a screen of the app: edge to edge, in the reader's theme
/// and language, with the app's own way out over it unless the page draws
/// one. What it asks for — another place of the app, something kept, the way
/// out — is done here.
class RemotePageScreen extends StatefulWidget implements NamedScreen {
  const RemotePageScreen({
    super.key,
    required this.app,
    required this.page,
    required this.from,
    this.name,
  });

  final AppState app;
  final RemotePage page;

  /// What opened it.
  final String from;

  /// The screen of the build's it stands in for ([StandIn]), or null.
  final String? name;

  @override
  String get screenName => name ?? 'page ${page.id}';

  @override
  State<RemotePageScreen> createState() => _RemotePageScreenState();
}

class _RemotePageScreenState extends State<RemotePageScreen> {
  late final PageReader _reader = pageReaderOf(widget.app);
  late final String _html = RemotePages.html(widget.page) ?? '';
  late final Object? _kept = RemotePages.keptBy(widget.page.id);

  /// What the page has put the whole screen in since it opened, and how long
  /// the turn to it is.
  PageGround? _ground;

  /// The room the app's own way out takes at the head of the page.
  static const double _bar = 52;

  bool _left = false;

  /// Once: a page that says it is over and then asks to be closed would take
  /// the screen under it along.
  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    unawaited(Navigator.of(context).maybePop());
  }

  void _heard(PageMessage message) {
    switch (message) {
      case PageClose() || PageDone(foot: true):
        _leave();
      case PageGround():
        setState(() => _ground = message);
      case PageGo(:final action):
        final MessageAction? a = MessageAction.parse(action);
        if (a == null) return;
        Analytics.capture('page asked', {
          'page': widget.page.id,
          'action': a.open,
          'id': ?a.id,
        });
        unawaited(
          runAction(context, widget.app, a, from: 'page ${widget.page.id}'),
        );
      case PageKeep(:final value):
        RemotePages.keep(widget.page.id, value);
      case PageAsks():
        unawaited(
          answerPage(widget.app, context.l10n, message, page: widget.page),
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => ScreenView(
    name: widget.screenName,
    child: DockFootless(child: Builder(builder: _built)),
  );

  Widget _built(BuildContext context) {
    final Palette p = context.p;
    final RemotePage page = widget.page;
    final Color first = (p.isDark ? page.dark : page.light) ?? p.surface;
    final Color ground = switch (_ground) {
      null => first,
      PageGround(:final colour) => colour ?? p.surface,
    };
    final EdgeInsets covered = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ground.computeLuminance() > 0.35
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: ground),
        duration: _ground?.turn ?? Duration.zero,
        builder: (context, colour, child) =>
            Scaffold(backgroundColor: colour, body: child),
        child: Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                container: true,
                label: page.titleIn(
                  Localizations.localeOf(context).languageCode,
                ),
                child: KitPageView(
                  key: ValueKey('page-${page.id}'),
                  html: _html,
                  whole: true,
                  ground: first,
                  safe: page.bar
                      ? covered.copyWith(top: covered.top + _bar)
                      : covered,
                  reader: _reader,
                  kept: _kept,
                  onMessage: _heard,
                ),
              ),
            ),
            if (page.bar)
              Positioned(
                top: covered.top + 4,
                left: 14,
                child: BackCircle(floating: true, onPressed: _leave),
              ),
          ],
        ),
      ),
    );
  }
}

/// The screens nothing takes the place of: what is bought and how, and what
/// is the reader's own to change.
const Set<String> kNeverStoodIn = {
  'paywall',
  'settings',
  'first offer',
  'trial offer',
  'gift',
  'gift end',
  'purchase success',
  'invite week',
};

/// A screen of the build's, or the page of ours the server has put in its
/// place (`style.screens.<name>.page`): once it is on this phone, and for as
/// long as the screen is open.
class StandIn extends StatefulWidget {
  const StandIn({
    super.key,
    required this.app,
    required this.name,
    required this.child,
  });

  final AppState app;
  final String name;
  final Widget child;

  @override
  State<StandIn> createState() => _StandInState();
}

class _StandInState extends State<StandIn> {
  late final RemotePage? _page = kNeverStoodIn.contains(widget.name)
      ? null
      : RemotePages.ready(AppStyle.now.screen(widget.name).page);

  @override
  Widget build(BuildContext context) => switch (_page) {
    null => widget.child,
    final RemotePage page => RemotePageScreen(
      app: widget.app,
      page: page,
      from: widget.name,
      name: widget.name,
    ),
  };
}
