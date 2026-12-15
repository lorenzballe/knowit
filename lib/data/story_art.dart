/// The drawings of every true story, a frame at a time.
///
/// A story written to be played ([StoryScene]) is told in frames: its
/// scenes, the question it stops on, and what happened. Each frame is drawn
/// full width at the top of the story player, from the scene vocabulary in
/// lib/widgets/explore/story_art.dart: a backdrop and a few props placed on
/// it, specific to the story (a New York street, a car with diplomatic
/// plates, a stack of tickets, a counter that ticks up, pins on a map).
///
/// The frames are kept here, by card id, beside the card rather than in it,
/// so a story's drawing can be redrawn without touching the card. A story
/// with no frames here is drawn from its glyphs ([fallbackArt]), so every
/// story gets a scene, never a lone icon.
library;

import '../models/pill.dart';
import '../widgets/explore/story_art.dart';

/// A story's frames: one per scene, the question's (or the last scene's,
/// asking, when it has none of its own), and what happened.
class StoryFrames {
  const StoryFrames(this.scenes, this.outcome, {this.ask});

  final List<StoryArt> scenes;
  final StoryArt? ask;
  final StoryArt outcome;
}

typedef _I = ArtItem;
typedef _A = StoryArt;
typedef _P = Prop;
typedef _B = Backdrop;

