import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Writes into [file] every page and sheet on the screen that scrolls by
/// only a little: less than [little] points is a screen that should have
/// stood whole (the owner, 24 December 2026).
void noteNearMiss(File file, String name, {double little = 140}) {
  for (final Element e in find.byType(Scrollable).evaluate()) {
    final ScrollableState s = (e as StatefulElement).state as ScrollableState;
    final ScrollPosition at = s.position;
    if (at.axis != Axis.vertical || !at.hasContentDimensions) continue;
    if (at.viewportDimension < 260) continue;
    if (at.maxScrollExtent < 0.5 || at.maxScrollExtent > little) continue;
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '$name: ${at.maxScrollExtent.toStringAsFixed(1)} over '
      '${at.viewportDimension.toStringAsFixed(0)}\n',
      mode: FileMode.append,
    );
  }
}
