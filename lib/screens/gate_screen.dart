import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics.dart';
import '../l10n/l10n.dart';
import '../remote/gate.dart';
import '../remote/remote.dart';
import '../state/app_state.dart';
import '../store_links.dart';
import '../theme.dart';
import '../widgets/astute_sheet.dart' show showAstuteSheet;
import '../widgets/astute_window.dart';
import '../widgets/ui.dart';

/// Keeps the app behind the update gate (lib/remote/gate.dart): the screen
/// that asks for an update, or the one that says the app is paused, in
/// place of everything else while the gate is closed.
///
/// It sits above the navigator, in MaterialApp's builder, so nothing of the
/// app — no route, no sheet, no dialog — is ever drawn over it, and it is
/// decided before the app's state is: from the build, the platform, the
/// language and the document kept from the last run, all read in main()
/// before the first frame. Asked again whenever that moves: a newer
/// document taken up, the state ready.
///
/// A gate that is closed from the launch keeps the app from being built at
/// all. One that closes later, over an app already running, keeps it
/// alive and out of sight underneath — its account and its store are
/// started once per launch and must not start twice — and tells it so
/// ([closes]): it asks nothing while it is covered. Every return to the app
/// asks the server again, so a gate lifted there lifts here.
class GateKeeper extends StatefulWidget {
  const GateKeeper({super.key, required this.app, required this.child});

  final AppState app;

  /// The app: the navigator and everything on it.
  final Widget child;

  /// Whether the gate is closed over [context]'s part of the app — which
  /// is then out of sight, and must ask the reader nothing.
  static bool closes(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GateScope>()?.closed ?? false;

  @override
  State<GateKeeper> createState() => _GateKeeperState();
}

class _GateKeeperState extends State<GateKeeper> {
  /// Whether the app has been on the screen in this run. Once it has, it
  /// stays built, under any gate that closes later.
  bool _appBuilt = false;

  /// The verdict last said to measurement, so each is said once.
  GateVerdict _said = GateVerdict.open;

  final GlobalKey _appKey = GlobalKey();

  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  /// Who is looking, for the gate's rules: everything the app's state
  /// says once it is ready, and before that what the phone knows by itself
  /// — the plan and the days since the install are left out, and a pause
  /// aimed by them waits (UpdateGate.verdict).
  GateVerdict _verdict(BuildContext context) {
    final String language = Localizations.localeOf(context).languageCode;
    final AppState app = widget.app;
    final RemoteContext at = app.ready
        ? app.remoteContext(language)
        : RemoteContext(
            platform: Remote.platform,
            build: Remote.build,
            language: language,
            plus: false,
            daysSinceInstall: 0,
            now: DateTime.now(),
          );
    return UpdateGate.verdict(at, stateKnown: app.ready);
  }

  /// A return to the app, with the gate closed: the server may have lifted
  /// it meanwhile. The app's own return asks too, when it is built; the
  /// second ask is the first one's (Remote.refresh).
  Future<void> _onResume() async {
    if (!_said.closes) return;
    try {
      await Remote.refresh(await SharedPreferences.getInstance());
    } catch (_) {}
  }

  /// Says a gate that has just closed, once, after the frame that shows it.
  void _measure(GateVerdict verdict) {
    if (verdict == _said) return;
    final bool atLaunch = !_appBuilt;
    _said = verdict;
    if (!verdict.closes) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Analytics.capture('update gate shown', {
        'kind': verdict.kind.name,
        'reason': verdict.reason,
        'build': Remote.build,
        'platform': Remote.platform,
        'at_launch': atLaunch,
        'own_words': verdict.message != null,
        'remote_hash': Remote.config.hash,
      });
    });
  }

  Future<void> _update() async {
    final bool opened = await openStorePage(Remote.platform);
    Analytics.capture('update store opened', {
      'from': 'gate',
      'opened': opened,
      'build': Remote.build,
    });
  }

  /// Asks the server again at once, for the pause screen's button. True
  /// when the gate is still closed after it.
  Future<bool> _retry() async {
    bool took = false;
    try {
      took = await Remote.refresh(
        await SharedPreferences.getInstance(),
        force: true,
      );
    } catch (_) {}
    if (!mounted) return false;
    final bool still = _verdict(context).closes;
    Analytics.capture('pause retried', {
      'still_paused': still,
      'took_newer': took,
    });
    return still;
  }

  @override
  Widget build(BuildContext context) {
    final GateVerdict verdict = _verdict(context);
    _measure(verdict);
    final bool closed = verdict.closes;
    if (!closed) _appBuilt = true;
    return _GateScope(
      closed: closed,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Always first, and under its own key, so that a gate opening and
          // closing over it never builds the app again.
          if (_appBuilt)
            KeyedSubtree(
              key: _appKey,
              child: Offstage(
                offstage: closed,
                child: TickerMode(enabled: !closed, child: widget.child),
              ),
            ),
          if (closed)
            GateScreen(
              key: ValueKey(verdict.kind),
              verdict: verdict,
              platform: Remote.platform,
              onUpdate: _update,
              onRetry: _retry,
            ),
        ],
      ),
    );
  }
}