/// Every story's frames, by card id.
const Map<String, StoryFrames> kStoryFrames = {
  // Diplomats' unpaid parking tickets in New York.
  'economics-corruption-2': StoryFrames(
    [
      _A(_B.city, [
        _I(_P.building, 0.16, 0.86, 0.62, text: 'UN', depth: 0.2),
        _I(_P.flag, 0.42, 0.62, 0.3, text: 'UN', depth: 0.3),
        _I(_P.car, 0.58, 0.97, 0.3, text: 'D 1997', depth: 0.8),
        _I(_P.ticket, 0.86, 0.9, 0.36, text: '\$55', n: 4, tilt: 8, depth: 1),
      ]),
      _A(_B.map, [
        _I(_P.pin, 0.28, 0.48, 0.3, text: 'NORWAY', depth: 0.6),
        _I(_P.pin, 0.52, 0.42, 0.26, text: 'SWEDEN', depth: 0.5),
        _I(_P.pin, 0.8, 0.5, 0.28, text: 'JAPAN', depth: 0.7),
        _I(
          _P.counter,
          0.5,
          0.96,
          0.3,
          n: 0,
          from: 9,
          text: 'tickets each',
          depth: 1,
        ),
      ]),
      _A(_B.map, [
        _I(_P.pin, 0.2, 0.44, 0.28, text: 'KUWAIT', hot: true, depth: 0.6),
        _I(_P.pin, 0.48, 0.38, 0.26, text: 'EGYPT', hot: true, depth: 0.5),
        _I(_P.pin, 0.78, 0.46, 0.28, text: 'CHAD', hot: true, depth: 0.7),
        _I(
          _P.counter,
          0.5,
          0.96,
          0.26,
          n: 100,
          pre: '+',
          text: 'tickets each',
          hot: true,
          depth: 1,
        ),
      ]),
      _A(_B.city, [
        _I(_P.calendar, 0.16, 0.5, 0.36, text: 'NOV 2002', depth: 0.3),
        _I(_P.car, 0.52, 0.97, 0.32, text: 'D 2002', depth: 0.8),
        _I(
          _P.stamp,
          0.66,
          0.6,
          0.26,
          text: 'PLATES TAKEN',
          hot: true,
          depth: 1,
        ),
      ]),
    ],
    _A(_B.city, [
      _I(_P.chartDown, 0.3, 0.82, 0.62, hot: true, depth: 0.4),
      _I(
        _P.counter,
        0.76,
        0.52,
        0.34,
        n: 7,
        from: 100,
        text: 'tickets each',
        depth: 1,
      ),
      _I(_P.car, 0.72, 0.98, 0.2, text: 'D 2003', depth: 0.8),
    ]),
  ),

  'cinema-unfinished-6': StoryFrames(
    [
      _A(_B.stage, [
        _I(_P.camera, 0.36, 0.9, 0.44, depth: 0.6),
        _I(_P.person, 0.72, 0.9, 0.56, depth: 0.8),
        _I(_P.label, 0.5, 0.36, 0.22, text: "L'Enfer", depth: 1),
      ]),
      _A(_B.room, [
        _I(_P.moneybag, 0.3, 0.92, 0.5, depth: 0.6),
        _I(_P.banknote, 0.7, 0.92, 0.42, n: 4, depth: 0.9),
        _I(
          _P.counter,
          0.62,
          0.4,
          0.28,
          pre: '∞',
          n: 0,
          from: 0,
          text: 'budget',
          depth: 1,
        ),
      ]),
      _A(_B.stage, [
        _I(_P.clock, 0.22, 0.6, 0.36, depth: 0.5),
        _I(_P.camera, 0.55, 0.92, 0.36, depth: 0.7),
        _I(_P.calendar, 0.84, 0.86, 0.36, text: 'WEEK 9', hot: true, depth: 1),
      ]),
    ],
    _A(_B.stage, [
      _I(_P.camera, 0.3, 0.92, 0.34, depth: 0.3),
      _I(_P.heart, 0.66, 0.6, 0.32, hot: true, depth: 0.7),
      _I(_P.stamp, 0.5, 0.92, 0.24, text: 'ABANDONED', hot: true, depth: 1),
    ]),
  ),

  'economics-present-bias-1': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.person, 0.3, 0.98, 0.56, depth: 0.6),
        _I(_P.coins, 0.56, 0.96, 0.3, n: 2, depth: 0.8),
        _I(
          _P.counter,
          0.78,
          0.6,
          0.3,
          n: 3.5,
          from: 0,
          post: '%',
          text: 'saved',
          depth: 1,
        ),
      ]),
      _A(_B.room, [
        _I(_P.person, 0.34, 0.98, 0.56, depth: 0.6),
        _I(_P.banknote, 0.66, 0.9, 0.32, depth: 0.7),
        _I(_P.cross, 0.7, 0.5, 0.26, depth: 1),
      ]),
      _A(_B.none, [
        _I(_P.calendar, 0.22, 0.6, 0.38, text: 'NOW', depth: 0.5),
        _I(
          _P.calendar,
          0.52,
          0.66,
          0.38,
          text: 'NEXT RAISE',
          hot: true,
          depth: 0.7,
        ),
        _I(_P.arrowUp, 0.82, 0.86, 0.4, hot: true, depth: 1),
      ]),
    ],
    _A(_B.none, [
      _I(
        _P.bars,
        0.36,
        0.94,
        0.66,
        vals: [0.25, 0.45, 0.7, 0.95],
        text: '13.6%',
        hot: true,
        depth: 0.6,
      ),
      _I(
        _P.counter,
        0.8,
        0.46,
        0.3,
        n: 78,
        post: '%',
        text: 'joined',
        depth: 1,
      ),
    ]),
  ),

  'economics-who-pays-2': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.chair, 0.26, 0.98, 0.5, depth: 0.5),
        _I(_P.scissors, 0.56, 0.6, 0.3, depth: 0.8),
        _I(
          _P.counter,
          0.8,
          0.94,
          0.3,
          n: 8,
          from: 22,
          post: '%',
          text: 'sales tax',
          hot: true,
          depth: 1,
        ),
      ]),
      _A(_B.city, [
        _I(_P.crowd, 0.36, 0.96, 0.46, n: 7, depth: 0.6),
        _I(_P.bubble, 0.74, 0.5, 0.24, text: 'Cheaper!', depth: 1),
      ]),
      _A(_B.room, [
        _I(_P.chair, 0.2, 0.98, 0.4, depth: 0.4),
        _I(_P.banknote, 0.56, 0.7, 0.28, text: '€20', depth: 0.7),
        _I(
          _P.counter,
          0.78,
          0.96,
          0.28,
          n: 17.7,
          from: 20,
          pre: '€',
          text: 'promised',
          depth: 1,
        ),
      ]),
    ],
    _A(_B.room, [
      _I(_P.balance, 0.34, 0.94, 0.52, n: 1, depth: 0.6),
      _I(
        _P.counter,
        0.78,
        0.94,
        0.3,
        n: 50,
        post: '%',
        text: 'passed on',
        hot: true,
        depth: 1,
      ),
      _I(_P.chair, 0.78, 0.6, 0.24, depth: 0.3),
    ]),
  ),

  'history-british-6': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.book, 0.32, 0.94, 0.42, text: 'CENSUS', depth: 0.6),
        _I(
          _P.counter,
          0.76,
          0.58,
          0.28,
          n: 1901,
          from: 1890,
          text: 'British India',
          depth: 1,
        ),
        _I(_P.crowd, 0.76, 0.98, 0.26, n: 5, depth: 0.4),
      ]),
      _A(_B.none, [
        _I(
          _P.bars,
          0.36,
          0.94,
          0.66,
          vals: [0.95, 0.75, 0.55, 0.35, 0.18],
          depth: 0.6,
        ),
        _I(_P.person, 0.82, 0.96, 0.5, depth: 0.9),
      ]),
      _A(_B.court, [
        _I(_P.doc, 0.36, 0.94, 0.5, text: 'PRECEDENCE', depth: 0.6),
        _I(_P.eye, 0.74, 0.62, 0.22, depth: 1),
      ]),
    ],
    _A(_B.court, [
      _I(_P.crowd, 0.3, 0.98, 0.4, n: 7, depth: 0.4),
      _I(_P.envelope, 0.66, 0.7, 0.24, hot: true, depth: 0.8),
      _I(_P.doc, 0.86, 0.96, 0.4, text: 'PETITION', depth: 1),
      _I(_P.arrowUp, 0.5, 0.5, 0.2, hot: true, depth: 1),
    ]),
  ),

  'history-clothes-4': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.lantern, 0.14, 0.5, 0.32, hot: true, depth: 0.3),
        _I(_P.moneybag, 0.42, 0.96, 0.44, depth: 0.7),
        _I(_P.bars, 0.78, 0.96, 0.46, vals: [0.9, 0.6, 0.3], depth: 0.9),
      ]),
      _A(_B.room, [
        _I(_P.kimono, 0.36, 0.98, 0.62, hot: true, depth: 0.6),
        _I(_P.ban, 0.74, 0.62, 0.3, depth: 1),
      ]),
      _A(_B.room, [
        _I(_P.eye, 0.26, 0.42, 0.22, depth: 0.5),
        _I(_P.family, 0.6, 0.98, 0.5, depth: 0.8),
        _I(_P.lantern, 0.9, 0.5, 0.28, depth: 0.3),
      ]),
    ],
    _A(_B.room, [
      _I(_P.kimono, 0.3, 0.98, 0.62, depth: 0.5),
      _I(_P.kimono, 0.7, 0.98, 0.62, hot: true, depth: 0.9),
      _I(_P.label, 0.5, 0.3, 0.2, text: 'iki', depth: 1),
    ]),
  ),

  'human_body-longevity-3': StoryFrames(
    [
      _A(_B.city, [
        _I(_P.house, 0.32, 0.92, 0.5, depth: 0.5),
        _I(_P.person, 0.66, 0.98, 0.42, depth: 0.8),
        _I(_P.doc, 0.8, 0.92, 0.26, text: 'TOKYO', depth: 1),
      ]),
      _A(_B.room, [
        _I(_P.door, 0.3, 0.94, 0.66, depth: 0.5),
        _I(_P.counter, 0.72, 0.6, 0.3, n: 111, text: 'years old', depth: 1),
        _I(_P.ban, 0.72, 0.96, 0.22, depth: 0.8),
      ]),
      _A(_B.room, [
        _I(_P.calendar, 0.2, 0.6, 0.32, text: 'MONTHLY', depth: 0.5),
        _I(_P.banknote, 0.52, 0.94, 0.3, n: 4, depth: 0.7),
        _I(_P.coins, 0.82, 0.96, 0.3, n: 6, depth: 1),
      ]),
    ],
    _A(_B.room, [
      _I(_P.bed, 0.4, 0.96, 0.3, depth: 0.6),
      _I(_P.calendar, 0.8, 0.6, 0.34, text: '1978', hot: true, depth: 1),
      _I(_P.banknote, 0.8, 0.98, 0.22, depth: 0.8),
    ]),
  ),

  'life-big-choices-1': StoryFrames(
    [
      _A(_B.none, [
        _I(_P.laptop, 0.38, 0.92, 0.5, text: 'Toss?', depth: 0.6),
        _I(_P.coinflip, 0.78, 0.6, 0.34, depth: 1),
      ]),
      _A(_B.none, [
        _I(_P.coinflip, 0.5, 0.52, 0.36, hot: true, depth: 0.8),
        _I(
          _P.label,
          0.24,
          0.94,
          0.16,
          text: 'Heads: change',
          hot: true,
          depth: 1,
        ),
        _I(_P.label, 0.76, 0.94, 0.16, text: 'Tails: stay', depth: 1),
      ]),
      _A(_B.city, [
        _I(_P.crowd, 0.36, 0.96, 0.44, n: 9, depth: 0.6),
        _I(
          _P.counter,
          0.78,
          0.56,
          0.28,
          n: 20000,
          from: 0,
          text: 'tosses',
          depth: 1,
        ),
      ]),
    ],
    _A(_B.sky, [
      _I(_P.sun, 0.76, 0.42, 0.3, hot: true, depth: 0.3),
      _I(_P.person, 0.3, 0.96, 0.52, hot: true, depth: 0.8),
      _I(_P.chartUp, 0.62, 0.96, 0.4, depth: 1),
    ]),
  ),

  'life-failure-1': StoryFrames(
    [
      _A(_B.lab, [
        _I(_P.doc, 0.28, 0.92, 0.46, text: 'GRANT', depth: 0.6),
        _I(_P.person, 0.6, 0.94, 0.5, depth: 0.7),
        _I(_P.microbe, 0.84, 0.66, 0.2, depth: 1),
      ]),
      _A(_B.none, [
        _I(
          _P.bars,
          0.48,
          0.92,
          0.66,
          vals: [0.42, 0.47, 0.5, 0.53, 0.58],
          depth: 0.6,
        ),
        _I(_P.label, 0.5, 0.44, 0.18, text: 'cut-off', hot: true, depth: 1),
      ]),
      _A(_B.lab, [
        _I(_P.person, 0.3, 0.94, 0.5, depth: 0.6),
        _I(_P.cross, 0.58, 0.5, 0.24, depth: 0.9),
        _I(_P.calendar, 0.82, 0.92, 0.32, text: '+1 YEAR', depth: 1),
      ]),
    ],
    _A(_B.lab, [
      _I(_P.book, 0.3, 0.94, 0.36, depth: 0.5),
      _I(_P.chartUp, 0.62, 0.94, 0.5, hot: true, depth: 0.8),
      _I(_P.trophy, 0.88, 0.6, 0.26, depth: 1),
    ]),
  ),

  'life-saving-1': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.family, 0.28, 0.98, 0.5, depth: 0.6),
        _I(_P.doc, 0.66, 0.94, 0.44, text: 'PENSION', depth: 0.8),
      ]),
      _A(_B.none, [
        _I(_P.doc, 0.26, 0.92, 0.46, text: 'SIGN UP', depth: 0.5),
        _I(_P.check, 0.36, 0.5, 0.18, depth: 0.7),
        _I(
          _P.counter,
          0.72,
          0.8,
          0.34,
          n: 37,
          post: '%',
          text: 'join',
          depth: 1,
        ),
      ]),
      _A(_B.none, [
        _I(_P.calendar, 0.22, 0.62, 0.36, text: 'APR 1998', depth: 0.5),
        _I(
          _P.doc,
          0.56,
          0.94,
          0.44,
          text: 'IN BY DEFAULT',
          hot: true,
          depth: 0.7,
        ),
        _I(_P.arrowUp, 0.86, 0.84, 0.34, hot: true, depth: 1),
      ]),
    ],
    _A(_B.none, [
      _I(_P.bars, 0.32, 0.94, 0.62, vals: [0.37, 0.86], hot: true, depth: 0.6),
      _I(
        _P.counter,
        0.76,
        0.6,
        0.32,
        n: 86,
        from: 37,
        post: '%',
        text: 'in the plan',
        hot: true,
        depth: 1,
      ),
    ]),
  ),

  'medicine-doctors-who-were-right-1': StoryFrames(
    [
      _A(_B.sea, [
        _I(_P.ship, 0.36, 0.84, 0.5, depth: 0.5),
        _I(_P.lemon, 0.78, 0.9, 0.26, hot: true, depth: 1),
        _I(_P.counter, 0.78, 0.5, 0.24, n: 1795, from: 1750, depth: 0.8),
      ]),
      _A(_B.map, [
        _I(_P.lemon, 0.24, 0.66, 0.22, depth: 0.6),
        _I(_P.arrowDown, 0.56, 0.6, 0.12, tilt: -90, depth: 0.8),
        _I(_P.lemon, 0.78, 0.66, 0.22, hot: true, depth: 1),
        _I(_P.label, 0.28, 0.92, 0.14, text: 'Mediterranean', depth: 0.6),
        _I(_P.label, 0.76, 0.92, 0.14, text: 'West Indies', depth: 0.6),
      ]),
      _A(_B.room, [
        _I(_P.bottle, 0.2, 0.96, 0.5, text: 'LIME', depth: 0.6),
        _I(_P.bottle, 0.36, 0.96, 0.44, text: 'LIME', depth: 0.6),
        _I(_P.clock, 0.7, 0.66, 0.34, depth: 0.9),
        _I(_P.calendar, 0.7, 0.98, 0.24, text: 'MONTHS', depth: 1),
      ]),
    ],
    _A(_B.arctic, [
      _I(_P.iceberg, 0.22, 0.72, 0.42, depth: 0.3),
      _I(_P.ship, 0.58, 0.76, 0.38, depth: 0.6),
      _I(_P.bottle, 0.86, 0.96, 0.32, text: 'LIME', depth: 0.8),
      _I(_P.cross, 0.86, 0.5, 0.2, depth: 1),
    ]),
  ),

  'medicine-doubt-1': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.doc, 0.3, 0.94, 0.5, text: 'REPORT 1974', depth: 0.6),
        _I(_P.syringe, 0.7, 0.66, 0.22, depth: 0.9),
        _I(_P.cross, 0.84, 0.94, 0.2, depth: 1),
      ]),
      _A(_B.room, [
        _I(_P.tv, 0.32, 0.96, 0.44, text: 'Jab fears', depth: 0.6),
        _I(_P.family, 0.74, 0.98, 0.46, depth: 0.9),
      ]),
      _A(_B.none, [
        _I(_P.chartDown, 0.38, 0.92, 0.62, hot: true, depth: 0.6),
        _I(
          _P.counter,
          0.8,
          0.56,
          0.3,
          n: 30,
          from: 80,
          post: '%',
          text: 'vaccinated',
          depth: 1,
        ),
      ]),
    ],
    _A(_B.city, [
      _I(_P.microbe, 0.2, 0.44, 0.22, hot: true, depth: 0.5),
      _I(_P.microbe, 0.42, 0.3, 0.16, hot: true, depth: 0.4),
      _I(_P.crowd, 0.34, 0.98, 0.36, n: 7, depth: 0.6),
      _I(
        _P.counter,
        0.78,
        0.86,
        0.32,
        n: 100000,
        pre: '',
        post: '+',
        text: 'cases',
        hot: true,
        depth: 1,
      ),
    ]),
  ),

  'medicine-germ-theory-3': StoryFrames(
    [
      _A(_B.city, [
        _I(_P.crowd, 0.3, 0.98, 0.42, n: 7, depth: 0.5),
        _I(_P.drop, 0.66, 0.66, 0.26, depth: 0.7),
        _I(_P.microbe, 0.86, 0.48, 0.2, hot: true, depth: 1),
      ]),
      _A(_B.lab, [
        _I(_P.person, 0.28, 0.96, 0.54, depth: 0.6),
        _I(_P.book, 0.62, 0.9, 0.3, text: 'SOIL', depth: 0.8),
        _I(_P.counter, 0.82, 0.5, 0.22, n: 73, text: 'years old', depth: 1),
      ]),
      _A(_B.lab, [
        _I(_P.bottle, 0.3, 0.92, 0.54, text: 'CHOLERA', hot: true, depth: 0.7),
        _I(_P.microbe, 0.58, 0.5, 0.22, hot: true, depth: 0.9),
        _I(_P.person, 0.8, 0.96, 0.5, depth: 0.6),
      ]),
    ],
    _A(_B.lab, [
      _I(_P.person, 0.32, 0.96, 0.54, depth: 0.6),
      _I(_P.check, 0.62, 0.5, 0.22, depth: 0.9),
      _I(_P.bubble, 0.76, 0.86, 0.22, text: 'Refuted!', depth: 1),
    ]),
  ),

  'music-sampling-2': StoryFrames(
    [
      _A(_B.stage, [
        _I(_P.record, 0.3, 0.9, 0.42, hot: true, depth: 0.6),
        _I(_P.record, 0.62, 0.82, 0.34, depth: 0.7),
        _I(_P.counter, 0.82, 0.5, 0.22, n: 1989, from: 1979, depth: 1),
      ]),
      _A(_B.stage, [
        _I(_P.record, 0.18, 0.6, 0.24, depth: 0.4),
        _I(_P.record, 0.38, 0.86, 0.28, hot: true, depth: 0.6),
        _I(_P.record, 0.6, 0.62, 0.24, depth: 0.7),
        _I(_P.record, 0.82, 0.88, 0.28, depth: 0.9),
      ]),
      _A(_B.court, [
        _I(_P.gavel, 0.36, 0.86, 0.4, depth: 0.6),
        _I(_P.record, 0.7, 0.8, 0.3, depth: 0.7),
        _I(_P.ban, 0.7, 0.66, 0.22, depth: 1),
      ]),
    ],
    _A(_B.stage, [
      _I(_P.bars, 0.36, 0.92, 0.6, vals: [0.95, 0.6, 0.3, 0.12], depth: 0.6),
      _I(_P.doc, 0.78, 0.94, 0.36, text: 'CLEARED', hot: true, depth: 1),
    ]),
  ),

  'nature-pests-1': StoryFrames(
    [
      _A(_B.field, [
        _I(_P.rice, 0.3, 0.96, 0.4, depth: 0.6),
        _I(_P.person, 0.64, 0.96, 0.46, depth: 0.7),
        _I(_P.calendar, 0.86, 0.6, 0.28, text: 'SPRAY', depth: 1),
      ]),
      _A(_B.field, [
        _I(_P.rice, 0.3, 0.96, 0.36, depth: 0.5),
        _I(_P.bug, 0.62, 0.6, 0.26, hot: true, depth: 1),
        _I(_P.chartUp, 0.84, 0.96, 0.28, depth: 0.8),
      ]),
      _A(_B.field, [
        _I(_P.bug, 0.24, 0.5, 0.2, hot: true, depth: 0.6),
        _I(_P.bug, 0.5, 0.36, 0.16, hot: true, depth: 0.5),
        _I(_P.bug, 0.76, 0.56, 0.22, hot: true, depth: 0.8),
        _I(_P.rice, 0.5, 0.98, 0.3, depth: 0.4),
      ]),
      _A(_B.field, [
        _I(_P.doc, 0.3, 0.9, 0.46, text: 'DECREE', depth: 0.6),
        _I(_P.counter, 0.74, 0.6, 0.3, n: 57, text: 'insecticides', depth: 0.9),
        _I(_P.ban, 0.74, 0.96, 0.22, depth: 1),
      ]),
    ],
    _A(_B.field, [
      _I(_P.rice, 0.3, 0.96, 0.5, hot: true, depth: 0.6),
      _I(_P.chartDown, 0.74, 0.9, 0.36, depth: 0.8),
      _I(_P.sun, 0.82, 0.36, 0.22, depth: 0.3),
    ]),
  ),

  'nature-recent-losses-7': StoryFrames(
    [
      _A(_B.sea, [
        _I(_P.tree, 0.3, 0.66, 0.48, depth: 0.4),
        _I(_P.snail, 0.62, 0.9, 0.22, depth: 0.8),
        _I(_P.pin, 0.84, 0.5, 0.24, text: 'TAHITI', depth: 1),
      ]),
      _A(_B.field, [
        _I(_P.snail, 0.4, 0.92, 0.44, hot: true, depth: 0.7),
        _I(_P.rice, 0.82, 0.96, 0.28, depth: 0.5),
      ]),
      _A(_B.field, [
        _I(_P.snail, 0.34, 0.92, 0.3, hot: true, flip: true, depth: 0.7),
        _I(_P.calendar, 0.76, 0.6, 0.28, text: '1974', depth: 1),
        _I(_P.person, 0.74, 0.98, 0.3, depth: 0.5),
      ]),
    ],
    _A(_B.sea, [
      _I(_P.tree, 0.26, 0.66, 0.46, depth: 0.4),
      _I(_P.snail, 0.5, 0.92, 0.2, hot: true, depth: 0.7),
      _I(
        _P.counter,
        0.8,
        0.6,
        0.28,
        n: 55,
        post: ' of 61',
        text: 'gone from the wild',
        depth: 1,
      ),
    ]),
  ),

  'pop_culture-sitcoms-10': StoryFrames(
    [
      _A(_B.stage, [
        _I(_P.crowd, 0.5, 0.94, 0.5, n: 6, depth: 0.6),
        _I(_P.counter, 0.5, 0.36, 0.22, n: 1994, from: 1984, depth: 1),
      ]),
      _A(_B.stage, [
        _I(_P.tv, 0.28, 0.9, 0.42, text: 'S1', depth: 0.6),
        _I(
          _P.counter,
          0.72,
          0.86,
          0.32,
          n: 22500,
          pre: '\$',
          text: 'per episode',
          depth: 1,
        ),
      ]),
      _A(_B.room, [
        _I(_P.family, 0.3, 0.98, 0.48, depth: 0.6),
        _I(_P.balance, 0.72, 0.94, 0.4, n: 1, depth: 0.8),
        _I(_P.bubble, 0.7, 0.4, 0.2, text: 'All six', depth: 1),
      ]),
    ],
    _A(_B.stage, [
      _I(_P.moneybag, 0.24, 0.94, 0.44, hot: true, depth: 0.6),
      _I(
        _P.counter,
        0.66,
        0.66,
        0.36,
        n: 1000000,
        from: 22500,
        pre: '\$',
        text: 'per episode each',
        hot: true,
        depth: 1,
      ),
    ]),
  ),

  'psychology-self-deception-1': StoryFrames(
    [
      _A(_B.lab, [
        _I(_P.hand, 0.32, 0.6, 0.34, depth: 0.6),
        _I(_P.thermometer, 0.66, 0.94, 0.5, n: 0.12, depth: 0.7),
        _I(_P.clock, 0.86, 0.5, 0.24, depth: 1),
      ]),
      _A(_B.lab, [
        _I(_P.person, 0.24, 0.94, 0.5, depth: 0.5),
        _I(_P.bubble, 0.5, 0.42, 0.22, text: 'Strong heart?', depth: 0.8),
        _I(_P.heart, 0.8, 0.92, 0.32, hot: true, depth: 1),
      ]),
      _A(_B.lab, [
        _I(_P.heart, 0.28, 0.6, 0.26, hot: true, depth: 0.6),
        _I(_P.arrowUp, 0.28, 0.96, 0.2, depth: 0.8),
        _I(_P.clock, 0.7, 0.86, 0.4, depth: 1),
      ]),
      _A(_B.lab, [
        _I(_P.heart, 0.28, 0.6, 0.26, hot: true, depth: 0.6),
        _I(_P.arrowDown, 0.28, 0.96, 0.2, depth: 0.8),
        _I(_P.clock, 0.7, 0.86, 0.4, depth: 1),
      ]),
    ],
    _A(_B.lab, [
      _I(_P.balance, 0.34, 0.94, 0.5, n: 2, hot: true, depth: 0.6),
      _I(_P.eye, 0.78, 0.5, 0.2, depth: 1),
      _I(_P.heart, 0.78, 0.94, 0.26, depth: 0.8),
    ]),
  ),

  'science-control-groups-1': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.cell, 0.26, 0.96, 0.6, depth: 0.4),
        _I(_P.bubble, 0.62, 0.42, 0.22, text: 'Listen!', hot: true, depth: 0.9),
        _I(_P.person, 0.82, 0.98, 0.4, depth: 0.7),
      ]),
      _A(_B.none, [
        _I(_P.doc, 0.3, 0.92, 0.5, text: 'BEFORE / AFTER', depth: 0.6),
        _I(_P.check, 0.72, 0.6, 0.3, depth: 1),
      ]),
      _A(_B.map, [
        _I(_P.tv, 0.3, 0.9, 0.42, text: 'Scared Straight', depth: 0.6),
        _I(_P.globe, 0.74, 0.86, 0.36, depth: 1),
      ]),
      _A(_B.none, [
        _I(_P.crowd, 0.27, 0.94, 0.36, n: 5, hot: true, depth: 0.6),
        _I(_P.coinflip, 0.5, 0.5, 0.2, depth: 1),
        _I(_P.crowd, 0.74, 0.94, 0.36, n: 5, depth: 0.6),
      ]),
    ],
    _A(_B.none, [
      _I(_P.bars, 0.32, 0.94, 0.58, vals: [0.5, 0.82], hot: true, depth: 0.6),
      _I(
        _P.counter,
        0.76,
        0.66,
        0.32,
        n: 66,
        pre: '+',
        post: '%',
        text: 'odds of offending',
        hot: true,
        depth: 1,
      ),
    ]),
  ),

  'science-correlation-or-cause-1': StoryFrames(
    [
      _A(_B.room, [
        _I(_P.crowd, 0.32, 0.96, 0.44, n: 6, depth: 0.5),
        _I(_P.magnifier, 0.72, 0.8, 0.36, depth: 0.9),
      ]),
      _A(_B.none, [
        _I(_P.heart, 0.26, 0.6, 0.3, depth: 0.6),
        _I(_P.chartDown, 0.66, 0.94, 0.52, depth: 0.9),
      ]),
      _A(_B.room, [
        _I(_P.pills, 0.3, 0.9, 0.38, hot: true, depth: 0.6),
        _I(_P.doc, 0.58, 0.94, 0.4, text: 'Rx', depth: 0.7),
        _I(
          _P.counter,
          0.84,
          0.6,
          0.26,
          n: 1000000,
          pre: '',
          post: 's',
          text: 'prescriptions',
          depth: 1,
        ),
      ]),
      _A(_B.lab, [
        _I(_P.pills, 0.26, 0.9, 0.3, hot: true, depth: 0.6),
        _I(_P.coinflip, 0.5, 0.56, 0.22, depth: 0.9),
        _I(_P.pills, 0.74, 0.9, 0.3, depth: 0.6),
        _I(_P.counter, 0.5, 0.98, 0.2, n: 16608, text: 'women', depth: 1),
      ]),
    ],
    _A(_B.lab, [
      _I(_P.heart, 0.28, 0.66, 0.3, hot: true, depth: 0.6),
      _I(_P.chartUp, 0.66, 0.94, 0.48, hot: true, depth: 0.8),
      _I(_P.stamp, 0.32, 0.94, 0.18, text: 'STOPPED', depth: 1),
    ]),
  ),

  'space-reusable-boosters-6': StoryFrames(
    [
      _A(_B.sea, [
        _I(_P.ship, 0.3, 0.84, 0.4, depth: 0.5),
        _I(_P.shuttle, 0.74, 0.7, 0.5, depth: 0.8),
        _I(_P.magnifier, 0.88, 0.96, 0.22, depth: 1),
      ]),
      _A(_B.sky, [
        _I(_P.shuttle, 0.24, 0.94, 0.56, depth: 0.6),
        _I(
          _P.bars,
          0.66,
          0.94,
          0.42,
          vals: [0.2, 0.35, 0.5, 0.7],
          hot: true,
          depth: 0.8,
        ),
        _I(_P.check, 0.66, 0.42, 0.18, depth: 1),
      ]),
      _A(_B.sky, [
        _I(_P.thermometer, 0.24, 0.94, 0.56, n: 0.3, depth: 0.7),
        _I(_P.shuttle, 0.56, 0.94, 0.56, hot: true, depth: 0.8),
        _I(_P.counter, 0.84, 0.6, 0.24, n: 12, from: 20, post: '°C', depth: 1),
      ]),
    ],
    _A(_B.sky, [
      _I(_P.thermometer, 0.2, 0.94, 0.56, n: 0.08, hot: true, depth: 0.7),
      _I(_P.shuttle, 0.56, 0.94, 0.56, hot: true, depth: 0.8),
      _I(
        _P.counter,
        0.84,
        0.6,
        0.24,
        n: 2,
        from: 12,
        post: '°C',
        hot: true,
        depth: 1,
      ),
    ]),
  ),

  'sport-doping-1': StoryFrames(
    [
      _A(_B.field, [
        _I(_P.bike, 0.36, 0.94, 0.4, depth: 0.7),
        _I(_P.drop, 0.76, 0.6, 0.3, hot: true, depth: 1),
        _I(_P.arrowUp, 0.88, 0.94, 0.2, depth: 0.8),
      ]),
      _A(_B.none, [
        _I(_P.thermometer, 0.22, 0.94, 0.62, n: 0.5, depth: 0.6),
        _I(
          _P.counter,
          0.6,
          0.58,
          0.32,
          n: 50,
          post: '%',
          text: 'red cells: the line',
          depth: 0.9,
        ),
        _I(_P.ban, 0.6, 0.96, 0.22, depth: 1),
      ]),
      _A(_B.lab, [
        _I(_P.syringe, 0.3, 0.6, 0.18, hot: true, depth: 0.6),
        _I(_P.thermometer, 0.66, 0.96, 0.58, n: 0.49, hot: true, depth: 0.9),
        _I(_P.label, 0.82, 0.4, 0.14, text: '49%', depth: 1),
      ]),
      _A(_B.none, [
        _I(_P.person, 0.24, 0.96, 0.46, depth: 0.6),
        _I(_P.thermometer, 0.4, 0.96, 0.4, n: 0.4, depth: 0.7),
        _I(_P.person, 0.66, 0.96, 0.46, hot: true, depth: 0.6),
        _I(_P.thermometer, 0.82, 0.96, 0.4, n: 0.46, hot: true, depth: 0.7),
      ]),
    ],
    _A(_B.none, [
      _I(_P.bars, 0.32, 0.94, 0.6, vals: [0.3, 0.95], hot: true, depth: 0.6),
      _I(
        _P.counter,
        0.76,
        0.6,
        0.3,
        n: 22,
        pre: '+',
        post: '%',
        text: 'rider A',
        hot: true,
        depth: 1,
      ),
      _I(
        _P.counter,
        0.76,
        0.98,
        0.22,
        n: 7,
        pre: '+',
        post: '%',
        text: 'rider B',
        depth: 0.8,
      ),
    ]),
  ),

  'sport-moneyball-1': StoryFrames(
    [
      _A(_B.field, [
        _I(_P.ball, 0.24, 0.6, 0.22, depth: 0.8),
        _I(_P.bars, 0.62, 0.94, 0.5, vals: [0.3, 0.9], depth: 0.6),
        _I(_P.label, 0.62, 0.3, 0.14, text: 'A\'s vs Yankees', depth: 1),
      ]),
      _A(_B.field, [
        _I(_P.laptop, 0.34, 0.92, 0.4, text: '.OBP', hot: true, depth: 0.6),
        _I(_P.eye, 0.76, 0.5, 0.18, depth: 1),
        _I(_P.ball, 0.76, 0.94, 0.2, depth: 0.8),
      ]),
      _A(_B.room, [
        _I(_P.book, 0.36, 0.92, 0.44, text: 'MONEYBALL', hot: true, depth: 0.7),
        _I(_P.counter, 0.8, 0.6, 0.26, n: 2003, from: 1993, depth: 1),
      ]),
    ],
    _A(_B.field, [
      _I(_P.moneybag, 0.26, 0.94, 0.4, depth: 0.6),
      _I(_P.chartUp, 0.66, 0.94, 0.46, hot: true, depth: 0.8),
      _I(_P.ball, 0.84, 0.4, 0.16, depth: 1),
    ]),
  ),

  'technology-chatbots-2': StoryFrames(
    [
      _A(_B.sky, [
        _I(_P.family, 0.28, 0.96, 0.46, depth: 0.5),
        _I(_P.plane, 0.72, 0.5, 0.18, depth: 0.9),
        _I(_P.calendar, 0.78, 0.96, 0.28, text: 'NOV 2022', depth: 1),
      ]),
      _A(_B.none, [
        _I(
          _P.phone,
          0.34,
          0.96,
          0.7,
          text: 'Claim later',
          hot: true,
          depth: 0.7,
        ),
        _I(_P.plane, 0.76, 0.5, 0.18, depth: 1),
      ]),
      _A(_B.room, [
        _I(_P.laptop, 0.34, 0.92, 0.46, text: 'No refunds', depth: 0.6),
        _I(_P.cross, 0.76, 0.6, 0.24, depth: 1),
      ]),
      _A(_B.court, [
        _I(_P.phone, 0.3, 0.94, 0.46, depth: 0.6),
        _I(_P.bubble, 0.66, 0.5, 0.22, text: 'Not us!', hot: true, depth: 1),
      ]),
    ],
    _A(_B.court, [
      _I(_P.gavel, 0.3, 0.92, 0.4, depth: 0.6),
      _I(
        _P.counter,
        0.74,
        0.62,
        0.3,
        n: 812,
        pre: 'C\$',
        text: 'paid back',
        hot: true,
        depth: 1,
      ),
    ]),
  ),

  'weird_facts-odd-fines-6': StoryFrames(
    [
      _A(_B.court, [
        _I(_P.doc, 0.3, 0.92, 0.46, text: 'XII TABLES', depth: 0.6),
        _I(_P.hand, 0.62, 0.62, 0.24, depth: 0.8),
        _I(_P.coins, 0.84, 0.92, 0.28, n: 5, text: '25', depth: 1),
      ]),
      _A(_B.none, [
        _I(_P.coins, 0.26, 0.94, 0.4, n: 6, depth: 0.6),
        _I(_P.chartDown, 0.68, 0.94, 0.46, depth: 0.9),
      ]),
      _A(_B.court, [
        _I(_P.person, 0.34, 0.96, 0.52, hot: true, depth: 0.6),
        _I(_P.person, 0.6, 0.96, 0.36, depth: 0.7),
        _I(_P.moneybag, 0.76, 0.96, 0.22, depth: 1),
      ]),
    ],
    _A(_B.court, [
      _I(_P.hand, 0.28, 0.6, 0.28, hot: true, depth: 0.8),
      _I(_P.person, 0.52, 0.96, 0.44, depth: 0.6),
      _I(_P.coins, 0.82, 0.94, 0.32, n: 5, text: '25', hot: true, depth: 1),
    ]),
  ),
};

