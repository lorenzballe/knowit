#!/usr/bin/env python3
"""The home-screen widgets' marks, from the app's own drawings.

The widgets run without Flutter, so they cannot draw lib/data/
subject_icons.dart themselves: this writes the same drawings down for the
iPhone's widgets (ios/AstutWidget/AstutMarks.swift) and for Android's
(res/drawable/mark_*.xml and Marks.kt). Run it after a subject's mark
changes or a subject is added:

    python3 tool/widget_marks.py

test/widget_marks_test.dart fails while the copies and the app differ.
"""
import re
from pathlib import Path

from fontTools.pens.recordingPen import RecordingPen
from fontTools.svgLib.path import parse_path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'lib/data/subject_icons.dart'
SWIFT = ROOT / 'ios/AstutWidget/AstutMarks.swift'
ANDROID = ROOT / 'android/app/src/main'

# The icons the app itself wears for these, outlines taken from the Material
# Icons font (Apache License 2.0) onto the same grid of 24: Today's tab
# (Icons.wb_sunny_rounded), Explore's (Icons.explore), the streak's flame
# (Icons.local_fire_department_rounded) and a card read (Icons.check_rounded).
SOLID = {
    'today': 'M6.05 4.12 5.67 3.75C5.25 3.38 4.64 3.38 4.27 3.75C3.84 4.17 3.84 4.78 4.27 5.16L4.64 5.53C5.02 5.95 5.67 5.95 6.05 5.53C6.42 5.16 6.42 4.5 6.05 4.12ZM3 10.5H1.97C1.45 10.5 0.98 10.92 0.98 11.48C0.98 12.05 1.45 12.47 1.97 12.47H3C3.56 12.52 3.98 12.05 3.98 11.53V11.48C3.98 10.92 3.56 10.5 3 10.5ZM12 0.56C11.44 0.56 11.02 0.98 11.02 1.55V2.48C11.02 3.05 11.44 3.47 12 3.47C12.56 3.52 12.98 3.05 12.98 2.53V1.55C12.98 0.98 12.56 0.56 12 0.56ZM19.73 3.75C19.36 3.38 18.75 3.38 18.33 3.75L17.95 4.12C17.58 4.55 17.58 5.16 17.95 5.53C18.33 5.95 18.98 5.95 19.36 5.53L19.73 5.16C20.16 4.78 20.16 4.17 19.73 3.75ZM17.95 18.84 18.33 19.27C18.7 19.64 19.36 19.64 19.73 19.27C20.11 18.84 20.11 18.23 19.73 17.86L19.36 17.44C18.94 17.06 18.33 17.06 17.95 17.44C17.53 17.86 17.53 18.47 17.95 18.84ZM20.02 11.48C20.02 12.05 20.44 12.47 21 12.47H21.98C22.55 12.47 22.97 12.05 22.97 11.48C22.97 10.92 22.55 10.5 21.98 10.5H21C20.44 10.5 20.02 10.92 20.02 11.48ZM12 5.48C8.67 5.48 6 8.2 6 11.48C6 14.81 8.67 17.48 12 17.48C15.33 17.48 18 14.81 18 11.48C18 8.2 15.33 5.48 12 5.48ZM12 22.45C12.56 22.45 12.98 22.03 12.98 21.47V20.48C12.98 19.97 12.56 19.5 12 19.5C11.44 19.5 11.02 19.97 11.02 20.48V21.47C11.02 22.03 11.44 22.45 12 22.45ZM4.27 19.22C4.64 19.64 5.25 19.64 5.67 19.22L6.05 18.84C6.42 18.47 6.42 17.81 6.05 17.44C5.67 17.06 5.02 17.06 4.64 17.44L4.22 17.81C3.84 18.23 3.84 18.84 4.27 19.22Z',
    'explore': 'M12 10.92C11.39 10.92 10.92 11.39 10.92 12C10.92 12.61 11.39 13.08 12 13.08C12.61 13.08 13.08 12.61 13.08 12C13.08 11.39 12.61 10.92 12 10.92ZM12 2.02C6.47 2.02 2.02 6.47 2.02 12C2.02 17.53 6.47 21.98 12 21.98C17.53 21.98 21.98 17.53 21.98 12C21.98 6.47 17.53 2.02 12 2.02ZM14.2 14.2 6 18 9.8 9.8 18 6 14.2 14.2Z',
    'streak': 'M12 12.89 9.98 14.91C9.52 15.38 9.14 15.94 9.05 16.55C8.72 18.42 10.17 20.02 12 20.02C13.83 20.02 15.28 18.42 14.95 16.59C14.86 15.94 14.48 15.38 14.02 14.91L12 12.89ZM15.56 6.56C14.39 8.02 12 7.17 12 5.3V3.75C12 2.95 11.11 2.48 10.45 2.95C8.11 4.5 3.98 7.97 3.98 12.98C3.98 15.94 5.58 18.47 7.88 19.88C7.17 18.84 6.84 17.53 7.08 16.17C7.27 15.14 7.83 14.2 8.58 13.45L11.3 10.78C11.67 10.41 12.33 10.41 12.7 10.78L15.42 13.5C16.17 14.2 16.73 15.14 16.92 16.17C17.16 17.53 16.83 18.8 16.12 19.83C18.05 18.66 19.45 16.78 19.83 14.53C20.44 11.25 19.03 8.16 16.64 6.42C16.31 6.19 15.84 6.23 15.56 6.56Z',
    'check': 'M9 16.17 5.53 12.7C5.16 12.33 4.5 12.33 4.12 12.7C3.75 13.08 3.75 13.73 4.12 14.11L8.3 18.28C8.67 18.7 9.33 18.7 9.7 18.28L20.3 7.69C20.67 7.31 20.67 6.7 20.3 6.28C19.92 5.91 19.27 5.91 18.89 6.28L9 16.17Z',
}

