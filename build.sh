#!/bin/bash
# Builds YardCast.app (Apple Silicon, macOS 26+) from YardCast.xcodeproj.
#   ./build.sh                    -> ./build/YardCast.app
#   SIGN_ID="Developer ID" ./build.sh  -> codesign with that identity
set -euo pipefail

cd "$(dirname "$0")"

# ==============================================================
VERSION="0.1.10"     # <-- BUMP THIS each change
#   patch +1  small change or fix
#   minor +1  new feature, reset patch to 10
# ==============================================================

APP_NAME="YardCast.app"
BUILD_DIR="build"
APP_DIR="${BUILD_DIR}/${APP_NAME}"
DERIVED_DATA="${BUILD_DIR}/DerivedData"
BUNDLE_ID="co.dataspike.yardcast"
MIN_MACOS="26.0"

command -v xcodebuild >/dev/null || {
  echo "xcodebuild not found - install Xcode on macOS" >&2
  exit 1
}

./Scripts/generate-app-icons.sh

# Keep in-app version string in sync with VERSION
perl -0pi -e 's/static let version = "[^"]+"/static let version = "'"${VERSION}"'"/' YardCast/BuildInfo.swift

rm -rf "${APP_DIR}"
mkdir -p "${BUILD_DIR}"

xcodebuild \
  -project YardCast.xcodeproj \
  -scheme YardCast \
  -configuration Release \
  -destination "generic/platform=macOS" \
  -derivedDataPath "${DERIVED_DATA}" \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO \
  MACOSX_DEPLOYMENT_TARGET="${MIN_MACOS}" \
  MARKETING_VERSION="${VERSION}" \
  CURRENT_PROJECT_VERSION="${VERSION}" \
  GCC_TREAT_WARNINGS_AS_ERRORS=YES \
  SWIFT_TREAT_WARNINGS_AS_ERRORS=YES \
  SWIFT_STRICT_CONCURRENCY=complete \
  CODE_SIGN_IDENTITY="${SIGN_ID:--}" \
  clean build

BUILT_APP=$(find "${DERIVED_DATA}" -path "*/Build/Products/Release/${APP_NAME}" -maxdepth 6 -type d | head -n 1)
test -d "${BUILT_APP}" || { echo "built app not found under ${DERIVED_DATA}" >&2; exit 1; }
cp -R "${BUILT_APP}" "${APP_DIR}"

if [ -n "${SIGN_ID:-}" ]; then
  codesign --force --sign "${SIGN_ID}" "${APP_DIR}" && echo "signed with ${SIGN_ID}"
else
  codesign --force --sign - --timestamp=none "${APP_DIR}" >/dev/null 2>&1 \
    && echo "ad-hoc signed (signature changes each rebuild - see SIGN_ID)" \
    || echo "codesign skipped (unsigned bundle still runs locally)"
fi

echo "built: ${APP_DIR}  (v${VERSION}, ${BUNDLE_ID}, macOS ${MIN_MACOS}+ arm64)"