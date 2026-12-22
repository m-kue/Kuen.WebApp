#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-https://m-kue.github.io/Kuen.WebApp}"
OUT_DIR="${OUT_DIR:-dist-apps}"
WORK_DIR="${WORK_DIR:-build-apps}"
APPS="TrainingWatch TimeTimer MusicPlayer"

page_for() {
  case "$1" in
    TrainingWatch) echo "trainingwatch.html" ;;
    TimeTimer) echo "timetimer.html" ;;
    MusicPlayer) echo "musicplayer.html" ;;
  esac
}

if ! command -v bubblewrap >/dev/null 2>&1; then
  echo "bubblewrap wird installiert (npm install -g bubblewrap) ..."
  npm install -g bubblewrap
fi

mkdir -p "$OUT_DIR" "$WORK_DIR"

for app in $APPS; do
  page="$(page_for "$app")"
  manifest_url="$BASE_URL/$app/manifest.webmanifest"
  echo "== $app (Manifest: $manifest_url) =="
  rm -rf "$WORK_DIR/$app"
  mkdir -p "$WORK_DIR/$app"
  cd "$WORK_DIR/$app"
  yes "" | bubblewrap init --manifest "$manifest_url"
  bubblewrap build
  apk="$(find . -name 'app-release.apk' -o -name 'app-debug.apk' | head -n 1)"
  if [ -z "$apk" ]; then
    echo "Kein APK fuer $app gefunden!"
    exit 1
  fi
  cp "$apk" "../../$OUT_DIR/$app.apk"
  cd - >/dev/null
  echo "   -> $OUT_DIR/$app.apk"
done

echo "Fertig. APKs liegen in $OUT_DIR/"
