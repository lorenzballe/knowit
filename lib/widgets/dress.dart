/// How a screen wears what the server says of it (lib/remote/style.dart):
/// the scope a screen is under, and the pieces every screen is spaced with.
library;

import 'package:flutter/material.dart';

import '../remote/style.dart';

/// What is said of the app and of the screen this is in, for whatever is
/// drawn on it. One stands at the app's root, so that a document that changes
/// the whole app's look reaches everything already on the screen.
class Dress extends InheritedWidget {
  const Dress({
    super.key,
    required this.app,
    required this.style,
    required super.child,
  });

  final AppStyle app;
  final ScreenStyle style;

  /// The style of the screen [context] is in; as built outside of one.
  static ScreenStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Dress>()?.style ??
      ScreenStyle.asBuilt;

  @override
  bool updateShouldNotify(Dress old) =>
      !identical(old.app, app) || !identical(old.style, style);
}

/// A screen, or a sheet, dressed by its [name]. `ScreenView` puts one round
/// every screen, `raiseSheet` one round every sheet.
///
/// The same widgets are here whatever is said, so that a document arriving
/// while the reader is on a screen changes how it looks and nothing it holds.
class Dressed extends StatelessWidget {
  const Dressed({super.key, required this.name, required this.child});

  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Told by the one above when the document changes.
    context.dependOnInheritedWidgetOfExactType<Dress>();
    final AppStyle app = AppStyle.now;
    final ScreenStyle style = app.screen(name);
    final MediaQueryData media = MediaQuery.of(context);
    return Dress(
      app: app,
      style: style,
      child: MediaQuery(
        data: media.copyWith(
          textScaler: LettersOf.on(media.textScaler, style.letters),
        ),
        child: child,
      ),
    );
  }
}

/// The room between two things, one above the other: `SizedBox(height: …)`,
/// but one the server can tell anew, for the whole app or on one screen.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key}) : _across = false;

  /// The room between two things side by side.
  const Gap.across(this.size, {super.key}) : _across = true;

  final double size;
  final bool _across;

  @override
  Widget build(BuildContext context) {
    final double room = Dress.of(context).gaps(AppStyle.now.gaps(size));
    return _across ? SizedBox(width: room) : SizedBox(height: room);
  }
}

/// [padding] as the server has it: each of its sides by the size it is.
/// Only what is written as sides can be told anew.
EdgeInsetsGeometry margins(BuildContext context, EdgeInsetsGeometry padding) {
  final Sizes here = Dress.of(context).margins, all = AppStyle.now.margins;
  if (here.by.isEmpty && all.by.isEmpty) return padding;
  // Never by a share: a side is often the room a phone's own bar takes, with
  // something added, and only a size said by itself is known to be ours.
  double side(double v) {
    final double w = all.by[v] ?? v;
    return here.by[w] ?? w;
  }

  return switch (padding) {
    EdgeInsets(:final left, :final top, :final right, :final bottom) =>
      EdgeInsets.fromLTRB(side(left), side(top), side(right), side(bottom)),
    EdgeInsetsDirectional(
      :final start,
      :final top,
      :final end,
      :final bottom,
    ) =>
      EdgeInsetsDirectional.fromSTEB(
        side(start),
        side(top),
        side(end),
        side(bottom),
      ),
    _ => padding,
  };
}

/// `Padding`, but one the server can tell anew ([margins]).
class Pad extends StatelessWidget {
  const Pad({super.key, required this.padding, this.child});

  final EdgeInsetsGeometry padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: margins(context, padding), child: child);
}

/// Corners [size] round, as the server has them.
BorderRadius rounded(double size) =>
    BorderRadius.circular(AppStyle.now.corners(size));

/// A page that says which screen it is, by the name the server calls it
/// (`style.screens`, docs/REMOTE.md): the name it is measured by too.
abstract interface class NamedScreen {
  String get screenName;
}

/// What stands in a screen's place where the server says so
/// (`style.screens.<name>.page`): set as the app starts (StandIn,
/// lib/screens/remote_page_screen.dart), null where nothing can.
Widget Function(String name, Widget page)? standIn;

/// [page] dressed by its own name, or by [screen] where it stands in
/// something that has none, all of it: what it reads of the palette and of
/// its margins before it draws a thing included. Every page the app opens
/// goes through here ([AstuteRoute], [AstuteRouteBuilder]).
Widget dressedPage(Widget page, [String? screen]) {
  final String? name =
      screen ?? (page is NamedScreen ? (page as NamedScreen).screenName : null);
  if (name == null) return page;
  return Dressed(name: name, child: standIn?.call(name, page) ?? page);
}

/// [builder]'s sheet, or window, dressed by [name].
WidgetBuilder dressed(String name, WidgetBuilder builder) =>
    (context) => Dressed(
      name: name,
      child: Builder(builder: builder),
    );

/// The way every page is opened: the phone's own, with the page dressed.
class AstuteRoute<T> extends MaterialPageRoute<T> {
  AstuteRoute({
    this.screen,
    required super.builder,
    super.settings,
    super.requestFocus,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.barrierDismissible,
  });

  /// Which screen it is, where what the builder makes is not itself a
  /// [NamedScreen]: a page laid in a `Scaffold` as it is opened.
  final String? screen;

  @override
  Widget buildContent(BuildContext context) => screen == null
      ? dressedPage(super.buildContent(context))
      // Built under its own dress, as a screen that has a name is.
      : dressedPage(Builder(builder: builder), screen);
}

/// The same for a page that comes in its own way.
class AstuteRouteBuilder<T> extends PageRouteBuilder<T> {
  AstuteRouteBuilder({
    required super.pageBuilder,
    super.settings,
    super.requestFocus,
    super.transitionsBuilder,
    super.transitionDuration,
    super.reverseTransitionDuration,
    super.opaque,
    super.barrierDismissible,
    super.barrierColor,
    super.barrierLabel,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
  });

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => dressedPage(super.buildPage(context, animation, secondaryAnimation));
}
