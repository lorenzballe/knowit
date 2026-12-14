import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../analytics.dart';
import '../debug_flags.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../sync/account.dart';
import '../sync/subscription.dart';
import '../theme.dart';
import 'profile_menu.dart' show GoogleMark;
import 'astute_sheet.dart';
import 'sheet_actions.dart';

/// Where an account is offered from. Each door says it in its own words,
/// and the funnel counts them apart.
enum SignInDoor {
  /// The intro's quiet "Already have an account? Sign in": a reader coming
  /// back, on the dark ground the intro keeps whatever the theme.
  intro('intro'),

  /// Profile's "Keep your streak on a new phone".
  profile('profile'),

  /// Once, after the first finished day, when there is a streak to keep.
  firstDay('day done'),

  /// The one line under Sunday's week: "Keep your week on every phone".
  week('week');

  const SignInDoor(this.from);

  /// What the door is called in the funnel.
  final String from;
}

/// How quickly a sign-in comes back "cancelled" when no sheet was ever on
/// the screen. A person who sees Apple's or Google's sheet and backs out of
/// it takes longer than this; the cancellations App Review's phones sent
/// came back in three milliseconds, and the reader saw a button that did
/// nothing at all.
const Duration kNoSheetWithin = Duration(milliseconds: 1000);

/// One sign-in, as every door runs it: counted on the way in and on the way
/// out, the store told who the reader now is, and the funnel too.
///
/// [noSheet] is a cancellation that came back too fast to have been a
/// person's: the screen says something for it, as for a failure, rather
/// than leaving a tap that did nothing.
Future<({SignInOutcome outcome, bool noSheet})> runSignIn({
  required Account account,
  required AppState app,
  required String method,
  required String from,
}) async {
  // One at a time. A second flow started while the first sheet is up
  // cancels both, and a reader who tapped twice would get nothing. The tap
  // is counted as what it is — a sign-in already waiting — and not as the
  // reader's cancel, which is what hid a stuck Apple request for builds.
  if (account.busy) {
    _ignored(account, method: method, from: from);
    return (outcome: SignInOutcome.busy, noSheet: false);
  }
  Analytics.capture('sign in started', {'method': method, 'from': from});
  final Stopwatch took = Stopwatch()..start();
  final SignInOutcome outcome = method == 'Apple'
      ? await account.signInWithApple(app)
      : await account.signInWithGoogle(app);
  if (outcome == SignInOutcome.busy) {
    _ignored(account, method: method, from: from);
    return (outcome: outcome, noSheet: false);
  }
  final int ms = took.elapsedMilliseconds;
  final bool noSheet =
      outcome == SignInOutcome.cancelled && ms < kNoSheetWithin.inMilliseconds;
  final String? error = account.lastError;
  Analytics.capture('sign in ended', {
    'method': method,
    'outcome': outcome.name,
    'from': from,
    'ms': ms,
    if (outcome == SignInOutcome.cancelled) 'no_sheet': noSheet,
    // Which road it took — the phone's own sheet, firebase_auth's, or
    // Firebase's browser. Two rounds were spent working that out by hand.
    'route': account.lastRoute,
    // Why it did not end in a sign-in, as Apple, Google or Firebase put it:
    // an error code and its sentence, never anything the reader typed.
    // Without it, 71 failed sign-ins in a row from App Review's phones said
    // only "failed", and the one place the reason showed was a snackbar on
    // a phone nobody here was holding.
    'error': outcome != SignInOutcome.signedIn && error != null
        ? Analytics.short(error)
        : null,
  });
  if (outcome == SignInOutcome.signedIn) {
    // The account id may have changed, and the plan belongs to the reader
    // rather than to the phone.
    await Subscription.instance.switchTo(account.uid);
    final String? uid = account.uid;
    if (uid != null) {
      await Analytics.identify(
        uid,
        anonymous: !account.signedInForReal,
        method: method,
      );
    }
  }
  return (outcome: outcome, noSheet: noSheet);
}

/// A tap while a sign-in is still waiting on its sheet: which one is
/// waiting, and for how long it has.
void _ignored(
  Account account, {
  required String method,
  required String from,
}) => Analytics.capture('sign in ignored', {
  'method': method,
  'from': from,
  'busy_with': account.busyWith,
  'busy_since_ms': account.busyFor?.inMilliseconds,
});

