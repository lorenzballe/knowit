import 'package:flutter/widgets.dart';

/// The whole window's size, for what is measured in its coordinates
/// (`localToGlobal`, a gesture's `globalPosition`).
///
/// `MediaQuery.sizeOf` is the app's own room, and on a tablet that is a
/// column in the middle of the window (lib/main.dart, `PhoneFrame`): right
/// for laying things out, wrong for saying where on the glass they are.
Size windowSizeOf(BuildContext context) {
  final view = View.of(context);
  return view.physicalSize / view.devicePixelRatio;
}
