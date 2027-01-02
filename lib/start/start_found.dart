/// How the reader found the app: six posters, one tap. In each of them what is
/// found is the app's own letter: what a friend says, who made a video, an
/// app among the others, under the lens, with headphones on, on a map.
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../state/personal_answers.dart';
import 'start_look.dart';
import 'start_model.dart';
import 'start_posters.dart';
import 'start_remote.dart';

class StartFound extends StatelessWidget {
  const StartFound({super.key, required this.model});

  final StartModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final StartGeo geo = StartGeo.of(context);
    return StartPageFrame(
      title: StartTitle(l.startFoundTitle),
      sub: StartSub(l.startFoundLine),
      needs: geo.pick(440, middle: 400, small: 340),
      child: StartPosters(
        all: [
          for (final String name in kStartFinders.value)
            for (final FoundBy f in FoundBy.values.where((f) => f.name == name))
              StartPoster(
                id: ValueKey('start-found-${f.name}'),
                name: l.startFoundBy(f.name),
                says: l.startFoundBy(f.name).replaceAll('\n', ' '),
                ground: Color(_drawings[f]!.ground),
                dark: f == FoundBy.press,
                art: (shown) => FoundPoster(f, shown),
                on: model.found == f,
                onTap: () => model.sayFound(f),
              ),
        ],
      ),
    );
  }
}

/// One of the six drawings, as far in as [shown] says: the rings open, and
/// what stands on them comes from where such a thing would.
class FoundPoster extends CustomPainter {
  FoundPoster(this.by, this.shown) : super(repaint: shown);

  final FoundBy by;
  final Animation<double> shown;