/// Offers an account: Apple and Google on one sheet, and a way past it.
/// Returns true once the reader is signed in, and false for "Not now", a
/// sheet swiped away, or a sign-in that did not end in one.
///
/// A sign-in that fails, or a sheet that never opened, is said on this
/// sheet, under the buttons, in the reader's language: the reader is never
/// left with a button that did nothing. Backing out of Apple's or Google's
/// own sheet says nothing, because nothing went wrong.
Future<bool> showSignInSheet(
  BuildContext context, {
  required Account account,
  required AppState app,
  required SignInDoor door,
}) async {
  Analytics.capture('sign in sheet shown', {'from': door.from});
  final bool? signedIn = await showAstuteSheet<bool>(
    context,
    builder: (_) {
      final Widget sheet = SignInSheet(account: account, app: app, door: door);
      // The intro is black whatever the theme, and a paper sheet rising
      // over it would be a second app; everywhere else the sheet follows
      // the reader's choice.
      return door == SignInDoor.intro
          ? Theme(data: buildAstutoTheme(Brightness.dark), child: sheet)
          : sheet;
    },
  );
  Analytics.capture('sign in sheet closed', {
    'from': door.from,
    'signed_in': signedIn ?? false,
  });
  return signedIn ?? false;
}

/// The sheet: what an account keeps, the two ways to make one, what went
/// wrong if something did, and the way past. Public so a test can lay it
/// out in every language.
class SignInSheet extends StatefulWidget {
  const SignInSheet({
    super.key,
    required this.account,
    required this.app,
    required this.door,
    this.shownDone = false,
  });

  final Account account;
  final AppState app;
  final SignInDoor door;

  /// Laid out at its "You're in", for the review shots.
  @visibleForTesting
  final bool shownDone;

  @override
  State<SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<SignInSheet>
    with SingleTickerProviderStateMixin {
  /// The provider being signed in with, while it runs: its button turns
  /// into the waiting, and neither takes a second tap.
  String? _running;

  /// Signed in: the mark has turned into a check and the sheet is about to
  /// close.
  late bool _done = widget.shownDone;

  /// What went wrong last, said under the buttons until the next try; and,
  /// while the debug tools are on, what actually went wrong, under that. A
  /// polite sentence is the right thing for a reader and the wrong thing
  /// for the person trying to fix it.
  String? _note;
  String? _detail;

  /// A beat to see the check before the sheet goes: a controller, never a
  /// timer, so a test's pumpAndSettle sees it end.
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  Future<void> _go(String method) async {
    if (_running != null || widget.account.busy) return;
    HapticFeedback.selectionClick();
    // While Apple's or Google's sheet is up, and while the account comes
    // back, this sheet stays where it is and says so: the button that was
    // tapped turns into the waiting, the mark's ring turns.
    setState(() {
      _running = method;
      _note = null;
      _detail = null;
    });
    final result = await runSignIn(
      account: widget.account,
      app: widget.app,
      method: method,
      from: widget.door.from,
    );
    if (!mounted) return;
    if (result.outcome == SignInOutcome.signedIn) {
      setState(() => _done = true);
      HapticFeedback.lightImpact();
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.signInVeilDone,
        Directionality.of(context),
      );
      _hold.duration = Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 450 : 1100,
      );
      try {
        await _hold.forward().orCancel;
      } on TickerCanceled {
        // Gone already.
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
      return;
    }
    final String? note = _noteFor(
      method,
      result.outcome,
      noSheet: result.noSheet,
    );
    final String? raw = widget.account.lastError;
    setState(() {
      _running = null;
      _note = note;
      _detail = note != null && debugToolsOn && raw != null
          ? '$method: $raw'
          : null;
    });
  }

