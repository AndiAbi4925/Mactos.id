#!/bin/bash
# No signing, provider, real capture, external listeners or screen permissions.
set -euo pipefail
cd "$(dirname "$0")/.."
dir=$(mktemp -d)
trap 'rm -f "$dir/apple-smoke"; rmdir "$dir"' EXIT
xcrun swiftc -swift-version 5 -parse-as-library -D LAB_TEST \
    apple/Sources/{Video,Link,Capture,Host,Phone}.swift tools/apple-smoke.swift -o "$dir/apple-smoke"
"$dir/apple-smoke" "$@"
