// A morning's paper for the day's crossword: stories as the server writes
// them (functions/src/news.ts), each with what it is about and a few
// sentences to clue from.
import 'package:astuto/data/card_json.dart';
import 'package:astuto/models/pill.dart';

Map<String, Object?> crosswordStory(
  String id, {
  required String headline,
  required String summary,
  required List<String> keywords,
  List<String> points = const [],
  String topic = 'science',
  String date = '2026-12-14',
  int rank = 1,
}) => {
  'id': id,
  'topic': topic,
  'kind': 'read',
  'difficulty': 'easy',
  'principle': 'none',
  'question': headline,
  'answer': summary,
  'move': '',
  'ask': '',
  'keywords': keywords,
  'era': 'recent',
  'region': 'global',
  'hook': 'mechanism',
  'mood': 'practical',
  'numeracy': 1,
  'abstraction': 'concrete',
  'shelf_life': 'days',
  'mature': false,
  'language': 'en',
  'figure': 'none',
  'scene': {
    'type': 'news',
    'headline': headline,
    'outlet': 'Reuters',
    'reported': ['Reuters', 'BBC News'],
    'date': date,
    'panels': [
      {'label': 'What happened', 'text': summary},
      {'label': 'Why', 'text': headline},
      {'label': 'What it means', 'text': summary},
    ],
    'expires': '2099-12-31',
    'world': true,
    'rank': rank,
    'summary': summary,
    'points': points,
  },
  'source': 'Reuters',
  'source_kind': 'news_archive',
  'reference': 'https://www.reuters.com/example/$id',
  'written': date,
};

/// The paper of 14 December 2026.
final List<Map<String, Object?>> crosswordPaper = [
  crosswordStory(
    'news-2026-12-14-webb',
    headline: 'Webb Space Telescope reveals billion-pixel panoramas',
    summary:
        'The telescope stitched thousands of frames into the sharpest '
        'panorama yet of a stellar nursery. Astronomers say it shows '
        'planets forming around young stars.',
    keywords: ['Webb', 'panorama', 'nebula', 'astronomers'],
    points: ['The nebula lies about 1,300 light years from Earth.'],
  ),
  crosswordStory(
    'news-2026-12-14-proofs',
    headline: 'Mathematicians check a famous proof with a computer',
    summary:
        'A team used software to verify every step of a proof that took '
        'humans decades. Lean, the language they used, is spreading '
        'through universities.',
    keywords: ['proof', 'software', 'Lean', 'mathematics'],
    topic: 'maths',
    rank: 2,
    points: ['The verification ran for three weeks on a laptop.'],
  ),
  crosswordStory(
    'news-2026-12-14-rice',
    headline: 'Rice prices fall as monsoon harvest beats forecasts',
    summary:
        'Exporters in India and Thailand cut prices after a strong '
        'harvest. Importers in Africa stand to gain the most.',
    keywords: ['rice', 'monsoon', 'harvest', 'exporters'],
    topic: 'economics',
    rank: 3,
  ),
];

List<Pill> crosswordPills() => [for (final c in crosswordPaper) cardFromJson(c)];
