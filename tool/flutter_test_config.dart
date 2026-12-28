// Runs before every camera in this folder. By itself it changes nothing.
//
// With --dart-define=FAINT=<file> every picture a camera takes is also read
// for words that cannot be told from what is behind them (support/
// faint_words.dart), one line each in that file; with
// --dart-define=PICTURES=<folder> the pictures go there, small (WIDE pixels
// across), instead of over the ones in shots/.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'support/faint_words.dart';

const String _faint = String.fromEnvironment('FAINT');
const String _pictures = String.fromEnvironment('PICTURES');
const String _least = String.fromEnvironment('LEAST', defaultValue: '2.2');
const int _wide = int.fromEnvironment('WIDE', defaultValue: 390);

/// The readings under way: a camera that writes its own files does not wait
/// for them, the end of its run does.
final List<Future<void>> _readings = [];

Future<void> _read(String name) async {
  if (_faint.isEmpty) return;
  final List<FaintWords> words = await faintWords(least: double.parse(_least));
  File(_faint).writeAsStringSync(
    [
      '== $name  ${words.length}',
      for (final FaintWords w in words) '   $w',
      '',
    ].join('\n'),
    mode: FileMode.append,
  );
}

Future<Uint8List> _small(Uint8List bytes) async {
  final ui.Codec codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: _wide,
  );
  final ui.Image small = (await codec.getNextFrame()).image;
  final ByteData? png = await small.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

/// A camera that asks for a golden.
class _Reader extends LocalFileComparator {
  _Reader(super.testFile);

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {
    final Future<void> reading = _read(golden.path);
    if (_pictures.isEmpty) {
      await super.update(golden, imageBytes);
    } else {
      final Uint8List small = await _small(imageBytes);
      File('$_pictures/${golden.path.replaceAll('/', '~')}')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(small);
    }
    await reading;
  }
}

/// A camera that writes its pictures itself.
base class _Files extends IOOverrides {
  @override
  File createFile(String path) {
    if (!path.endsWith('.png') || path.startsWith(_pictures)) {
      return super.createFile(path);
    }
    final File there = super.createFile(path);
    if (there.existsSync() &&
        there.lengthSync() > 0 &&
        !path.contains('shot')) {
      return there;
    }
    _readings.add(_read(path));
    if (_pictures.isEmpty) return there;
    Directory(_pictures).createSync(recursive: true);
    return super.createFile(
      '$_pictures/${path.split('/').skip(path.startsWith('/') ? 4 : 0).join('~')}',
    );
  }
}

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (_faint.isNotEmpty || _pictures.isNotEmpty) {
    final GoldenFileComparator now = goldenFileComparator;
    if (now is LocalFileComparator) {
      goldenFileComparator = _Reader(now.basedir.resolve('camera.dart'));
    }
    IOOverrides.global = _Files();
    tearDownAll(() => Future.wait(_readings));
  }
  await testMain();
}
