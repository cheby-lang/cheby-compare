#!/bin/sh
# Resets a Cheby build cache to one that holds the standard library and no benchmark, so that a
# timed build compiles the program and reuses std, as other languages reuse theirs
# (CONVENTIONS.md, "langs/<lang>.toml").
#
# Usage: cheby-cache.sh <cheby> <cache dir> [native|js]
#
# The seed is <cache dir>.std. Untimed builds of runner/cheby-seed fill it, once per cheby binary and
# seed program: for native, the default, one build in each profile, and for js one release bundle.
# Compiled code is keyed by the compiler, the profile and the target, so another binary's seed is of
# no use, and a release build needs std's release code.
set -eu

cheby=$1
cache=$2
target=${3:-native}
seed=$cache.std
here=$(cd "$(dirname "$0")" && pwd)
stamp=$(shasum -a 256 "$cheby" "$here/cheby-seed/src/main.cheby")

if [ "$(cat "$seed.stamp" 2>/dev/null)" != "$stamp" ]; then
  mkdir -p "$(dirname "$seed")"
  rm -rf "$seed"
  cd "$here/cheby-seed"
  if [ "$target" = js ]; then
    CHEBY_CACHE=$seed "$cheby" build --target js --release --bundle -o "$seed.mjs"
    rm -f "$seed.mjs" "$seed.d.mts"
  else
    CHEBY_CACHE=$seed "$cheby" build -o "$seed.bin"
    CHEBY_CACHE=$seed "$cheby" build --release -o "$seed.bin"
    rm -f "$seed.bin"
  fi
  printf '%s\n' "$stamp" >"$seed.stamp"
fi

rm -rf "$cache"
cp -Rp "$seed" "$cache"
