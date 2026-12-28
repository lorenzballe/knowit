#!/bin/bash
# Signs the Android bundle GitHub built, on the owner's own computer: the
# upload key stays there and never goes to GitHub.
#
#   bash tool/release/firma_android.sh [FILE]
#
# FILE is what the "Android bundle" run on GitHub left: the .zip as it was
# downloaded, or the app-release.aab inside it. Without it, the newest
# astute-aab-*.zip in Downloads. The key is the one android/key.properties
# names. The signed copy is written beside FILE, and FILE is left as it is.
#
# The bundle comes signed with the debug key, and Google Play refuses a bundle
# that still carries it: that signature is taken off before the real one goes on.
set -euo pipefail
cd "$(dirname "$0")/../.."
ferma() { echo; echo "FERMO: $1"; exit 1; }

props=android/key.properties
[ -f "$props" ] || ferma "su questo computer non c'è $PWD/$props, il file che dice dov'è la chiave di Google Play. Va lanciato dal computer con cui hai pubblicato l'ultima versione."
leggi() { sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" "$props" | tr -d '\r' | head -n 1; }
chiave=$(leggi storeFile); nome=$(leggi keyAlias)
export ASTUTE_STORE ASTUTE_KEY
ASTUTE_STORE=$(leggi storePassword); ASTUTE_KEY=$(leggi keyPassword)
# As Gradle reads it: a path of its own is from android/app.
case $chiave in /*) ;; *) chiave=android/app/$chiave ;; esac
[ -f "$chiave" ] || ferma "la chiave di Google Play non è dove dice $props: $chiave"

# Java: the computer's own, or the one inside Android Studio.
trova() {
  local d
  for d in "${JAVA_HOME:-/nessuno}/bin" "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin" \
           "$HOME/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin" "/opt/android-studio/jbr/bin"; do
    [ -x "$d/$1" ] && { echo "$d/$1"; return; }
  done
  # A Mac without Java answers to its name all the same, and only complains.
  command -v "$1" >/dev/null && "$(command -v "$1")" -help >/dev/null 2>&1 && command -v "$1"
}
firma=$(trova jarsigner || true)
[ -n "$firma" ] || ferma "non trovo Java. Apri Android Studio una volta, oppure installa Java, e rilancia."

da=${1:-$(ls -t "$HOME"/Downloads/astute-aab-*.zip 2>/dev/null | head -n 1 || true)}
[ -n "$da" ] && [ -f "$da" ] || ferma "non trovo il file scaricato da GitHub (astute-aab-….zip nella cartella Download)."
dove=$(cd "$(dirname "$da")" && pwd); base=$(basename "$da")
lavoro=$(mktemp -d); trap 'rm -rf "$lavoro"' EXIT
case $da in
  *.zip) unzip -q -o "$da" app-release.aab -d "$lavoro" || ferma "dentro $base non c'è app-release.aab." ;;
  *.aab) cp "$da" "$lavoro/app-release.aab" ;;
  *) ferma "mi serve il file .zip o .aab scaricato da GitHub, non $base." ;;
esac

zip -q -d "$lavoro/app-release.aab" 'META-INF/*.SF' 'META-INF/*.RSA' 'META-INF/*.DSA' 'META-INF/*.EC' META-INF/MANIFEST.MF >/dev/null 2>&1 || true
esito=$("$firma" -sigalg SHA256withRSA -digestalg SHA-256 -keystore "$chiave" \
  -storepass:env ASTUTE_STORE -keypass:env ASTUTE_KEY "$lavoro/app-release.aab" "$nome" 2>&1) ||
  ferma "la firma non è riuscita: $(echo "$esito" | grep -v '^Picked up' | head -n 1)"
"$firma" -verify "$lavoro/app-release.aab" 2>&1 | grep -q "jar verified" || ferma "il file firmato non supera il controllo."
firme=$(unzip -l "$lavoro/app-release.aab" | grep -cE 'META-INF/[^/]+\.(RSA|DSA|EC)$' || true)
[ "$firme" = 1 ] || ferma "nel file ci sono $firme firme invece di una."

fuori="$dove/$(basename "${base%.*}")-firmato.aab"
mv "$lavoro/app-release.aab" "$fuori"
echo
echo "FATTO. Il file da caricare su Google Play è:"
echo "  $fuori"
