#!/usr/bin/env bash
set -euo pipefail

# Detecta JAVA_HOME se não estiver setado (best-effort)
if [[ -z "${JAVA_HOME:-}" ]]; then
  if command -v java >/dev/null 2>&1; then
    JAVA_BIN="$(readlink -f "$(command -v java)")" || JAVA_BIN=""
    if [[ -n "$JAVA_BIN" ]]; then
      JAVA_HOME="$(dirname "$(dirname "$JAVA_BIN")")"
      export JAVA_HOME
    fi
  fi
fi

echo "========== Android + Fastlane =========="
echo "User: $(whoami)"
echo "JAVA_HOME: ${JAVA_HOME:-<não definido>}"
echo "Java version:"
java -version || true
echo "Ruby:"
ruby -v || true
echo "Fastlane:"
fastlane --version || true
echo "Android SDK: ${ANDROID_SDK_ROOT:-<não definido>}"
echo "PATH: ${PATH}"
echo "========================================"

if [[ -n "${GOOGLE_APPLICATION_CREDENTIALS:-}" && -f "${GOOGLE_APPLICATION_CREDENTIALS}" ]]; then
  echo "GOOGLE_APPLICATION_CREDENTIALS detectado em ${GOOGLE_APPLICATION_CREDENTIALS}"
fi

exec "$@"
