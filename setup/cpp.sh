#!/bin/sh
# Extra setup for C++ (langs/cpp.toml). Idempotent: installs only what is missing.
#
# - The compiler is Apple clang from Xcode.app, called by its real path in the Xcode toolchain
#   with SDKROOT set to the Xcode.app macOS SDK (langs/cpp.toml), not the /usr/bin/clang++ xcrun
#   trampoline. The Command Line Tools alone are not enough. Nothing is installed for it; this
#   script only checks that the exact paths the config uses are there.
# - make, for compile_large's generated Makefile: the GNU make inside Xcode.app
#   (benchmarks/compile_large/cpp/impl.toml), also called by its real path.
# - nlohmann/json (header-only) for json_roundtrip, from Homebrew. Its headers land in
#   /opt/homebrew/opt/nlohmann-json/include, which json_roundtrip's impl.toml adds with -isystem.
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
if [ "$(uname -s)" = Linux ]; then
  . "$ROOT/langs/linux/paths.sh"
  for f in "$LINUX_LLVM_BIN/clang++" /usr/bin/make; do
    [ -e "$f" ] || { echo "cpp: $f is missing; see setup/LINUX.md" >&2; exit 1; }
  done
  # nlohmann/json 3.12.0: Ubuntu 26.04's nlohmann-json3-dev is 3.11.3, which lacks what main.cpp uses.
  JSON="$ROOT/build/cpp-lib/nlohmann/json.hpp"
  JSON_SHA=aaf127c04cb31c406e5b04a63f1ae89369fccde6d8fa7cdda1ed4f32dfc5de63
  if ! echo "$JSON_SHA  $JSON" | sha256sum -c --status 2>/dev/null; then
    echo "cpp: fetching nlohmann/json 3.12.0"
    mkdir -p "$(dirname "$JSON")"
    curl -fsSL -o "$JSON.tmp" https://github.com/nlohmann/json/releases/download/v3.12.0/json.hpp
    echo "$JSON_SHA  $JSON.tmp" | sha256sum -c --status || { echo "cpp: checksum mismatch for json.hpp" >&2; exit 1; }
    mv "$JSON.tmp" "$JSON"
  fi
  echo "  ok       nlohmann/json 3.12.0"
  echo "cpp: $("$LINUX_LLVM_BIN/clang++" --version | head -n 1)"
  echo "cpp: $(/usr/bin/make --version | head -n 1)"
  exit 0
fi

DEV=/Applications/Xcode.app/Contents/Developer
CXX="$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang++"
MAKE="$DEV/usr/bin/make"
SDK="$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"

missing=0
for f in "$CXX" "$MAKE"; do
  if [ ! -x "$f" ]; then
    echo "cpp: $f is missing" >&2
    missing=1
  fi
done
if [ ! -d "$SDK" ]; then
  echo "cpp: $SDK is missing" >&2
  missing=1
fi
if [ "$missing" -ne 0 ]; then
  echo "cpp: langs/cpp.toml needs Xcode.app in /Applications (the Command Line Tools alone are" >&2
  echo "     not enough); install Xcode from the App Store and open it once to finish setup" >&2
  exit 1
fi

if [ -f /opt/homebrew/opt/nlohmann-json/include/nlohmann/json.hpp ]; then
  echo "  ok       nlohmann-json ($(brew list --versions nlohmann-json 2>/dev/null || echo present))"
elif command -v brew >/dev/null 2>&1; then
  echo "brew install nlohmann-json"
  brew install nlohmann-json
else
  echo "cpp: Homebrew is needed to install nlohmann-json" >&2
  exit 1
fi

echo "cpp: $("$CXX" --version | head -n 1)"
echo "cpp: $("$MAKE" --version | head -n 1)"
