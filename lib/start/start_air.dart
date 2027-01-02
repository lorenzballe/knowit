/// The air of the start, the same from its first page to the gift: three
/// soft lights that drift, small ones out of focus, a band of light that
/// crosses now and then, and the dark coming up from below them, where the
/// words and the answers stand. It is the opening's own, as it was before
/// the start was made again (owner, 2 January 2027: "the backgrounds that
/// were there at the very beginning, the right ones"); one air under every
/// page, so that going on changes the light and never cuts it.
///
/// The welcome's pages each have the three colours the opening gave them
/// (`kSceneBlooms`). From the questions on they are the reader's: the reason
/// picked, then the three subjects they love (lib/start/start_hues.dart).
library;

import 'package:flutter/material.dart';

import '../widgets/ambient.dart';
import 'start_remote.dart';

class StartAir extends StatelessWidget {
  const StartAir({
    super.key,
    required this.colours,
    required this.asks,
    this.strength = 1,
  });

  /// The three lights: at the top left, at the right, and the one under them.
  final List<Color> colours;

  /// Whether a question stands on it: the light is then seen all the way
  /// down, softer and softer, rather than ending under a picture.
  final bool asks;

  /// How strong the three are; at 0 the page is black, and has a light of
  /// its own.
  final double strength;

  static const Duration turn = Duration(milliseconds: 900);

  /// The dark over the lights: under the welcome's picture, as the opening
  /// had it, and under a question.
  static const List<double> _openAt = [0, 0.30, 0.42, 0.56, 1];
  static const List<double> _openDark = [0, 0, 0.86, 0.96, 0.98];
  static const List<double> _askDark = [0, 0.16, 0.52, 0.80, 0.94];

  @override
  Widget build(BuildContext context) {
    final double reach = kStartAirTall.value / 100;
    final List<double> askAt = [0, 0.16 * reach, 0.5 * reach, reach, 1];
    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            AmbientBlooms(colors: colours, strength: strength),
            AnimatedOpacity(
              opacity: strength > 0 ? 1 : 0,
              duration: turn,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedOpacity(
                    opacity: asks ? 0.45 : 1,
                    duration: turn,
                    child: const Bokeh(),
                  ),
                  const Align(
                    alignment: Alignment.topCenter,
                    child: LightSweep(),
                  ),
                ],
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(end: asks ? 1 : 0),
              duration: turn,
              curve: Curves.easeInOut,
              builder: (context, k, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      for (int i = 0; i < 5; i++)
                        Color.fromRGBO(
                          0,
                          0,
                          0,
                          _openDark[i] + (_askDark[i] - _openDark[i]) * k,
                        ),
                    ],
                    stops: [
                      for (int i = 0; i < 5; i++)
                        _openAt[i] + (askAt[i] - _openAt[i]) * k,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
