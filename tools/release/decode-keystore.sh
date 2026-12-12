#!/usr/bin/env bash
set -euo pipefail

out="$1"

if [ -z "${KEYSTORE_BASE64:-}" ]; then
  echo "::error::ANDROID_KEYSTORE_BASE64 is not set" >&2
  exit 1
fi
if [ -z "${GT4R_KEYSTORE_PASSWORD:-}" ]; then
  echo "::error::ANDROID_KEYSTORE_PASSWORD is not set" >&2
  exit 1
fi

if ! printf '%s' "$KEYSTORE_BASE64" | tr -d '[:space:]' | base64 --decode > "$out"; then
  echo "::error::ANDROID_KEYSTORE_BASE64 is not valid Base64" >&2
  rm -f "$out"
  exit 1
fi
if [ ! -s "$out" ]; then
  echo "::error::ANDROID_KEYSTORE_BASE64 decodes to an empty file" >&2
  rm -f "$out"
  exit 1
fi

if ! keytool -list -keystore "$out" -storetype PKCS12 -storepass:env GT4R_KEYSTORE_PASSWORD -alias gt4r >/dev/null 2>&1; then
  echo "::error::The decoded keystore or ANDROID_KEYSTORE_PASSWORD is invalid" >&2
  rm -f "$out"
  exit 1
fi