  /// What the reader is told, in their language.
  String? _noteFor(
    String method,
    SignInOutcome outcome, {
    required bool noSheet,
  }) {
    final l = context.l10n;
    final String failed = widget.door == SignInDoor.intro
        ? l.couldNotSignInCarryOn(method)
        : l.couldNotSignInWith(method);
    return switch (outcome) {
      SignInOutcome.signedIn => null,
      SignInOutcome.cancelled => noSheet ? failed : null,
      SignInOutcome.failed => failed,
      SignInOutcome.unavailable => l.signInNotAvailableBuild,
      // A sign-in already waiting says so on its own button.
      SignInOutcome.busy => null,
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // A sign-in started from somewhere else, still waiting on its sheet,
    // holds these buttons too, and says so on its own.
    listenable: widget.account,
    builder: (context, _) => PopScope(
      // A sign-in under way is not dropped by a tap on the dim.
      canPop: _running == null,
      child: AstuteSheet(
        key: const ValueKey('sign-in-sheet'),
        child: _body(context),
      ),
    ),
  );

  Widget _body(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final bool back = widget.door == SignInDoor.intro;
    final (String ask, String askLine) = switch (widget.door) {
      SignInDoor.intro => (l.signInWelcomeTitle, l.signInWelcomeLine),
      SignInDoor.profile => (l.keepStreakOnNewPhone, l.keepStreakLine),
      SignInDoor.firstDay => (l.keepStreakTitle, l.keepStreakLine),
      SignInDoor.week => (l.weekSheetAccount, l.keepStreakLine),
    };
    final String? note = _note;
    final String? detail = _detail;
    final String? waiting = _running ?? widget.account.busyWith;
    final bool free = waiting == null && !widget.account.busy && !_done;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final String title = _done
        ? l.signInVeilDone
        : _running != null
        ? l.signingInWithMethod(_running!)
        : ask;
    final String line = _done || _running != null ? l.signInVeilLine : askLine;
    final Duration swap = Duration(milliseconds: still ? 0 : 260);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AstuteEmblem(
              key: const ValueKey('sign-in-emblem'),
              state: _done
                  ? EmblemState.done
                  : waiting != null
                  ? EmblemState.waiting
                  : EmblemState.idle,
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            header: true,
            liveRegion: true,
            child: AnimatedSwitcher(
              duration: swap,
              child: Text(
                title,
                key: ValueKey(title),
                textAlign: TextAlign.center,
                style: AppText.display(
                  size: 26,
                  weight: FontWeight.w600,
                  height: 1.12,
                  spacing: -0.5,
                  color: p.ink,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: swap,
            child: Text(
              line,
              key: ValueKey(line),
              textAlign: TextAlign.center,
              style: AppText.body(size: 15, height: 1.4, color: p.inkMuted),
            ),
          ),
          const SizedBox(height: 24),
          AnimatedSize(
            duration: swap,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _done
                ? const SizedBox(width: double.infinity, height: 18)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProviderButton(
                        key: const ValueKey('sign-in-apple'),
                        label: waiting == 'Apple'
                            ? l.signingIn
                            : back
                            ? l.continueWithApple
                            : l.signInWithApple,
                        leading: (ink) =>
                            Icon(Icons.apple, size: 22, color: ink),
                        solid: true,
                        busy: waiting == 'Apple',
                        enabled: free,
                        onTap: () => _go('Apple'),
                      ),
                      const SizedBox(height: 10),
                      _ProviderButton(
                        key: const ValueKey('sign-in-google'),
                        label: waiting == 'Google'
                            ? l.signingIn
                            : back
                            ? l.continueWithGoogle
                            : l.signInWithGoogle,
                        leading: (_) => const GoogleMark(size: 19),
                        solid: false,
                        busy: waiting == 'Google',
                        enabled: free,
                        onTap: () => _go('Google'),
                      ),
                      // Said where the reader is looking, and read out as it
                      // changes.
                      if (note != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              note,
                              key: const ValueKey('sign-in-note'),
                              textAlign: TextAlign.center,
                              style: AppText.body(
                                size: 13.5,
                                weight: FontWeight.w500,
                                height: 1.4,
                                color: p.alert,
                              ),
                            ),
                          ),
                        ),
                      if (detail != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: SelectableText(
                            detail,
                            key: const ValueKey('sign-in-detail'),
                            textAlign: TextAlign.center,
                            style: AppText.body(size: 11.5, color: p.inkFaint),
                          ),
                        ),
                      const SizedBox(height: 4),
                      SheetSecondary(
                        key: const ValueKey('sign-in-not-now'),
                        label: l.signInNotNow,
                        onTap: waiting == null
                            ? () => Navigator.of(context).pop(false)
                            : null,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Apple's or Google's way in, as round as every sheet's answer: Apple on
/// the page's reversed pair, Google on a quiet tonal pill under it. A
/// finger high at least, and as tall again as a longer language or a
/// larger text size needs: the words wrap rather than end in dots. While
/// its sign-in runs it carries a small turning ring in place of its mark.
class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    super.key,
    required this.label,
    required this.leading,
    required this.solid,
    required this.busy,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final Widget Function(Color ink) leading;
  final bool solid;
  final bool busy;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.p;
    final Color ink = solid ? p.onInverse : p.ink;
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: enabled || busy ? 1 : 0.4,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: solid
                  ? p.inverse
                  : p.ink.withValues(alpha: p.isDark ? 0.08 : 0.05),
              borderRadius: BorderRadius.circular(27),
              border: solid
                  ? null
                  : Border.all(
                      color: p.ink.withValues(alpha: p.isDark ? 0.12 : 0.08),
                      width: 0.8,
                    ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Center(
                    child: busy
                        ? SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              strokeCap: StrokeCap.round,
                              value: still ? 0.7 : null,
                              color: ink,
                              backgroundColor: ink.withValues(alpha: 0.18),
                            ),
                          )
                        : leading(ink),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      size: 16,
                      weight: FontWeight.w600,
                      spacing: -0.2,
                      color: ink,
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
