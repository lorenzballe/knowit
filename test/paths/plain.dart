/// The build's own document with its paths made of cards, courses and their
/// questions alone. The things to read and to do among them
/// (acts_test.dart) come and go with the document, without a build: a test
/// that counts a chapter's steps cannot rest on which are there today.
library;

import 'package:astuto/remote/remote.dart';

final RemoteConfig plain = RemoteConfig(
  schema: Remote.embedded.schema,
  hash: '${Remote.embedded.hash}-plain',
  parts: {
    ...Remote.embedded.parts,
    'paths': _without(Remote.embedded.parts['paths'])! as Map<String, Object?>,
  },
);

Object? _without(Object? o) => switch (o) {
  final Map<String, Object?> map => {
    for (final MapEntry(:key, :value) in map.entries) key: _without(value),
  },
  final List<Object?> list => [
    for (final Object? one in list)
      if (one is! String || !one.startsWith('step:')) _without(one),
  ],
  _ => o,
};
