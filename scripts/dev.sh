#!/bin/bash
#
# Local development helpers for Ice.
#
# Usage: scripts/dev.sh <command>
#
#   lint    Run SwiftLint with the repository configuration (same as CI).
#   build   Build the app for local development using ad-hoc signing.
#   check   Run lint, then build.
#   clean   Remove local build artifacts.
#
set -euo pipefail

cd "$(dirname "$0")/.."

PROJECT="Ice.xcodeproj"
SCHEME="Ice"
BUILD_DIR="build"
APP_PATH="$BUILD_DIR/Build/Products/Debug/Ice.app"

require_xcode() {
    if ! xcodebuild -version >/dev/null 2>&1; then
        echo "error: xcodebuild is unavailable. Install Xcode, then run:" >&2
        echo "  sudo xcode-select -s /Applications/Xcode.app" >&2
        exit 1
    fi
}

cmd_lint() {
    if ! command -v swiftlint >/dev/null 2>&1; then
        echo "error: swiftlint is unavailable. Install it with: brew install swiftlint" >&2
        exit 1
    fi
    swiftlint lint --strict
}

cmd_build() {
    require_xcode
    xcodebuild \
        -project "$PROJECT" \
        -scheme "$SCHEME" \
        -configuration Debug \
        -derivedDataPath "$BUILD_DIR" \
        DEVELOPMENT_TEAM="" \
        CODE_SIGN_STYLE=Manual \
        CODE_SIGN_IDENTITY="-" \
        CODE_SIGNING_REQUIRED=NO \
        CODE_SIGNING_ALLOWED=YES \
        build
    echo "Built $APP_PATH"
}

cmd_clean() {
    rm -rf "$BUILD_DIR"
}

case "${1:-}" in
    lint)
        cmd_lint
        ;;
    build)
        cmd_build
        ;;
    check)
        cmd_lint
        cmd_build
        ;;
    clean)
        cmd_clean
        ;;
    *)
        echo "usage: $(basename "$0") {lint|build|check|clean}" >&2
        exit 1
        ;;
esac
