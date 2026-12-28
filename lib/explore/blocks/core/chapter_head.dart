/// The head of a chapter of Explore: what separates the day's things from
/// what waits for a longer moment, and both from the endless flow. The page
/// had twelve heads of one weight, and nothing said where today ended (owner,
/// 28 December 2026: "ours is a bit scattered").
library;

import 'package:flutter/material.dart';

import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/balanced_text.dart';
import '../../explore_block.dart';

/// How large a chapter's title is set, in points: well over a shelf's 19.
const RemoteNumber kChapterSize = RemoteNumber(
  'explore.chapterSize',
  fallback: 30,
  min: 22,
  max: 40,
);

/// Whether [section] opens a chapter (`"chapter": true`).
bool opensChapter(ExploreSection section) => section.json['chapter'] == true;

/// A thin rule across the page, the chapter's title in the display face, and
/// one quiet [line] under it.
class ChapterHead extends StatelessWidget {
  const ChapterHead({super.key, required this.title, this.line});

  final String title;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final String? under = line;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              height: 1,
              width: double.infinity,
              color: p.ink.withValues(alpha: p.isDark ? 0.16 : 0.12),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            // Even lines: "When you have / fifteen minutes", never a word
            // left alone under the rest.
            child: BalancedText(
              title,
              style: AppText.display(
                size: kChapterSize.value.toDouble(),
                weight: FontWeight.w600,
                height: 1.06,
                spacing: -0.8,
                color: p.ink,
              ),
            ),
          ),
          if (under != null) ...[
            const SizedBox(height: 7),
            BalancedText(
              under,
              style: AppText.body(
                size: 14.5,
                height: 1.35,
                color: p.ink.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
