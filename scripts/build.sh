#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/cache build/rendered
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
xcrun swiftc -Onone src/Render.swift -o build/render
build/render build/rendered
build/render build/rendered preview
python3 scripts/package.py --build build/rendered
