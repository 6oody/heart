#!/bin/bash
set -euo pipefail
ROOT="$HOME/workspace/heimdall-blood"
export LIB="$ROOT/build-win/xwin/crt/lib/x86_64;$ROOT/build-win/xwin/sdk/lib/um/x86_64;$ROOT/build-win/xwin/sdk/lib/ucrt/x86_64"
export INCLUDE="$ROOT/build-win/xwin/crt/include;$ROOT/build-win/xwin/sdk/include/ucrt;$ROOT/build-win/xwin/sdk/include/um;$ROOT/build-win/xwin/sdk/include/shared"
cd "$HOME/workspace/heart/app"
export BLOOD_CPU=generic
"$ROOT/toolchain/blood-0.0.25/blood" build --release --opt=3 --target=windows-x64 -o "$HOME/workspace/heart/heart-new.exe"
