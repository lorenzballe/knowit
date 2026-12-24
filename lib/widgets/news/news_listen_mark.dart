/// The mark on every button that reads the news aloud: play, the ring that
/// turns while the voice is on its way, pause while it reads. It follows
/// the app's one player, so the button pressed and the player at the foot
/// of the screen always say the same (owner, 23 December 2026).
library;

import 'package:flutter/material.dart';

import '../../courses/voice.dart' show VoicePlayer;
import '../play_wait.dart';

class NewsListenMark extends StatelessWidget {
  const NewsListenMark({
    super.key,
    required this.id,
    required this.size,
    required this.color,
  });

  /// What the button reads, by the player's id for it.
  final String id;

  /// The play mark's size; the ring stands a little wider.
  final double size;
  final Color color;

  /// Pauses or goes on where [id] is what the player has; false where it
  /// has something else, or nothing, and [id] is to be played.
  static bool toggle(String id) {
    final VoicePlayer v = VoicePlayer.instance;
    if (!v.isOn(id)) return false;
    // On its way already: a second press asks for nothing more.
    if (v.loading) return true;
    v.playing ? v.pause() : v.resume();
    return true;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: VoicePlayer.instance,
    builder: (context, _) {
      final VoicePlayer v = VoicePlayer.instance;
      final bool on = v.isOn(id);
      if (on && v.loading) {
        return SizedBox.square(
          dimension: size,
          child: OverflowBox(
            maxWidth: size * 1.24,
            maxHeight: size * 1.24,
            child: PlayWait(size: size * 1.24, color: color),
          ),
        );
      }
      return Icon(
        on && v.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
        size: size,
        color: color,
      );
    },
  );
}
