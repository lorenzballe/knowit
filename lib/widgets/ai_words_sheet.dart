import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../legal.dart';
import '../state/ai_words.dart';
import '../theme.dart';
import 'astute_sheet.dart';
import 'sheet_actions.dart';

/// Whether something of the reader's own may go to Claude now: true at once
/// after a yes, and otherwise asked, before anything leaves the phone.
///
/// A no is kept too, and nothing goes; the next time the reader presses Send
/// themselves, they are asked again rather than met by a button that does
/// nothing. A sheet put away without an answer is no answer.
///
/// [from] is where it was asked: `card`, `news` or `week`.
Future<bool> mayAskClaude(BuildContext context, {required String from}) async {
  if (AiWords.allowed) return true;
  FocusManager.instance.primaryFocus?.unfocus();
  final bool? yes = await showAstuteSheet<bool>(
    context,
    builder: dressed('sheet ai words', (_) => const AiWordsSheet()),
  );
  if (yes == null) return false;
  unawaited(AiWords.set(yes, from: from));
  return yes;
}

/// The question itself: who reads it, that the name never goes, and a yes or
/// a no. Public so that a test can lay it out in every language.
class AiWordsSheet extends StatelessWidget {
  const AiWordsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    return AstuteSheet(
      key: const ValueKey('ai-words-sheet'),
      child: SingleChildScrollView(
        padding: margins(context, const EdgeInsets.fromLTRB(26, 26, 26, 18)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.aiWordsTitle,
                textAlign: TextAlign.center,
                style: AppText.display(
                  size: 25,
                  height: 1.14,
                  spacing: -0.6,
                  color: p.ink,
                ),
              ),
            ),
            const Gap(10),
            Text(
              l.aiWordsBody,
              textAlign: TextAlign.center,
              style: AppText.body(size: 15, height: 1.45, color: p.inkMuted),
            ),
            const Gap(6),
            Center(
              child: Semantics(
                link: true,
                child: GestureDetector(
                  key: const ValueKey('ai-words-privacy'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => openLink(
                    aiPolicyUrl(Localizations.localeOf(context).languageCode),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        l.privacyPolicy,
                        style: AppText.body(
                          size: 14,
                          weight: FontWeight.w600,
                          color: p.inkMuted,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Gap(14),
            SheetActions(
              primaryKey: const ValueKey('ai-words-yes'),
              primary: l.aiWordsYes,
              onPrimary: () => Navigator.of(context).pop(true),
              secondaryKey: const ValueKey('ai-words-no'),
              secondary: l.consentNo,
              onSecondary: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
