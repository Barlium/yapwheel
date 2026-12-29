#!/usr/bin/env bash
# Creates the upload key for Google Play outside of the repository and points
# android/key.properties to it. Usage: tool/make_keystore.sh [folder]
set -euo pipefail
cd "$(dirname "$0")/.."

folder=${1:-"$HOME/yapwheel-keys"}
properties=android/key.properties
alias=upload

fail() {
  echo "make_keystore: $1" >&2
  exit 1
}

[ ! -e "$properties" ] || fail "$properties already exists, nothing changed"
mkdir -p "$folder"
chmod 700 "$folder"
folder=$(cd "$folder" && pwd -P)
case "$folder/" in
  "$(pwd -P)"/*) fail "the key must not be inside the repository" ;;
esac
store="$folder/upload.jks"
[ ! -e "$store" ] || fail "$store already exists, nothing changed"

keytool=keytool
if [ -n "${JAVA_HOME:-}" ]; then
  keytool="$JAVA_HOME/bin/keytool"
elif [ -x "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool" ]; then
  keytool="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"
fi
"$keytool" -help >/dev/null 2>&1 || fail "keytool not found, set JAVA_HOME"

read -rsp "New password (at least 12 characters): " password
echo
read -rsp "Repeat it: " again
echo
[ "$password" = "$again" ] || fail "the passwords differ"
[ "${#password}" -ge 12 ] || fail "the password is too short"
case "$password" in
  *\\*) fail "please use no backslash" ;;
esac

# Through the environment, so it never shows up in the process list.
KEY_PASSWORD="$password" "$keytool" -genkeypair -keystore "$store" \
  -storetype PKCS12 -alias "$alias" -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=Yapwheel" -storepass:env KEY_PASSWORD -keypass:env KEY_PASSWORD
chmod 600 "$store"

(
  umask 077
  printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=%s\nkeyPassword=%s\n' \
    "$store" "$password" "$alias" "$password" >"$properties"
)

echo
echo "Created $store"
echo "Keep a copy of this file and the password in a safe place."
echo "Both are never checked in."
