#!/bin/bash
# SlideNote: instalacja i aktualizacja na macOS.
#
#   curl -fsSL https://raw.githubusercontent.com/JedrzejMikolajczak/SlideNoteReleases/main/install.sh | bash
#
# Pobiera najnowsze wydanie z tego repozytorium, kopiuje aplikację do
# /Applications i usuwa flagę kwarantanny, dzięki czemu macOS nie blokuje
# aplikacji niepodpisanej certyfikatem Apple. To samo polecenie służy do
# aktualizacji.
set -euo pipefail

REPO="JedrzejMikolajczak/SlideNoteReleases"
APP="/Applications/SlideNote.app"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "Ten skrypt jest tylko dla macOS. Instalator Windows pobierzesz z https://github.com/$REPO/releases/latest" >&2
  exit 1
fi

# Procesor Apple Silicon także wtedy, gdy terminal działa pod Rosetta.
if [ "$(uname -m)" = "arm64" ] || [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = "1" ]; then
  ARCH="arm64"
else
  ARCH="x64"
fi

echo "Sprawdzam najnowszą wersję SlideNote…"
RELEASE_JSON="$(curl -fsSL -H 'Accept: application/vnd.github+json' "https://api.github.com/repos/$REPO/releases/latest")" || {
  echo "Nie udało się pobrać informacji o wydaniu. Sprawdź połączenie z internetem." >&2
  exit 1
}
URL="$(printf '%s' "$RELEASE_JSON" | grep -o "\"browser_download_url\": *\"[^\"]*-$ARCH\\.dmg\"" | head -1 | sed 's/.*"\(https[^"]*\)"/\1/')"
VERSION="$(printf '%s' "$RELEASE_JSON" | grep -o '"tag_name": *"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')"
if [ -z "$URL" ]; then
  echo "W najnowszym wydaniu nie ma pliku dla architektury $ARCH." >&2
  exit 1
fi

TMP="$(mktemp -d)"
MNT="$TMP/mnt"
cleanup() {
  hdiutil detach "$MNT" -quiet 2>/dev/null || true
  rm -rf "$TMP"
}
trap cleanup EXIT

echo "Pobieram SlideNote $VERSION ($ARCH)…"
curl -fL --progress-bar -o "$TMP/SlideNote.dmg" "$URL"

mkdir -p "$MNT"
hdiutil attach -nobrowse -quiet -mountpoint "$MNT" "$TMP/SlideNote.dmg"
if [ ! -d "$MNT/SlideNote.app" ]; then
  echo "W pobranym obrazie nie ma SlideNote.app." >&2
  exit 1
fi

# Zamknij działającą aplikację, żeby można było ją podmienić.
if pgrep -x "SlideNote" >/dev/null 2>&1; then
  echo "Zamykam działającą aplikację…"
  osascript -e 'tell application "SlideNote" to quit' >/dev/null 2>&1 || true
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    pgrep -x "SlideNote" >/dev/null 2>&1 || break
    sleep 1
  done
fi

echo "Instaluję w /Applications…"
rm -rf "$APP"
ditto "$MNT/SlideNote.app" "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

echo "Gotowe: SlideNote $VERSION jest zainstalowany."
open "$APP" || true
