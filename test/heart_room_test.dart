import 'dart:io';

import 'package:astuto/widgets/liked_mark.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Figtree');
    final bytes = await File('assets/fonts/Figtree.ttf').readAsBytes();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });

  test('a hard card with a long tag has no room for the heart in its head', () {
    // As the owner's phone showed it: MATHS, HARD, then EXTEND THE CURVE.
    expect(
      CardTags.heartFits(
        width: 366,
        subject: 'Maths',
        tag: 'Extend the curve',
        hard: true,
      ),
      isFalse,
    );
    expect(
      CardTags.heartFits(width: 366, subject: 'Maths', tag: 'Extend the curve'),
      isTrue,
    );
    expect(
      CardTags.heartFits(width: 366, subject: 'Maths', tag: 'MRI', hard: true),
      isTrue,
    );
  });
}
