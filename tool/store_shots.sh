#!/bin/bash
# Every store picture, from the app as it is: the drawn cards photographed at
# the size each device gives them (tool/cards/card_check.cjs), the app on each
# device in each language (tool/store_shots.dart), then set under their
# captions at each store's sizes (store/compose_shots.py).
#
#   tool/store_shots.sh [OUT] [lang ...]     OUT defaults to build/store-shots
#
# The pictures land in store/google-play/ and store/app-store/.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=${1:-build/store-shots}; shift || true
LANGS=${*:-en it de es fr pt}
# Each device the camera holds, and the size of the card on Today there
# (store_shots.dart prints it: "the card is Size(...)").
declare -A CARD=([android]=378x643 [tab7]=436x777 [tab10]=436x837 [iphone69]=416x725 [iphone65]=390x679 [ipad13]=436x837)
# Today's first card and the one played through (store_shots.dart), and the
# third of Google Play's feature graphic (store/compose_shots.py).
CARDS="food-cut-the-farmland art-turn-the-ambassadors history-caesar-cipher-wheel"
for lang in $LANGS; do
  for device in "${!CARD[@]}"; do
    faces="$OUT/faces/$lang/$device"; mkdir -p "$faces"
    for id in $CARDS; do
      [ -f "$faces/$id-medium-end.png" ] && continue
      BARE=1 CARD=${CARD[$device]} SCALE=3 LANG_SHOT=$lang node tool/cards/card_check.cjs tool/cards/bank/*/$id.html "$faces" | tail -1
    done
    mkdir -p "$OUT/raw/$lang/$device"
    FACES="$faces" SHOTS="$OUT/raw/$lang/$device" DEVICE=$device LANG_SHOT=$lang \
      flutter test --no-pub tool/store_shots.dart --update-goldens | tail -1
  done
done
git checkout pubspec.lock 2>/dev/null || true
python3 store/compose_shots.py "$OUT/raw" $LANGS