class _GateScope extends InheritedWidget {
  const _GateScope({required this.closed, required super.child});

  final bool closed;

  @override
  bool updateShouldNotify(_GateScope old) => old.closed != closed;
}

/// The gate's full screen: "Update Astute", with the way to the store, or
/// "Astute is taking a short break", with a way to try again. The picture of
/// the window that suggests an update (lib/widgets/astute_window.dart) over
/// the whole phone: the twenty cards fanned out behind the A, folded while
/// the app rests, then the words, and one button at the foot.
///
/// Public so a test, and the camera, can lay it out in every language.
class GateScreen extends StatefulWidget {
  const GateScreen({
    super.key,
    required this.verdict,
    required this.platform,
    required this.onUpdate,
    required this.onRetry,
  });

  final GateVerdict verdict;

  /// `ios`, `android`, `web`: which store the words name.
  final String platform;

  /// Opens the store, for an update.
  final VoidCallback onUpdate;

  /// Asks the server again, for a pause: true while the gate stays closed.
  final Future<bool> Function() onRetry;

  @override
  State<GateScreen> createState() => _GateScreenState();
}

class _GateScreenState extends State<GateScreen> {
  bool _trying = false;
  bool _still = false;

  bool get _updating => widget.verdict.kind == GateKind.update;

