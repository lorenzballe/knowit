/// The room the small players take at the foot of a page, given to every
/// page at once: a page pushed over the tabs finds it in its MediaQuery's
/// bottom padding, so whatever it keeps clear of the phone's foot — a
/// button, a list's last line — is clear of the player too. Each page used
/// to have to remember it, and the ones that did not had their button under
/// the player (a course's "Start").
library;

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'book_player_view.dart' show bookPlayerRoom;

/// The pages' own transition, with the room inside it. The first page is
/// the tabs, whose bar and players are laid out together (MiniDock).
class DockedPageTransitionsBuilder extends CupertinoPageTransitionsBuilder {
  const DockedPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => super.buildTransitions<T>(
    route,
    context,
    animation,
    secondaryAnimation,
    route.isFirst ? child : DockFoot(child: child),
  );
}

/// Adds the players' room to the bottom padding its child reads.
class DockFoot extends StatelessWidget {
  const DockFoot({super.key, required this.child});

  final Widget child;

  /// Whether the room is in the padding already, so a page that also asks
  /// for it by hand is not given it twice.
  static bool given(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Given>() != null;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    // With the player as it comes and goes; there from the first frame on
    // a page opened while it plays.
    tween: Tween<double>(end: bookPlayerRoom(context)),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    child: child,
    builder: (context, room, child) {
      final MediaQueryData mq = MediaQuery.of(context);
      return _Given(
        room: room,
        child: MediaQuery(
          data: mq.copyWith(
            padding: mq.padding.copyWith(bottom: mq.padding.bottom + room),
          ),
          child: child!,
        ),
      );
    },
  );
}

/// Takes the room away again, for a screen the players step aside from: a
/// screen of cards, a paywall.
class DockFootless extends StatelessWidget {
  const DockFootless({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double room =
        context.dependOnInheritedWidgetOfExactType<_Given>()?.room ?? 0;
    final MediaQueryData mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(
        padding: mq.padding.copyWith(
          bottom: (mq.padding.bottom - room).clamp(0, double.infinity),
        ),
      ),
      child: child,
    );
  }
}

class _Given extends InheritedWidget {
  const _Given({required this.room, required super.child});

  final double room;

  @override
  bool updateShouldNotify(_Given old) => old.room != room;
}