  @override
  void paint(Canvas canvas, Size size) {
    final _Drawing d = _drawings[by]!;
    final double u = size.height / SkillPoster.grid.height, t = shown.value;
    double part(int i) =>
        Curves.easeOutCubic.transform((t * 1.5 - 0.17 * i).clamp(0.0, 1.0));
    final Paint fill = Paint();
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width - SkillPoster.grid.width * u, 0)
      ..scale(u)
      ..drawCircle(d.centre, 86 * part(0), fill..color = Color(d.outer))
      ..drawCircle(d.centre, 61 * part(1), fill..color = Color(d.inner));
    for (final (int i, _Part p) in d.parts.indexed) {
      final double away = 1 - part(2 + i);
      canvas
        ..save()
        ..translate(p.at.dx + p.from.dx * away, p.at.dy + p.from.dy * away)
        ..translate(p.about.dx, p.about.dy)
        ..rotate((p.turn + p.spin * away) * 0.0174533)
        ..translate(-p.about.dx, -p.about.dy);
      for (final (int colour, double wide, String path) in p.marks) {
        canvas.drawPath(
          startPath(path),
          wide == 0
              ? (fill..color = Color(colour))
              : (line
                  ..color = Color(colour)
                  ..strokeWidth = wide),
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FoundPoster old) => old.by != by || old.shown != shown;
}

/// A drawing on the grid of the posters ([SkillPoster.grid]).
class _Drawing {
  const _Drawing({
    required this.ground,
    required this.centre,
    required this.outer,
    required this.inner,
    required this.parts,
  });

  final int ground;
  final Offset centre;
  final int outer;
  final int inner;
  final List<_Part> parts;
}

/// What comes in together: where from and turned how much, where it stands
/// ([at], turned by [turn] about [about]), and its marks: a colour, how wide
/// a line (0: filled), an outline.
class _Part {
  const _Part({
    required this.from,
    required this.spin,
    required this.at,
    required this.turn,
    required this.about,
    required this.marks,
  });

  final Offset from;
  final double spin;
  final Offset at;
  final double turn;
  final Offset about;
  final List<(int, double, String)> marks;
}

const Map<FoundBy, _Drawing> _drawings = {
  FoundBy.friend: _Drawing(
    ground: 0xFFFF2E6E,
    centre: Offset(106, 108),
    outer: 0xFFFF5C8E,
    inner: 0xFFFF8FB0,
    parts: [
      _Part(
        from: Offset(90, 60),
        spin: 14,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(106, 108),
        marks: [
          (
            0xFFFFF3DC,
            0,
            'M83 63 H131 a25 25 0 0 1 25 25 V107 a25 25 0 0 1 -11 20 C146 136 150 143 157 149 C142 149 130 143 123 132 H83 a25 25 0 0 1 -25 -25 V88 a25 25 0 0 1 25 -25 Z',
          ),
          (
            0xFF4A0620,
            0,
            'M100.44 75.5 H113.69 C114.92 75.5 114.92 76.59 113.69 77 C112.74 77.41 112.46 77.96 112.74 78.78 L125.03 115.95 C125.44 117.18 125.99 117.72 126.95 117.86 C128.04 118.13 128.04 119.5 126.95 119.5 H113.01 C111.92 119.5 111.92 118.13 113.01 117.86 C114.92 117.59 115.74 116.9 115.2 115.4 L111.51 103.79 H96.34 L93.33 113.76 C92.79 115.81 94.15 117.31 97.3 117.86 C98.52 118.13 98.52 119.5 97.3 119.5 H87.46 C86.23 119.5 86.23 118.13 87.46 117.86 C89.78 117.45 91.01 115.95 91.83 113.21 L101.94 79.74 C102.35 78.37 101.53 77.55 100.44 77.14 C99.21 76.73 99.21 75.5 100.44 75.5 Z M103.58 79.74 L96.89 102.15 H110.82 Z',
          ),
        ],
      ),
      _Part(
        from: Offset(-80, 40),
        spin: -14,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(106, 108),
        marks: [
          (
            0xFFFFC93C,
            0,
            'M35 118 H62 a18 18 0 0 1 0 36 H42 C37 160 29 163 20 163 C24 159 26 155 26 151 a18 18 0 0 1 9 -33 Z',
          ),
          (
            0xFF4A0620,
            0,
            'M32.6 136 a3.4 3.4 0 1 0 6.8 0 a3.4 3.4 0 1 0 -6.8 0 ZM45.1 136 a3.4 3.4 0 1 0 6.8 0 a3.4 3.4 0 1 0 -6.8 0 ZM57.6 136 a3.4 3.4 0 1 0 6.8 0 a3.4 3.4 0 1 0 -6.8 0 Z',
          ),
        ],
      ),
    ],
  ),
  FoundBy.video: _Drawing(
    ground: 0xFF7A3DFF,
    centre: Offset(106, 108),
    outer: 0xFF9462FF,
    inner: 0xFFB694FF,
    parts: [
      _Part(
        from: Offset(0, 130),
        spin: 0,
        at: Offset(5, 7),
        turn: 8,
        about: Offset(100, 112),
        marks: [
          (
            0xFF1C0659,
            0,
            'M79 50 H119 a15 15 0 0 1 15 15 V185 a15 15 0 0 1 -15 15 H79 a15 15 0 0 1 -15 -15 V65 a15 15 0 0 1 15 -15 Z',
          ),
          (
            0xFFFF8FB8,
            0,
            'M79.5 55.5 H118.5 a10 10 0 0 1 10 10 V185.5 a10 10 0 0 1 -10 10 H79.5 a10 10 0 0 1 -10 -10 V65.5 a10 10 0 0 1 10 -10 Z',
          ),
          (
            0xFF2A0B78,
            0,
            'M90.8 59.5 H107.2 a2.8 2.8 0 0 1 2.8 2.8 V62.3 a2.8 2.8 0 0 1 -2.8 2.8 H90.8 a2.8 2.8 0 0 1 -2.8 -2.8 V62.3 a2.8 2.8 0 0 1 2.8 -2.8 Z',
          ),
          (0xFFFFF3DC, 0, 'M80 104 a19 19 0 1 0 38 0 a19 19 0 1 0 -38 0 Z'),
          (0xFF1C0659, 0, 'M93.500 93.500 L110 104 L93.500 114.500 Z'),
          (
            0xFF1C0659,
            0,
            'M73.5 146 a9.5 9.5 0 1 0 19 0 a9.5 9.5 0 1 0 -19 0 Z',
          ),
          (
            0xFFFFF3DC,
            0,
            'M81.16 139.7 H84.84 C85.18 139.7 85.18 140 84.84 140.12 C84.57 140.23 84.5 140.38 84.57 140.61 L87.98 150.91 C88.1 151.26 88.25 151.41 88.51 151.45 C88.82 151.52 88.82 151.9 88.51 151.9 H84.65 C84.35 151.9 84.35 151.52 84.65 151.45 C85.18 151.37 85.41 151.18 85.26 150.76 L84.23 147.54 H80.03 L79.19 150.31 C79.04 150.88 79.42 151.29 80.29 151.45 C80.63 151.52 80.63 151.9 80.29 151.9 H77.57 C77.22 151.9 77.22 151.52 77.57 151.45 C78.21 151.33 78.55 150.91 78.78 150.16 L81.58 140.87 C81.7 140.5 81.47 140.27 81.16 140.15 C80.82 140.04 80.82 139.7 81.16 139.7 Z M82.04 140.87 L80.18 147.09 H84.04 Z',
          ),
          (0xFFFFF3DC, 3.6, 'M98 143 H119 M98 150.500 H111'),
        ],
      ),
      _Part(
        from: Offset(0, 90),
        spin: 0,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(106, 108),
        marks: [
          (
            0xFFFF2E6E,
            0,
            'M152 117.00 C140.00 109.00 141.00 99.00 147.00 99.00 C150.00 99.00 152 101.00 152 103.00 C152 101.00 154.00 99.00 157.00 99.00 C163.00 99.00 164.00 109.00 152 117.00 Z',
          ),
          (
            0xFFFFC93C,
            0,
            'M151 82.30 C142.60 76.70 143.30 69.70 147.50 69.70 C149.60 69.70 151 71.10 151 72.50 C151 71.10 152.40 69.70 154.50 69.70 C158.70 69.70 159.40 76.70 151 82.30 Z',
          ),
        ],
      ),
    ],
  ),
  FoundBy.store: _Drawing(
    ground: 0xFF2563FF,
    centre: Offset(110, 112),
    outer: 0xFF4C83FF,
    inner: 0xFF7CA6FF,
    parts: [
      _Part(
        from: Offset(0, 120),
        spin: 0,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(110, 112),
        marks: [
          (
            0xFFC3D6FF,
            0,
            'M69 70 H81 a9 9 0 0 1 9 9 V91 a9 9 0 0 1 -9 9 H69 a9 9 0 0 1 -9 -9 V79 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFFF8FB8,
            0,
            'M107 70 H119 a9 9 0 0 1 9 9 V91 a9 9 0 0 1 -9 9 H107 a9 9 0 0 1 -9 -9 V79 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFC3D6FF,
            0,
            'M145 70 H157 a9 9 0 0 1 9 9 V91 a9 9 0 0 1 -9 9 H145 a9 9 0 0 1 -9 -9 V79 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFF9DBBFF,
            0,
            'M31 108 H43 a9 9 0 0 1 9 9 V129 a9 9 0 0 1 -9 9 H31 a9 9 0 0 1 -9 -9 V117 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFFFF3DC,
            0,
            'M69 108 H81 a9 9 0 0 1 9 9 V129 a9 9 0 0 1 -9 9 H69 a9 9 0 0 1 -9 -9 V117 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFFFC93C,
            0,
            'M145 108 H157 a9 9 0 0 1 9 9 V129 a9 9 0 0 1 -9 9 H145 a9 9 0 0 1 -9 -9 V117 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFF4C83FF,
            0,
            'M31 146 H43 a9 9 0 0 1 9 9 V167 a9 9 0 0 1 -9 9 H31 a9 9 0 0 1 -9 -9 V155 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFF35C894,
            0,
            'M69 146 H81 a9 9 0 0 1 9 9 V167 a9 9 0 0 1 -9 9 H69 a9 9 0 0 1 -9 -9 V155 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFC3D6FF,
            0,
            'M107 146 H119 a9 9 0 0 1 9 9 V167 a9 9 0 0 1 -9 9 H107 a9 9 0 0 1 -9 -9 V155 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFC3D6FF,
            0,
            'M145 146 H157 a9 9 0 0 1 9 9 V167 a9 9 0 0 1 -9 9 H145 a9 9 0 0 1 -9 -9 V155 a9 9 0 0 1 9 -9 Z',
          ),
        ],
      ),
      _Part(
        from: Offset(0, -90),
        spin: 20,
        at: Offset(0, 0),
        turn: -7,
        about: Offset(113, 123),
        marks: [
          (
            0xFF0B1B66,
            0,
            'M103 100 H127 a15 15 0 0 1 15 15 V139 a15 15 0 0 1 -15 15 H103 a15 15 0 0 1 -15 -15 V115 a15 15 0 0 1 15 -15 Z',
          ),
          (
            0xFF0A0A0E,
            0,
            'M101 96 H125 a15 15 0 0 1 15 15 V135 a15 15 0 0 1 -15 15 H101 a15 15 0 0 1 -15 -15 V111 a15 15 0 0 1 15 -15 Z',
          ),
          (
            0xFFFFF3DC,
            0,
            'M107.22 104.5 H118.37 C119.4 104.5 119.4 105.42 118.37 105.76 C117.56 106.11 117.33 106.57 117.56 107.26 L127.9 138.51 C128.25 139.55 128.71 140.01 129.51 140.12 C130.43 140.35 130.43 141.5 129.51 141.5 H117.79 C116.87 141.5 116.87 140.35 117.79 140.12 C119.4 139.89 120.09 139.32 119.63 138.05 L116.53 128.29 H103.77 L101.25 136.67 C100.79 138.4 101.93 139.66 104.58 140.12 C105.61 140.35 105.61 141.5 104.58 141.5 H96.3 C95.27 141.5 95.27 140.35 96.3 140.12 C98.26 139.78 99.29 138.51 99.98 136.21 L108.48 108.06 C108.83 106.91 108.14 106.22 107.22 105.88 C106.19 105.53 106.19 104.5 107.22 104.5 Z M109.86 108.06 L104.23 126.91 H115.95 Z',
          ),
        ],
      ),
    ],
  ),
  FoundBy.search: _Drawing(
    ground: 0xFF079A6B,
    centre: Offset(100, 106),
    outer: 0xFF12AE7B,
    inner: 0xFF35C894,
    parts: [
      _Part(
        from: Offset(110, 110),
        spin: 0,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(100, 106),
        marks: [
          (0xFF04352B, 17, 'M132 142 L168 178'),
          (0xFFFFC93C, 17, 'M128 138 L137 147'),
          (0xFFFFF3DC, 0, 'M56 111 a44 44 0 1 0 88 0 a44 44 0 1 0 -88 0 Z'),
          (0xFF04352B, 0, 'M66 111 a34 34 0 1 0 68 0 a34 34 0 1 0 -68 0 Z'),
          (
            0xFFFFF3DC,
            0,
            'M93.46 90 H106.27 C107.45 90 107.45 91.06 106.27 91.45 C105.34 91.85 105.08 92.38 105.34 93.17 L117.22 129.07 C117.62 130.26 118.14 130.78 119.07 130.92 C120.12 131.18 120.12 132.5 119.07 132.5 H105.61 C104.55 132.5 104.55 131.18 105.61 130.92 C107.45 130.65 108.25 129.99 107.72 128.54 L104.15 117.32 H89.5 L86.6 126.96 C86.07 128.94 87.39 130.39 90.43 130.92 C91.61 131.18 91.61 132.5 90.43 132.5 H80.92 C79.74 132.5 79.74 131.18 80.92 130.92 C83.17 130.52 84.36 129.07 85.15 126.43 L94.91 94.09 C95.31 92.77 94.52 91.98 93.46 91.58 C92.27 91.19 92.27 90 93.46 90 Z M96.5 94.09 L90.03 115.74 H103.49 Z',
          ),
          (0xFF35C894, 4.2, 'M76.500 103 a25.500 25.500 0 0 1 8.500 -12.500'),
        ],
      ),
    ],
  ),
  FoundBy.press: _Drawing(
    ground: 0xFFFFB000,
    centre: Offset(108, 110),
    outer: 0xFFFFC340,
    inner: 0xFFFFD777,
    parts: [
      _Part(
        from: Offset(0, 110),
        spin: 0,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(108, 110),
        marks: [
          (
            0xFF3A2200,
            0,
            'M97.22 97 H117.41 C119.28 97 119.28 98.66 117.41 99.29 C115.95 99.91 115.53 100.75 115.95 101.99 L134.68 158.59 C135.3 160.46 136.13 161.3 137.59 161.5 C139.25 161.92 139.25 164 137.59 164 H116.37 C114.7 164 114.7 161.92 116.37 161.5 C119.28 161.09 120.53 160.05 119.7 157.76 L114.08 140.07 H90.98 L86.4 155.26 C85.57 158.38 87.65 160.67 92.44 161.5 C94.31 161.92 94.31 164 92.44 164 H77.46 C75.58 164 75.58 161.92 77.46 161.5 C80.99 160.88 82.87 158.59 84.11 154.43 L99.51 103.45 C100.14 101.37 98.89 100.12 97.22 99.5 C95.35 98.87 95.35 97 97.22 97 Z M102.01 103.45 L91.81 137.57 H113.04 Z',
          ),
        ],
      ),
      _Part(
        from: Offset(0, -120),
        spin: 0,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(108, 110),
        marks: [
          (0xFF3A2200, 9, 'M65 130 V115 a43 43 0 0 1 86 0 V130'),
          (
            0xFFF0560C,
            0,
            'M64 118 H66 a9 9 0 0 1 9 9 V148 a9 9 0 0 1 -9 9 H64 a9 9 0 0 1 -9 -9 V127 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFF0560C,
            0,
            'M150 118 H152 a9 9 0 0 1 9 9 V148 a9 9 0 0 1 -9 9 H150 a9 9 0 0 1 -9 -9 V127 a9 9 0 0 1 9 -9 Z',
          ),
          (
            0xFFFFF3DC,
            0,
            'M74.25 123 H74.25 a3.25 3.25 0 0 1 3.25 3.25 V148.75 a3.25 3.25 0 0 1 -3.25 3.25 H74.25 a3.25 3.25 0 0 1 -3.25 -3.25 V126.25 a3.25 3.25 0 0 1 3.25 -3.25 Z',
          ),
          (
            0xFFFFF3DC,
            0,
            'M141.75 123 H141.75 a3.25 3.25 0 0 1 3.25 3.25 V148.75 a3.25 3.25 0 0 1 -3.25 3.25 H141.75 a3.25 3.25 0 0 1 -3.25 -3.25 V126.25 a3.25 3.25 0 0 1 3.25 -3.25 Z',
          ),
        ],
      ),
    ],
  ),
  FoundBy.elsewhere: _Drawing(
    ground: 0xFFFF6A1A,
    centre: Offset(108, 110),
    outer: 0xFFFF8743,
    inner: 0xFFFFAA73,
    parts: [
      _Part(
        from: Offset(0, 60),
        spin: 0,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(108, 110),
        marks: [
          (0xFFFFF3DC, 0, 'M30 146 L70 133 V180 H30 Z'),
          (0xFFFFD79C, 0, 'M70 133 L110 146 V180 H70 Z'),
          (0xFFFFF3DC, 0, 'M110 146 L150 133 V180 H110 Z'),
          (0xFFFFD79C, 0, 'M150 133 L190 146 V180 H150 Z'),
          (
            0xFFF0560C,
            3.8,
            'M42 163 l6 -2 M56 159 l6 -1.500 M70 157 l6 1 M84 160 l6 1.500',
          ),
        ],
      ),
      _Part(
        from: Offset(0, -130),
        spin: 0,
        at: Offset(0, 0),
        turn: 0,
        about: Offset(108, 110),
        marks: [
          (
            0xFF3A1200,
            0,
            'M108 158 C100 138 72 124 72 94 a36 36 0 0 1 72 0 C144 124 116 138 108 158 Z',
          ),
          (0xFFFFF3DC, 0, 'M83 94 a25 25 0 1 0 50 0 a25 25 0 1 0 -50 0 Z'),
          (
            0xFF3A1200,
            0,
            'M103 79 H112.04 C112.88 79 112.88 79.75 112.04 80.02 C111.39 80.3 111.2 80.68 111.39 81.24 L119.77 106.58 C120.05 107.42 120.43 107.79 121.08 107.88 C121.82 108.07 121.82 109 121.08 109 H111.57 C110.83 109 110.83 108.07 111.57 107.88 C112.88 107.7 113.44 107.23 113.07 106.2 L110.55 98.29 H100.21 L98.16 105.09 C97.79 106.48 98.72 107.51 100.86 107.88 C101.7 108.07 101.7 109 100.86 109 H94.15 C93.31 109 93.31 108.07 94.15 107.88 C95.74 107.6 96.57 106.58 97.13 104.71 L104.03 81.89 C104.31 80.96 103.75 80.4 103 80.12 C102.16 79.84 102.16 79 103 79 Z M105.15 81.89 L100.58 97.17 H110.08 Z',
          ),
        ],
      ),
    ],
  ),
};
