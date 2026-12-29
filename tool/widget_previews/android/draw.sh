#!/bin/bash
# Draws Android's home-screen widgets to pictures, from their own code and
# layouts, without a phone or an emulator:
#
#   tool/widget_previews/android/draw.sh <out>            every sort of screen and day
#   tool/widget_previews/android/draw.sh <out> census     how each question of the bank would stand
#   tool/widget_previews/android/draw.sh gallery          the pictures the app carries for the
#                                                         phone's widget gallery, into res/
#
# It asks for Java 17 or later, Gradle, and the Android SDK's platform 35 or
# later and build tools (ANDROID_HOME; or ANDROID_JAR and AAPT2 on their
# own). What else it runs with, some 300 MB, it fetches the first time and
# keeps in KIT.
set -euo pipefail
cd "$(dirname "$0")/../../.."
here=tool/widget_previews/android
app=android/app/src/main
what="${2:-pictures}"
if [ "${1:?where to}" = gallery ]; then what=gallery; out="$(mktemp -d)"; else out="$1"; fi
mkdir -p "$out"
out="$(cd "$out" && pwd)"
export KIT="${KIT:-$HOME/.cache/astute-widget-kit}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS

if [ -n "${ANDROID_HOME:-}" ]; then
  ANDROID_JAR="${ANDROID_JAR:-$(ls "$ANDROID_HOME"/platforms/android-*/android.jar | sort -V | tail -1)}"
  AAPT2="${AAPT2:-$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | sort -V | tail -1)}"
fi
if [ ! -d "$KIT/lib" ]; then
  mkdir "$work/kit" && cp "$here/kit.gradle" "$work/kit/build.gradle" && touch "$work/kit/settings.gradle"
  gradle -q --no-daemon -p "$work/kit" kit
fi
# Gradle carries a Kotlin compiler.
gradle="${GRADLE_LIB:-$(cd "$(dirname "$(readlink -f "$(command -v gradle)")")/../lib" && pwd)}"
kotlinc="$(ls "$gradle"/{kotlin-compiler-embeddable,kotlin-stdlib,kotlin-script-runtime,kotlin-reflect,kotlin-daemon-embeddable,kotlinx-coroutines-core-jvm,annotations,trove4j}-*.jar 2>/dev/null | tr '\n' ':')"
kotlin="$(ls "$gradle"/kotlin-stdlib-[0-9]*.jar | head -1)"
lib="$(ls "$KIT"/lib/*.jar | grep -v parameter-injector | tr '\n' ':')"

echo "== the widgets' layouts and code"
mkdir -p "$work"/{gen,classes/com/android/tools,assets/flutter_assets/assets/fonts,tmp}
cp assets/fonts/*.ttf "$work/assets/flutter_assets/assets/fonts/"
"$AAPT2" compile --dir "$app/res" -o "$work/res.zip"
"$AAPT2" link -I "$ANDROID_JAR" -A "$work/assets" --manifest "$here/AndroidManifest.xml" \
  --java "$work/gen" --custom-package com.astuto.app --auto-add-overlay \
  --min-sdk-version 24 --target-sdk-version 36 -o "$work/resources.ap_" "$work/res.zip"
java -Xmx2g -cp "$kotlinc" org.jetbrains.kotlin.cli.jvm.K2JVMCompiler -no-stdlib -no-reflect \
  -jvm-target 17 -cp "$kotlin:$ANDROID_JAR:$lib" -d "$work/classes" \
  $(ls "$app"/kotlin/com/astuto/app/*.kt | grep -v MainActivity.kt) \
  "$here"/MainActivity.kt "$here"/Previews.kt "$work"/gen/com/astuto/app/R.java
javac -nowarn --release 17 -d "$work/classes" "$work"/gen/com/astuto/app/R.java

# Every question of the bank, one to a line.
python3 - "$work/questions.txt" <<'P'
import json, re, sys
bank = open('lib/data/embedded_bank.dart', encoding='utf-8').read()
cards = json.loads(re.search(r"r'''\n(.*)'''", bank, re.S).group(1))['cards']
asked = [' '.join(c['question'].split()) for c in cards if c.get('question')]
open(sys.argv[1], 'w', encoding='utf-8').write('\n'.join(asked) + '\n')
P

cat > "$work/classes/com/android/tools/test_config.properties" <<C
android_resource_apk=$work/resources.ap_
android_merged_manifest=$PWD/$here/AndroidManifest.xml
android_merged_assets=$work/assets
android_custom_package=com.astuto.app
C
echo sdk=34 > "$work/classes/robolectric.properties"
opens=()
for package in java.lang java.lang.reflect java.util java.io java.net java.nio java.text jdk.internal.access; do
  opens+=("--add-opens=java.base/$package=ALL-UNNAMED")
done
echo "== $what"
java -Xmx3g "${opens[@]}" --add-opens=java.desktop/java.awt.font=ALL-UNNAMED \
  -Djava.io.tmpdir="$work/tmp" -Djava.awt.headless=true \
  -Drobolectric.offline=true -Drobolectric.dependency.dir="$KIT/phone" -Drobolectric.logging.enabled=false \
  -Dastut.out="$out" -Dastut.samples="$PWD/tool/widget_previews/samples.json" \
  -Dastut.gallery="$PWD/tool/widget_previews/gallery.json" -Dastut.questions="$work/questions.txt" \
  -cp "$work/classes:$kotlin:$lib:$ANDROID_JAR" org.junit.runner.JUnitCore "com.astuto.app.${what^}" \
  | grep -v '^$'

if [ "$what" = gallery ]; then
  # Into the app, as light as they can be and look the same: the flat ones in
  # as many colours as they have, the streak, with its lights, as a photograph.
  python3 - "$out" "$app/res" <<'P'
import pathlib, sys
from PIL import Image
out, res = map(pathlib.Path, sys.argv[1:])
total = 0
for path in sorted(out.glob('drawable*-nodpi/*.webp')):
    picture = Image.open(path).convert('RGBA')
    to = res / path.relative_to(out)
    to.parent.mkdir(exist_ok=True)
    if 'streak' in path.name:
        picture.save(to, quality=90, method=6)
    else:
        few = picture.quantize(256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).convert('RGBA')
        few.putalpha(few.getchannel('A').point(lambda a: 255 if a > 250 else a))
        few.save(to, lossless=True, quality=100, method=6)
    total += to.stat().st_size
print(f'{total // 1024} KB in the app, a fraction of it on each phone')
P
  rm -rf "$out"
fi
