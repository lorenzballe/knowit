import 'package:flutter/material.dart';

import '../remote/knobs.dart';
import '../theme.dart';
import 'hand_glass.dart';

/// How tall the fade over the tab bar is, in points (`page.footFade`), on
/// Explore, its search and Profile; 0 takes it away.
const RemoteNumber kFootFade = RemoteNumber(
  'page.footFade',
  fallback: 40,
  min: 0,
  max: 80,
);

/// A page that scrolls behind the tab bar, its foot going soft into the page
/// rather than cut at a line. Under a solid bar only: under glass the page
/// shows through it.
class FootFade extends StatelessWidget {
  const FootFade({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double tall = kFootFade.value.toDouble();
    final Color ground = context.p.surface;
    return Stack(
      children: [
        Positioned.fill(child: child),
        if (!barGlass && tall > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: tall,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ground.withValues(alpha: 0), ground],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
