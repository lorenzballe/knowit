#!/usr/bin/env python3
"""The words the Android widgets say on their own, from the iPhone's.

A widget's name and line in the phone's gallery, and what it says before the
app has run once, are the phone's to look up, so they cannot come from the
app. They are written once, for the iPhone, in ios/AstutWidget/
Localizable.xcstrings; this copies them to res/values*/strings.xml:

    python3 tool/widget_words.py

test/widget_marks_test.dart fails while the two differ.
"""
import json
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'ios/AstutWidget/Localizable.xcstrings'
RES = ROOT / 'android/app/src/main/res'

# Android's name for each line, and the line itself in English.
WORDS = {
    'widget_card_label': 'Today’s card',
    'widget_description': 'The next of today’s cards, then one from Explore.',
    'widget_streak_label': 'Streak',
    'widget_streak_description': 'Your days in a row, and the week.',
    'widget_five_label': 'Today’s five',
    'widget_five_description': 'The five cards of the day, and how far you are.',
    'widget_card_empty': 'Five cards a day, two minutes.',
    'widget_streak_open': 'Open Astute to see your streak here.',
    'widget_five_open': 'Open Astute to see today’s five here.',
    'widget_shelf_label': 'Explore',
    'widget_shelf_description': 'A few cards from Explore, new ones through the day.',
    'widget_shelf_open': 'Open Astute to see cards from Explore here.',
}

NOTE = """<!-- The widgets' names and lines in the widget picker, and what they say
     before the app has run once: the iPhone's, copied from
     ios/AstutWidget/Localizable.xcstrings by tool/widget_words.py. -->
"""

# The folders whose language is written otherwise on the iPhone.
FOLDERS = {'zh-Hans': 'zh'}


def written(line: str) -> str:
    """As Android asks for it: a straight quote would end the string."""
    return escape(line).replace("'", "\\'").replace('"', '\\"')


def main() -> None:
    strings = json.loads(SOURCE.read_text(encoding='utf-8'))['strings']
    languages = sorted({l for w in WORDS.values() for l in strings[w]['localizations']})
    for language in ['en', *languages]:
        folder = 'values' if language == 'en' else f'values-{FOLDERS.get(language, language)}'
        lines = []
        for name, english in WORDS.items():
            line = english
            if language != 'en':
                line = strings[english]['localizations'][language]['stringUnit']['value']
            lines.append(f'    <string name="{name}">{written(line)}</string>\n')
        path = RES / folder / 'strings.xml'
        assert path.exists(), path
        path.write_text(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            f"{NOTE if language == 'en' else ''}<resources>\n{''.join(lines)}</resources>\n",
            encoding='utf-8',
        )
    print(f'{len(WORDS)} lines in {len(languages) + 1} languages')


if __name__ == '__main__':
    main()