/// The drawing for stop [stop] of [scene], a story on card [id]: its own
/// frame where it has one, else one drawn from its glyph.
StoryArt storyArtFor(String id, StoryScene scene, int stop) {
  final StoryFrames? own = kStoryFrames[id];
  if (stop < scene.askAt) {
    if (own != null && stop < own.scenes.length) return own.scenes[stop];
    return fallbackArt(scene.scenes[stop].glyph);
  }
  if (stop == scene.askAt) {
    if (own?.ask case final StoryArt a) return a;
    return storyArtFor(id, scene, scene.askAt - 1).asking();
  }
  return own?.outcome ?? fallbackArt(scene.outcome.glyph);
}

/// A story's cover: its first frame.
StoryArt? storyCoverArt(Pill p) => switch (p.scene) {
  final StoryScene s => storyArtFor(p.id, s, 0),
  _ => null,
};

/// A scene built from a glyph alone, for a story without frames of its
/// own: still a composition, the glyph's object set in a place.
StoryArt fallbackArt(StoryGlyph g) => switch (g) {
  StoryGlyph.pin => const _A(_B.map, [
    _I(_P.pin, 0.32, 0.6, 0.3, depth: 0.6),
    _I(_P.pin, 0.7, 0.5, 0.36, hot: true, depth: 1),
  ]),
  StoryGlyph.lights || StoryGlyph.car => const _A(_B.city, [
    _I(_P.car, 0.36, 0.97, 0.3, depth: 0.7),
    _I(_P.car, 0.78, 0.97, 0.22, hot: true, flip: true, depth: 0.5),
  ]),
  StoryGlyph.walker => const _A(_B.city, [
    _I(_P.person, 0.4, 0.98, 0.5, depth: 0.8),
  ]),
  StoryGlyph.crowd => const _A(_B.city, [
    _I(_P.crowd, 0.5, 0.98, 0.5, n: 9, depth: 0.7),
  ]),
  StoryGlyph.family => const _A(_B.room, [
    _I(_P.family, 0.5, 0.98, 0.56, depth: 0.7),
  ]),
  StoryGlyph.house => const _A(_B.city, [
    _I(_P.house, 0.4, 0.92, 0.5, depth: 0.7),
    _I(_P.tree, 0.8, 0.92, 0.4, depth: 0.5),
  ]),
  StoryGlyph.clock => const _A(_B.room, [
    _I(_P.clock, 0.5, 0.8, 0.5, depth: 0.7),
  ]),
  StoryGlyph.calendar => const _A(_B.room, [
    _I(_P.calendar, 0.5, 0.92, 0.56, depth: 0.7),
  ]),
  StoryGlyph.coin => const _A(_B.none, [
    _I(_P.coins, 0.3, 0.94, 0.4, n: 6, depth: 0.6),
    _I(_P.banknote, 0.7, 0.86, 0.34, n: 3, depth: 0.9),
  ]),
  StoryGlyph.ticket => const _A(_B.city, [
    _I(_P.ticket, 0.5, 0.9, 0.5, n: 5, depth: 0.8),
  ]),
  StoryGlyph.rat || StoryGlyph.drain => const _A(_B.city, [
    _I(_P.bug, 0.5, 0.9, 0.3, hot: true, depth: 0.8),
  ]),
  StoryGlyph.eye => const _A(_B.none, [_I(_P.eye, 0.5, 0.72, 0.4, depth: 0.8)]),
  StoryGlyph.rise => const _A(_B.none, [
    _I(_P.chartUp, 0.5, 0.94, 0.62, hot: true, depth: 0.8),
  ]),
  StoryGlyph.fall => const _A(_B.none, [
    _I(_P.chartDown, 0.5, 0.94, 0.62, hot: true, depth: 0.8),
  ]),
  StoryGlyph.ban => const _A(_B.none, [
    _I(_P.ban, 0.5, 0.86, 0.56, depth: 0.8),
  ]),
  StoryGlyph.check => const _A(_B.none, [
    _I(_P.check, 0.5, 0.86, 0.56, depth: 0.8),
  ]),
  StoryGlyph.cross => const _A(_B.none, [
    _I(_P.cross, 0.5, 0.86, 0.56, depth: 0.8),
  ]),
  StoryGlyph.book => const _A(_B.room, [
    _I(_P.book, 0.5, 0.92, 0.46, depth: 0.8),
  ]),
  StoryGlyph.phone => const _A(_B.none, [
    _I(_P.phone, 0.5, 0.96, 0.7, depth: 0.8),
  ]),
  StoryGlyph.question => const _A(_B.none, [
    _I(_P.question, 0.5, 0.86, 0.6, hot: true, depth: 0.8),
  ]),
};
