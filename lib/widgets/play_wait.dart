import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'dress.dart' show Pad;

/// Play while the voice is on its way: the play mark, with a fine ring
/// turning round it, in place of a line that says to wait (the owner, 21
/// December 2026: what turns is on its way, a sentence reads as broken).
/// The same on every player: a book, a lesson, the news, the day's cards.
class PlayWait extends StatelessWidget {
  const PlayWait({super.key, required this.size, required this.color});

  /// The ring's own width.
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CircularProgressIndicator(
            strokeWidth: size < 40 ? 2 : 3,
            strokeCap: StrokeCap.round,
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        ),
        Pad(
          padding: EdgeInsets.only(left: size * 0.05),
          child: Icon(
            CupertinoIcons.play_fill,
            size: size * 0.44,
            color: color,
          ),
        ),
      ],
    ),
  );
}