# The line's weight on the grid, as SubjectIcon draws it.
STROKE = '1.9'


def subjects() -> dict[str, str]:
    """The app's drawings, by the English name the bank files them under."""
    text = SOURCE.read_text(encoding='utf-8')
    body = text[text.index('const Map<String, String> _built = {'):]
    body = body[:body.index('\n};')]
    found = re.findall(r"^  '([^']+)':\s*\n?\s*'([^']+)',", body, re.M)
    assert len(found) >= 20, f'only {len(found)} drawings read'
    return dict(found)


def number(v: float) -> str:
    return f'{v:.2f}'.rstrip('0').rstrip('.').replace('-0', '0') if abs(v) < 0.005 else f'{v:.2f}'.rstrip('0').rstrip('.')


def plain(path: str) -> str:
    """The same drawing in four commands, all absolute: M, L, C and Z."""
    pen = RecordingPen()
    parse_path(path, pen)
    out = []
    for what, points in pen.value:
        at = ' '.join(f'{number(x)} {number(y)}' for x, y in points)
        if what in ('moveTo', 'lineTo'):
            out.append(('M' if what == 'moveTo' else 'L') + at)
        elif what == 'curveTo':
            assert len(points) == 3, path
            out.append('C' + at)
        elif what == 'closePath':
            out.append('Z')
        else:
            assert what == 'endPath', what
    return ''.join(out)


def key(name: str) -> str:
    return re.sub(r'[^a-z0-9]+', '_', name.lower()).strip('_')


def swift(lines: dict[str, str]) -> str:
    out = [
        '// Made by tool/widget_marks.py from lib/data/subject_icons.dart. Change the',
        '// drawings there and run it again, rather than editing this file.',
        '',
        "/// The app's drawings, on a grid of 24, in absolute M, L, C and Z.",
        'enum AstutMarks {',
        '  /// The weight of a line, as the app draws it.',
        f'  static let stroke = {STROKE}',
        '',
        "  /// The subjects' marks, in line, by the name the bank files them under.",
        '  static let lines: [String: String] = [',
    ]
    for name, path in lines.items():
        out += [f'    // {path}', f'    "{name}":', f'      "{plain(path)}",']
    out += [
        '  ]',
        '',
        "  /// The icons the app wears for Today, Explore, the streak and a card read,",
        '  /// solid.',
        '  static let solids: [String: String] = [',
    ]
    for name, path in SOLID.items():
        out += [f'    "{name}":', f'      "{plain(path)}",']
    out += ['  ]', '}', '']
    return '\n'.join(out)


def vector(path: str, comment: str, solid: bool) -> str:
    paint = (
        '        android:fillColor="#FFFFFFFF" />'
        if solid
        else '        android:strokeColor="#FFFFFFFF"\n'
        f'        android:strokeWidth="{STROKE}"\n'
        '        android:strokeLineCap="round"\n'
        '        android:strokeLineJoin="round" />'
    )
    return (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        f'<!-- Made by tool/widget_marks.py. {comment} -->\n'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        '    android:width="24dp"\n    android:height="24dp"\n'
        '    android:viewportWidth="24"\n    android:viewportHeight="24">\n'
        f'    <path\n        android:pathData="{plain(path)}"\n{paint}\n</vector>\n'
    )


def kotlin(lines: dict[str, str]) -> str:
    rows = '\n'.join(f'        "{n}" -> R.drawable.mark_{key(n)}' for n in lines)
    return f'''package com.astuto.app

/// The subjects' marks, by the name the bank files them under. Made by
/// tool/widget_marks.py from lib/data/subject_icons.dart, with the drawings
/// themselves (res/drawable/mark_*.xml).
internal object Marks {{
    /// The drawing of [subject], white, or 0 for one this build has none of.
    fun of(subject: String): Int = when (subject) {{
{rows}
        else -> 0
    }}
}}
'''


def main() -> None:
    lines = subjects()
    SWIFT.write_text(swift(lines), encoding='utf-8')
    drawable = ANDROID / 'res/drawable'
    for old in drawable.glob('mark_*.xml'):
        old.unlink()
    for name, path in lines.items():
        (drawable / f'mark_{key(name)}.xml').write_text(
            vector(path, f'{name}: {path}', False), encoding='utf-8')
    for name, path in SOLID.items():
        (drawable / f'mark_{name}.xml').write_text(
            vector(path, f"The app's icon for it: {name}.", True), encoding='utf-8')
    (ANDROID / 'kotlin/com/astuto/app/Marks.kt').write_text(kotlin(lines), encoding='utf-8')
    print(f'{len(lines)} subjects and {len(SOLID)} icons written')


if __name__ == '__main__':
    main()
