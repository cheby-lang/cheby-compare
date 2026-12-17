# Toolchain paths on Linux, sourced by setup/*.sh; the same paths as langs/linux/*.toml.
# setup/LINUX.md has the commands that install them.
ASDF="$HOME/.asdf/installs"
LINUX_JDK_HOME="$ASDF/java/openjdk-27.0.1"
LINUX_DOTNET_ROOT="$ASDF/dotnet/10.0.403"
LINUX_ELIXIR="$ASDF/elixir/1.20.5-otp-29"
LINUX_LLVM_BIN=/usr/lib/llvm-21/bin
LINUX_SWIFT_BIN=/opt/swift/usr/bin
LINUX_NODE_BIN="$HOME/.vite-plus/js_runtime/node/24.23.0/bin"
LINUX_TSC=/usr/local/lib/node_modules/typescript/node_modules/@typescript/typescript-linux-x64/lib/tsc
PATH="$LINUX_ELIXIR/bin:$ASDF/erlang/29.1.2/bin:$ASDF/rebar/3.28.0/bin:$ASDF/gleam/1.19.2/bin:$ASDF/golang/1.27.3/go/bin:$PATH"
export PATH
