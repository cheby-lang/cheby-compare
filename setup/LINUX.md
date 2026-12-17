# Toolchains on Linux

`../setup.sh` installs nothing on Linux. These are the commands for x86-64 Ubuntu 26.04. They match the
paths in `langs/linux/`: change both together. Then run `./setup.sh`.

## System packages

```sh
sudo apt install clang libyaml-dev libffi-dev libgmp-dev zlib1g-dev \
  libreadline-dev rlwrap binutils-gold libcurl4-openssl-dev libxml2-dev libpython3-dev libz3-dev
```

Also needed: Rust through rustup, and node 24.23.0 through vite-plus (`vp env install 24.23.0`).

## asdf

Install these with [asdf](https://asdf-vm.com), `asdf install <name> <version>`:

```text
java openjdk-27.0.1
erlang 29.1.2
elixir 1.20.5-otp-29
gleam 1.19.2
dotnet 10.0.403
golang 1.27.3
rebar 3.28.0
```

## Prebuilt tools

| Tool             | Version     | From                                                        | Goes to                                  |
| ---------------- | ----------- | ----------------------------------------------------------- | ---------------------------------------- |
| hyperfine        | 2.0.0       | GitHub `sharkdp/hyperfine`                                  | `/usr/local/bin`                         |
| Zig              | 0.17.1      | <https://ziglang.org/download/>                             | `/opt/zig`, linked in `/usr/local/bin`   |
| Odin             | dev-2026-10 | GitHub `odin-lang/Odin`                                     | `/opt/odin`                              |
| Nim              | 2.2.12      | <https://nim-lang.org/download/nim-2.2.12-linux_x64.tar.xz> | `/opt/nim`, linked in `/usr/local/bin`   |
| Koka             | 3.2.9       | GitHub `koka-lang/koka`                                     | `/usr/local`                             |
| scala-cli        | 1.20.0      | GitHub `VirtusLab/scala-cli`, the static build              | `/usr/local/bin`                         |
| opam             | 2.6.1       | GitHub `ocaml/opam`                                         | `/usr/local/bin`                         |
| Clojure CLI      | 1.12.6.1673 | GitHub `clojure/brew-install`, `linux-install.sh`           | `/usr/local`                             |
| Swift            | 6.4.4       | <https://www.swift.org/install/linux/>, the Ubuntu 26.04 tarball | `/opt/swift`                         |

The Zig, Odin, Nim and Swift archives are unpacked with `--strip-components=1`, so that
`/opt/zig/zig`, `/opt/odin/odin`, `/opt/nim/bin/nim` and `/opt/swift/usr/bin/swiftc` exist.

TypeScript 7.0.2, with node 24's npm:

```sh
sudo env PATH="$HOME/.vite-plus/js_runtime/node/24.23.0/bin:$PATH" \
  npm install -g --prefix /usr/local typescript@7.0.2
```

## Built from source

```sh
# OCaml 5.5.1 into /usr/local, from https://github.com/ocaml/ocaml/archive/refs/tags/5.5.1.tar.gz
./configure && make -j8 && sudo make install

# Ruby 4.0.7 into /opt/ruby, from https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.7.tar.xz;
# YJIT needs rustc on PATH
./configure --prefix=/opt/ruby --enable-yjit --disable-install-doc && make -j8 && sudo make install
```