  Future<void> _retry() async {
    if (_trying) return;
    setState(() {
      _trying = true;
      _still = false;
    });
    final bool still = await widget.onRetry();
    if (!mounted) return;
    setState(() {
      _trying = false;
      _still = still;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final String language = Localizations.localeOf(context).languageCode;
    final String store = storeWordFor(widget.platform);
    final String title =
        UpdateGate.title(_updating ? 'hard' : 'pause', language) ??
        (_updating ? l.gateUpdateTitle : l.gatePauseTitle);
    final String line =
        widget.verdict.message ??
        (_updating ? l.gateUpdateLine(store) : l.gatePauseLine);
    final Uri? picture = _updating ? UpdateGate.picture : null;
    return ScreenView(
      name: _updating ? 'update gate' : 'pause',
      child: Material(
        color: p.surface,
        child: SafeArea(
          top: false,
          child: CustomMultiChildLayout(
            delegate: _GatePage(
              top: picture == null ? MediaQuery.paddingOf(context).top : 0,
            ),
            children: [
              LayoutId(
                id: _GateSlot.picture,
                child: picture == null
                    ? FanScene(folded: !_updating)
                    : PictureScene(url: picture),
              ),
              LayoutId(
                id: _GateSlot.words,
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Pad(
                        padding: const EdgeInsets.fromLTRB(28, 22, 28, 20),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: WindowWords(
                            size: kWindowTitle.value + 6,
                            title: title,
                            titleKey: const ValueKey('gate-title'),
                            body: line,
                            bodyKey: const ValueKey('gate-line'),
                            points: _updating ? updateNews(language) : const [],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              LayoutId(
                id: _GateSlot.foot,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Pad(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_updating)
                            PrimaryButton(
                              key: const ValueKey('gate-update'),
                              label: l.gateUpdateButton,
                              onPressed: widget.onUpdate,
                            )
                          else
                            PrimaryButton(
                              key: const ValueKey('gate-retry'),
                              label: _trying ? l.gatePauseTrying : l.tryAgain,
                              onPressed: _trying ? null : _retry,
                            ),
                          // A line's room is kept under the pause's button, so
                          // the words above do not move when one is said there.
                          if (_updating)
                            const Gap(14)
                          else
                            SizedBox(
                              height: 44,
                              child: Center(
                                child: AnimatedOpacity(
                                  opacity: _still ? 1 : 0,
                                  duration: const Duration(milliseconds: 240),
                                  child: Text(
                                    _still ? l.gatePauseStill : '',
                                    key: const ValueKey('gate-still'),
                                    textAlign: TextAlign.center,
                                    style: AppText.body(
                                      size: 13,
                                      height: 1.35,
                                      color: p.inkMuted,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _GateSlot { picture, words, foot }

/// The page in one screen, never a little longer than the phone: the button
/// at the foot, the words at their own height, and the picture in what is
/// left over them, up to a little under half. Only words too tall for the
/// phone, at the largest text, scroll in their own room.
class _GatePage extends MultiChildLayoutDelegate {
  _GatePage({required this.top});

  /// The status bar's height, kept clear of the app's own picture.
  final double top;

  /// The most of the page the picture takes, and the least it is worth.
  static const double _share = .45, _least = 120;

  @override
  void performLayout(Size size) {
    final BoxConstraints wide = BoxConstraints.tightFor(width: size.width);
    final Size foot = layoutChild(_GateSlot.foot, wide);
    final double room = size.height - foot.height;
    final Size words = layoutChild(
      _GateSlot.words,
      wide.copyWith(minHeight: 0, maxHeight: math.max(0, room - top - _least)),
    );
    final double picture = math.min(
      size.height * _share,
      math.max(_least, room - top - words.height),
    );
    layoutChild(
      _GateSlot.picture,
      BoxConstraints.tight(Size(size.width, picture)),
    );
    positionChild(_GateSlot.picture, Offset(0, top));
    positionChild(_GateSlot.words, Offset(0, top + picture));
    positionChild(_GateSlot.foot, Offset(0, room));
  }

  @override
  bool shouldRelayout(_GatePage old) => old.top != top;
}

/// What the new version brings, as the window's lines (`gate.news`).
List<WindowPoint> updateNews(String language) => [
  for (final n in UpdateGate.news(language)) WindowPoint(n.title, n.line),
];

/// Says that a newer version is out, on the days the server's suggestion is
/// due (UpdateGate.suggestion): what it brings, and Update or Later. True
/// when the reader chose to update; the caller opens the store.
///
/// A window rather than a screen: the build still works, and the reader is
/// free to go on with it. main.dart chooses the moment, as for every other
/// sheet.
Future<bool> showUpdateSheet(
  BuildContext context, {
  required String platform,
  String? message,
}) async {
  // With its picture already here, or with the app's own: never a hole that
  // fills in after the window has risen.
  final Uri? picture = UpdateGate.picture;
  final bool here =
      picture != null && await PictureScene.ready(context, picture);
  if (!context.mounted) return false;
  final bool? update = await showAstuteSheet<bool>(
    context,
    builder: dressed(
      'sheet update',
      (_) => UpdateSheet(
        platform: platform,
        message: message,
        picture: here ? picture : null,
      ),
    ),
  );
  return update ?? false;
}

/// The window itself. Public so a test, and the camera, can lay it out in
/// every language.
class UpdateSheet extends StatelessWidget {
  const UpdateSheet({
    super.key,
    required this.platform,
    this.message,
    this.picture,
  });

  /// `ios`, `android`: which store the words name.
  final String platform;

  /// The server's own words, said in place of the build's line.
  final String? message;

  /// The server's picture of the new version, in place of the fan.
  final Uri? picture;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String language = Localizations.localeOf(context).languageCode;
    final List<WindowPoint> points = updateNews(language);
    return AstuteWindow(
      key: const ValueKey('update-sheet'),
      title: UpdateGate.title('soft', language) ?? l.gateSoftTitle,
      // What it brings says enough by itself; without it, where it is and
      // that nothing is lost.
      body:
          message ??
          (points.isEmpty ? l.gateSoftLine(storeWordFor(platform)) : null),
      points: points,
      scene: picture == null ? const FanScene() : PictureScene(url: picture!),
      button: l.gateUpdateButton,
      goKey: const ValueKey('update-yes'),
      later: l.gateSoftLater,
      laterKey: const ValueKey('update-later'),
    );
  }
}
