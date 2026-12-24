#!/bin/sh
# Makes a new Android signing key for Vonky and gives it to GitHub, so the
# "Build apps" button can sign the Android app.
#
# The password is made by this computer and is never shown. It is kept in a
# file only you can read, next to the key:
#   ~/.vonky/android-upload.jks        the key
#   ~/.vonky/android-key-password.txt  its password
# Keep both. Every later version of the app must be signed with this same key,
# or phones will refuse to update it.
#
# Run from anywhere:  sh api/scripts/android-key.sh
set -eu
umask 077

REPO=Ferousco-dev/vonky-fashion
DIR="$HOME/.vonky"
KEY="$DIR/android-upload.jks"
NOTE="$DIR/android-key-password.txt"
ALIAS=vonky

if [ -e "$KEY" ]; then
  echo "A key is already at $KEY. Nothing was changed."
  echo "To start again, move that file away first."
  exit 1
fi

mkdir -p "$DIR"
VONKY_PASS=$(openssl rand -base64 30 | tr -d '/+=\n')
export VONKY_PASS

keytool -genkeypair -keystore "$KEY" -storetype PKCS12 -alias "$ALIAS" \
  -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Vonky" \
  -storepass:env VONKY_PASS -keypass:env VONKY_PASS >/dev/null 2>&1

printf '%s\n' "$VONKY_PASS" > "$NOTE"
chmod 600 "$KEY" "$NOTE"

base64 -i "$KEY" | gh secret set ANDROID_KEYSTORE_BASE64 --repo "$REPO"
printf '%s' "$VONKY_PASS" | gh secret set ANDROID_STORE_PASSWORD --repo "$REPO"
printf '%s' "$VONKY_PASS" | gh secret set ANDROID_KEY_PASSWORD --repo "$REPO"
printf '%s' "$ALIAS" | gh secret set ANDROID_KEY_ALIAS --repo "$REPO"

echo "Done. The key is at $KEY"
echo "Its password is in $NOTE (not shown here)."
