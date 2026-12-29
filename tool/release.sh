#!/usr/bin/env bash
# Builds what gets published: an APK for GitHub and an AAB for Google Play.
set -euo pipefail
cd "$(dirname "$0")/.."

links=config/app_links.json
properties=android/key.properties
output=build/release

fail() {
  echo "release: $1" >&2
  exit 1
}

[ -f "$properties" ] || fail "$properties is missing, run tool/make_keystore.sh"
store=$(sed -n 's/^storeFile=//p' "$properties")
[ -f "$store" ] || fail "the key named in $properties does not exist"
[ -f "$links" ] || fail "$links is missing, copy config/app_links.example.json"
grep -Eq '"REPOSITORY_URL"[[:space:]]*:[[:space:]]*"https://[^/"[:space:]]+[^"[:space:]]*"' "$links" ||
  fail "REPOSITORY_URL in $links is empty or no https address"
[ -z "$(git status --porcelain)" ] || fail "there are changes without a commit"

tool/check_repo.sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test

flutter build apk --release --dart-define-from-file="$links"
flutter build appbundle --release --dart-define-from-file="$links" ||
  fail "no app bundle. If it could not strip debug symbols, install \"Android \
SDK Command-line Tools\" in Android Studio, SDK Manager, SDK Tools"

version=$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)
rm -rf "$output"
mkdir -p "$output"
cp build/app/outputs/flutter-apk/app-release.apk "$output/yapwheel-$version.apk"
cp build/app/outputs/bundle/release/app-release.aab "$output/yapwheel-$version.aab"
(cd "$output" && shasum -a 256 yapwheel-* >SHA256SUMS.txt)

echo
echo "Ready in $output:"
cat "$output/SHA256SUMS.txt"
