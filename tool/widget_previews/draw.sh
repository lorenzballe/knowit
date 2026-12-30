#!/bin/bash
# Draws the iPhone's widgets to pictures, on a Mac with Xcode:
#
#   tool/widget_previews/draw.sh <out>
#
# The widgets' own code is first checked against iOS 15, the oldest phone the
# app runs on, then compiled for iOS with Render.swift and run: in a
# simulator when SIMULATOR names one that is booted, or straight on the Mac,
# as an iPad app runs there.
set -euo pipefail
cd "$(dirname "$0")/../.."
out="${1:?where to}"
mkdir -p "$out"
work="$(mktemp -d)"
chip="$(uname -m)"
widgets=(ios/AstutWidget/AstutWidget.swift ios/AstutWidget/AstutWidgetViews.swift ios/AstutWidget/AstutMarks.swift)

echo "== the widgets, as the extension compiles them, for iOS 15"
xcrun -sdk iphonesimulator swiftc -typecheck -parse-as-library \
  -target "$chip-apple-ios15.0-simulator" "${widgets[@]}"

# Every question of the bank, one to a line.
python3 - "$work/questions.txt" <<'P'
import json, re, sys
bank = open('lib/data/embedded_bank.dart', encoding='utf-8').read()
cards = json.loads(re.search(r"r'''\n(.*)'''", bank, re.S).group(1))['cards']
asked = [' '.join(c['question'].split()) for c in cards if c.get('question')]
open(sys.argv[1], 'w', encoding='utf-8').write('\n'.join(asked) + '\n')
print(len(asked), 'questions')
P

files=("${widgets[@]}" tool/widget_previews/Render.swift)
if [ -n "${SIMULATOR:-}" ]; then
  xcrun -sdk iphonesimulator swiftc -O -parse-as-library -D ASTUT_PREVIEWS \
    -target "$chip-apple-ios17.0-simulator" "${files[@]}" -o "$work/render"
  xcrun simctl spawn "$SIMULATOR" "$work/render" "$PWD/assets/fonts" \
    "$PWD/tool/widget_previews/samples.json" "$out" "$work/questions.txt"
else
  sdk="$(xcrun --sdk macosx --show-sdk-path)"
  xcrun -sdk macosx swiftc -O -parse-as-library -D ASTUT_PREVIEWS \
    -target "$chip-apple-ios17.0-macabi" \
    -Fsystem "$sdk/System/iOSSupport/System/Library/Frameworks" \
    -I "$sdk/System/iOSSupport/usr/lib/swift" -L "$sdk/System/iOSSupport/usr/lib/swift" \
    "${files[@]}" -o "$work/render"
  "$work/render" "$PWD/assets/fonts" "$PWD/tool/widget_previews/samples.json" "$out" \
    "$work/questions.txt"
fi
rm -rf "$work"
