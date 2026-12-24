/// Three cards that open like a hand, over the words of a shelf with nothing
/// on it yet: what will stand there, in its colours, rather than a grey line
/// on an empty page.
library;

import 'package:flutter/material.dart';

class Fanned extends StatelessWidget {
  const Fanned({super.key, required this.cards, this.width = 104});

  /// Left, right, then the one in front.
  final List<Widget> cards;

  /// The width of the one in front.
  final double width;

  /// Three of the app's own cards, [icon] on the one in front.
  factory Fanned.cards(
    IconData icon, {
    Key? key,
    required Color left,
    required Color right,
    required Color front,
    Color ink = Colors.white,
  }) {
    Widget card(Color c, [Widget? child]) => AspectRatio(
      aspectRatio: .78,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(20),
        ),
        child: child,
      ),
    );
    return Fanned(
      key: key,
      cards: [
        card(left),
        card(right),
        card(front, Center(child: Icon(icon, size: 44, color: ink))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width * 2.3,
      height: width * 1.62,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 720),
        curve: Curves.easeOutBack,
        builder: (context, t, _) => Stack(
          alignment: Alignment.center,
          children: [
            for (int i = 0; i < cards.length; i++)
              Transform.translate(
                offset: switch (i) {
                  0 => Offset(-width * .46 * t, width * .06 * t),
                  1 => Offset(width * .46 * t, width * .06 * t),
                  _ => Offset.zero,
                },
                child: Transform.rotate(
                  angle: switch (i) {
                    0 => -.2 * t,
                    1 => .2 * t,
                    _ => 0,
                  },
                  child: SizedBox(
                    width: i == 2 ? width : width * .9,
                    child: cards[i],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
