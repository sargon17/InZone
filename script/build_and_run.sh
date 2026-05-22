#!/usr/bin/env bash
set -euo pipefail

APP_NAME="InZone"
PROJECT="InZone.xcodeproj"
SCHEME="InZone"
CONFIGURATION="Debug"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DERIVED_DATA_DIR="${ROOT_DIR}/.derived-data"
APP_PATH="${DERIVED_DATA_DIR}/Build/Products/${CONFIGURATION}/${APP_NAME}.app"

cd "${ROOT_DIR}"

pkill -x "${APP_NAME}" 2>/dev/null || true

xcodebuild \
  -project "${PROJECT}" \
  -scheme "${SCHEME}" \
  -configuration "${CONFIGURATION}" \
  -derivedDataPath "${DERIVED_DATA_DIR}" \
  build

/usr/bin/open -n "${APP_PATH}"

if [[ "${1:-}" == "--verify" ]]; then
  sleep 2
  pgrep -x "${APP_NAME}" >/dev/null
  echo "${APP_NAME} is running."
fi
