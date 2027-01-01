#!/bin/bash
# Use the selected full Xcode. Never install tools or change xcode-select.
set -eu
cd "$(dirname "$0")/.."
if [ "$(uname -s)" != Darwin ]; then
    echo 'BLOCKED Run on the test Mac with full Xcode.'
    exit 2
fi
if ! /usr/bin/xcode-select -p >/dev/null 2>&1 || ! /usr/bin/xcrun --find xcodebuild >/dev/null 2>&1 || ! /usr/bin/xcrun --find python3 >/dev/null 2>&1; then
    echo 'BLOCKED Check Xcode and its Command Line Tools selection locally.'
    exit 2
fi
exec /usr/bin/xcrun python3 -I tools/device_lab.py "$@"
