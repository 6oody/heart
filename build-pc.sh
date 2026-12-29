#!/bin/bash
# Build Heart on the owner's PC (Git Bash). Usage: ./build-pc.sh [out.exe] | ./build-pc.sh test
set -euo pipefail
HUB='H:\hub-blood'; W="$HUB\\tools\\winsys"; B=/h/hub-blood/toolchain-0.0.25-installed
export BLOOD_JOBS="${BLOOD_JOBS:-2}" BLOOD_CPU=generic CLANG_NO_DEFAULT_CONFIG=1 BLOOD_DAEMON=0 BLOOD_TOOLCHAIN=local BLOOD_TOOLCHAIN_AUTO=0
export BLOOD_CC="$HUB\\tools\\llvm\\bin\\clang.exe" BLOOD_CACHE_DIR='I:\heart-build\cache'
export BLOOD_STD_STORE="$(cygpath -w $B/share/blood/std-store-0.0.25-*)"
export INCLUDE="$W\\crt\\include;$W\\sdk\\include\\ucrt;$W\\sdk\\include\\shared;$W\\sdk\\include\\um;$W\\sdk\\include\\winrt"
export LIB="$W\\crt\\lib\\x86_64;$W\\sdk\\lib\\ucrt\\x86_64;$W\\sdk\\lib\\um\\x86_64"
export PATH="/h/hub-blood/tools/llvm/bin:$PATH"
cd "$(dirname "$0")/app"
if [ "${1:-}" = test ]; then exec $B/bin/blood.exe test; fi
if [ "${1:-}" = profile ]; then shift; exec $B/bin/blood.exe profile "$@"; fi
if [ "${1:-}" = check ]; then exec $B/bin/blood.exe check; fi
exec $B/bin/blood.exe build --release --opt=3 -o "$(cygpath -w "${1:-/i/heart-build/out/heart-new.exe}")"
