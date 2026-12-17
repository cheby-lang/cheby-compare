# cheby-compare

Benchmarks that compare [Cheby](../cheby), a pre-1.0 functional language, with 19 other
languages. Each benchmark has one implementation per language, written idiomatically and
following the same algorithm. A Python runner builds them, checks their output and measures run
time, compile time, start-up, peak memory, artifact size and lines of code.

The rules every implementation and tool follows are in [CONVENTIONS.md](CONVENTIONS.md). Read it
before adding or changing an implementation.

## Results

<!-- results:start -->
_Measured on Intel(R) Core(TM) i5-8259U CPU @ 2.30GHz, Ubuntu 26.04.1 LTS (Linux 7.0.0-48-generic), 2026-12-17. Full tables: [RESULTS.md](RESULTS.md); charts: [HTML report](https://cheby-lang.github.io/cheby-compare/)._

| Language                   | Kind        | CPU run vs Rust | Data run vs Rust | Concurrency run vs Rust | CPU + data run vs Rust | Compile vs Rust (cold) |
| -------------------------- | ----------- | --------------: | ---------------: | ----------------------: | ---------------------: | ---------------------: |
| Cheby (JIT, whole process) | jit         |       5.53× (5) |        7.36× (3) |               0.07× (3) |              6.16× (8) |                      – |
| Cheby (AOT)                | aot         |       4.34× (5) |        6.84× (3) |               0.06× (3) |              5.15× (8) |             0.94× (12) |
| Cheby (JS)                 | jsvm        |       5.32× (5) |        13.4× (3) |               0.15× (3) |              7.53× (8) |             0.13× (12) |
| Gleam                      | beam        |       10.1× (5) |        22.6× (3) |               0.34× (3) |              13.7× (8) |             1.87× (12) |
| Rust                       | aot         |       1.00× (5) |        1.00× (3) |               1.00× (3) |              1.00× (8) |             1.00× (12) |
| Go                         | aot         |       1.09× (5) |        1.81× (3) |               0.04× (3) |              1.31× (8) |             0.75× (12) |
| Zig                        | aot         |       0.90× (5) |        1.10× (3) |               1.89× (3) |              0.97× (8) |             67.4× (12) |
| Odin                       | aot         |       1.21× (5) |        2.54× (3) |               1.38× (3) |              1.60× (8) |             14.2× (12) |
| C++                        | aot         |       0.96× (5) |        2.55× (3) |               1.17× (3) |              1.39× (8) |             7.29× (12) |
| Erlang                     | beam        |       7.92× (5) |        17.1× (3) |               0.30× (3) |              10.6× (8) |             1.18× (12) |
| Python                     | interpreter |       37.6× (5) |        5.73× (3) |               0.85× (3) |              18.6× (8) |                      – |
| Java                       | jvm         |       0.90× (5) |        2.44× (3) |               0.17× (3) |              1.31× (8) |             2.47× (12) |
| TypeScript                 | jsvm        |       1.29× (5) |        3.05× (3) |               0.12× (3) |              1.78× (8) |             0.36× (12) |
| Swift                      | aot         |       1.43× (5) |        3.19× (3) |               0.67× (3) |              1.93× (8) |             2.99× (12) |
| C#                         | clr         |       1.20× (5) |        2.91× (3) |               0.19× (3) |              1.67× (8) |             12.9× (12) |
| Elixir                     | beam        |       8.61× (5) |        16.1× (3) |               0.41× (3) |              10.9× (8) |             2.91× (12) |
| Scala                      | jvm         |       1.09× (5) |        2.84× (3) |               0.30× (3) |              1.56× (8) |             13.7× (12) |
| Clojure                    | jvm         |       3.49× (5) |        9.53× (3) |               0.58× (3) |              5.08× (8) |             4.38× (12) |
| Koka                       | aot         |       2.84× (5) |        15.4× (3) |                       – |              5.36× (8) |              16.9× (9) |
| OCaml                      | aot         |       1.26× (5) |        5.02× (3) |               2.97× (3) |              2.11× (8) |             1.04× (12) |
| Nim                        | aot         |       1.14× (5) |        2.06× (3) |               1.17× (3) |              1.43× (8) |             3.66× (12) |
| Ruby                       | interpreter |       18.2× (5) |        3.71× (3) |               3.32× (3) |              10.0× (8) |                      – |

Geometric mean of the per-benchmark ratio to Rust, with the number of benchmarks in parentheses. Below 1× is faster than Rust. Run time is averaged per group (CPU, data, concurrency, and CPU and data together) and never over all three: the concurrency benchmarks compare task runtimes, often lightweight tasks against Rust's OS threads, and one mean over everything would let them hide the CPU and data results. Compile time covers every benchmark with a compile step and is the cold compile (no build server; Scala's and C#'s warm compile is in the per-benchmark tables). Rows marked not comparable are left out: Koka (ping_pong, spawn_many, prime_sieve).

- Koka: cooperative single-threaded std/async (no dynamic spawn); measured but not comparable, and left out of the geometric means

Library variants (a well-known concurrency library instead of the standard one) cover only the benchmarks listed, so they are kept out of the table above:

| Variant              | Benchmarks                         | Run time vs Rust | Run time vs base language |
| -------------------- | ---------------------------------- | ---------------: | ------------------------: |
| Rust (tokio)         | ping_pong, spawn_many, prime_sieve |        0.07× (3) |         0.07× (3) vs Rust |
| Clojure (core.async) | ping_pong, spawn_many, prime_sieve |        1.34× (3) |      2.29× (3) vs Clojure |
| OCaml (Eio)          | ping_pong, spawn_many, prime_sieve |        0.13× (3) |        0.04× (3) vs OCaml |
<!-- results:end -->

The machine also ran its usual background services, with the `powersave` CPU governor, so small
differences are noise. Earlier runs on an Apple M3 are in [results/](results/), and
[ANALYSIS.md](ANALYSIS.md) uses them to explain where Cheby does well and badly, and why.

## Running

### Setup

```sh
./setup.sh             # install what is missing, then run every setup/<lang>.sh
./setup.sh --check     # only report: missing tools, and which setup scripts would run
```

On macOS, `setup.sh` installs the missing Homebrew toolchains, then runs each `setup/<lang>.sh`. A setup
script fetches its language's libraries, fills its caches and checks the paths its config uses,
so that builds work offline. Every step is idempotent, so run it again after changing a
language's dependencies. One failing script does not stop the others, and the failures are
listed at the end. It also builds `../cheby` in release mode when its binary or the
runtime archive that `cheby build` links is missing, and `--build-cheby` rebuilds them.

On Linux, `setup.sh` installs no toolchain. [setup/LINUX.md](setup/LINUX.md) has the commands, and
`setup.sh` checks for what they install before it runs the setup scripts. `langs/linux/<id>.toml`
holds the settings that differ from macOS, mostly paths.

On macOS, two toolchains stay off the default `PATH`, and the configs set them through `env`:

- The JDK is keg-only, at `/opt/homebrew/opt/openjdk/bin`. For a shell, add
  `export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"`.
- Homebrew's .NET needs `DOTNET_ROOT=/opt/homebrew/opt/dotnet/libexec`.

### Verify

```sh
python3 runner/run.py list               # languages, benchmarks, which implementations exist
python3 runner/run.py versions           # toolchain versions
python3 runner/run.py inputs             # generate inputs/data/ (word_freq, json_roundtrip)
python3 runner/run.py verify             # build, run sizes zero and test, diff with expected/
python3 runner/run.py verify --sizes zero,test,bench --diff -l cheby -b nbody
```

`verify` prints a matrix of languages against benchmarks, and with `--diff` the first lines
where an output differs.

### Measure

```sh
python3 runner/run.py measure                          # everything, into results/<date>.json
python3 runner/run.py measure -l cheby rust -b nbody   # a selection
python3 runner/run.py measure --out results/full.json  # a named results file
```

The runner saves the results file after every entry. **Measuring is resumable**: when the
`--out` file exists, the runner skips the entries it already holds, so a run that was
interrupted, or one that adds languages or benchmarks, continues where it stopped.
`--retry-failed` re-measures the entries that did not end `ok`, and `--redo` re-measures all of
them. `--quick` takes 3 runs without warm-up, for smoke tests only. A full run takes hours,
mostly for the slow interpreters and the compile benchmarks.

### Report

```sh
python3 runner/report.py                                   # the newest results/*.json
python3 runner/report.py results/full.json                 # a given results file
python3 runner/report.py results/quick.json --out-dir build/report-test
```

It writes `RESULTS.md` (the tables), `docs/index.html` (charts that switch between log and
linear scale, served by GitHub Pages at <https://cheby-lang.github.io/cheby-compare/>) and the
summary in the Results section above. `--out-dir DIR` writes all three under `DIR` instead, the
summary as `DIR/README-results.md`, for test runs that must not touch the real results.
`--no-readme` leaves the README alone.

### Other options

- `-l LANG...` and `-b BENCH...` select languages and benchmarks, space or comma separated.
- `CHEBY=/path/to/cheby` uses another Cheby binary than `../cheby/target/release/cheby`.
- `--benchmarks-dir DIR` and `--build-root DIR`, before the subcommand, point the runner at
  another set of benchmarks, for example a scratch one to test the runner.
- `python3 runner/loc.py benchmarks/nbody/rust` counts one implementation's lines of code.

Build outputs go to `build/<lang>/<bench>/`, generated inputs to `inputs/data/`. Both are ignored
by git.

## Benchmarks

| Benchmark        | Group         | What it shows                                             |
| ---------------- | ------------- | --------------------------------------------------------- |
| `binary_trees`   | CPU           | allocation and freeing of many small nodes                |
| `nbody`          | CPU           | floating point on a few records, many steps               |
| `spectral_norm`  | CPU           | floating point over vectors, O(n²) per step               |
| `mandelbrot`     | CPU           | tight float loops, no allocation                          |
| `fannkuch_redux` | CPU           | in-place permutation of a small array                     |
| `word_freq`      | data          | reading a file, splitting, hash map counting, sorting     |
| `json_roundtrip` | data          | parsing, walking and serializing a JSON document          |
| `lru_cache`      | data          | an LRU cache under a pseudo-random access stream          |
| `ping_pong`      | concurrency   | message passing between two lightweight tasks             |
| `spawn_many`     | concurrency   | spawning and joining many short tasks                     |
| `prime_sieve`    | concurrency   | a pipeline of filter tasks connected by channels          |
| `hello_world`    | compile speed | the smallest program: cold compile time and start-up      |
| `compile_large`  | compile speed | a generated project of many modules: compile-time scaling |

Each `benchmarks/<bench>/` holds `SPEC.md` (the algorithm and the exact output), `sizes.toml`
(the arguments for sizes `zero`, `test` and `bench`), `expected/<size>.out` and one directory per
language. `NOTES.md`, when present, goes into the report. An implementation's optional
`impl.toml` overrides its language's config and may add `libs`, `notes`, `comparable = false`
with a `comparable_note`, and `known_failure`.

## Languages

| Id                  | Language             | Kind        | Notes                                                   |
| ------------------- | -------------------- | ----------- | ------------------------------------------------------- |
| `cheby`             | Cheby                | JIT         | `cheby run`, whole process with a warm cache, see below |
| `cheby-aot`         | Cheby (AOT)          | AOT         | `cheby build --release` of the same programs, see below |
| `cheby-js`          | Cheby (JS)           | JS VM       | `cheby build --target js --release --bundle`, then node |
| `gleam`             | Gleam                | BEAM        | concurrency through `gleam_erlang` and `gleam_otp`      |
| `rust`              | Rust                 | AOT         | the baseline of the summary ratios                      |
| `go`                | Go                   | AOT         |                                                         |
| `zig`               | Zig                  | AOT         |                                                         |
| `odin`              | Odin                 | AOT         |                                                         |
| `cpp`               | C++                  | AOT         | clang (Apple clang on macOS)                            |
| `erlang`            | Erlang               | BEAM        |                                                         |
| `python`            | Python               | interpreter |                                                         |
| `java`              | Java                 | JVM         |                                                         |
| `typescript`        | TypeScript           | JS VM       | tsc, then node on the emitted JavaScript                |
| `swift`             | Swift                | AOT         |                                                         |
| `csharp`            | C#                   | CLR         | also gets a warm compile (the .NET build server)        |
| `elixir`            | Elixir               | BEAM        |                                                         |
| `scala`             | Scala                | JVM         | also gets a warm compile (Bloop)                        |
| `clojure`           | Clojure              | JVM         |                                                         |
| `koka`              | Koka                 | AOT         | see "Koka" below                                        |
| `ocaml`             | OCaml                | AOT         |                                                         |
| `nim`               | Nim                  | AOT         |                                                         |
| `ruby`              | Ruby                 | interpreter | runs with `--yjit`                                      |
| `rust-tokio`        | Rust (tokio)         | AOT         | library variant, concurrency benchmarks only            |
| `clojure-coreasync` | Clojure (core.async) | JVM         | library variant, concurrency benchmarks only            |
| `ocaml-eio`         | OCaml (Eio)          | AOT         | library variant, concurrency benchmarks only            |

The toolchain versions are in [CONVENTIONS.md](CONVENTIONS.md#languages), and
`python3 runner/run.py versions` prints the installed ones. Each language has a
`langs/<id>.toml` that says how to build, clean, run and measure it, a guide `langs/<id>.md` for
writing implementations, and, when it needs more than its toolchain, `setup/<id>.sh`.

**Library variants.** For the three concurrency benchmarks (`ping_pong`, `spawn_many` and
`prime_sieve`), a well-known library changes the picture for some languages, so they get a second
row: tokio for Rust, core.async for Clojure and Eio for OCaml. A variant appears only in those three
benchmarks. The report labels it with its library, for example "Rust (tokio)". The variants get
their own summary table, because a geometric mean over three benchmarks does not compare with the
per-language means over all of them. Gleam has no concurrency in its standard library, so its main
row uses `gleam_erlang` and `gleam_otp`, and it has no variant.

### Koka

- **`compile_large` at the bench size does not build on macOS.** Koka's generated C header for each
  module includes the header of every module it imports, so the chain of 200 modules nests 200
  headers deep. Apple clang stops at its include-depth limit of 200 ("#include nested too deeply")
  and has no flag to raise it, so a macOS report shows that reason, from `known_failure` in the
  implementation's `impl.toml`. On Linux Koka uses gcc, and `impl.linux.toml` raises the limit with
  `-fmax-include-depth`.
- **The three concurrency rows are measured but not comparable.** Koka's `std/async` schedules
  strands cooperatively on one thread and has no dynamic spawn, and `spawn_many` writes its own
  cooperative scheduler as an effect handler, as its SPEC says. The rows carry
  `comparable = false`: the report shows them, tagged "not comparable" with the reason as a
  footnote, and leaves them out of the geometric means and the "vs fastest" baselines.

## Methodology

The full rules are in [CONVENTIONS.md](CONVENTIONS.md#measurement). In short:

- **Output first.** Every program's stdout at sizes `zero` and `bench` must match
  `expected/<size>.out` byte for byte before anything is timed. A wrong output is reported, not
  timed.
- **Integer output only.** Languages format floats differently, so every float is printed as an
  integer, `round(x * 10^k)` with `k` fixed by the spec. The outputs are byte-identical across
  languages.
- **Run time** is the median of 10 [hyperfine](https://github.com/sharkdp/hyperfine) runs after
  one warm-up, at the bench size, with min and max. A run over 5 s gets 3 runs, and one over
  60 s a single run, which the report marks "(n=1)"; the output check serves as their warm-up.
  A run over 300 s is recorded as a timeout.
- **Start-up** is the median run at size 0.
- **Compile time** is the median of 5 hyperfine runs of the build command, each after `clean`.
  It is the **cold** compile, with no build server running. It is the main compile number and
  the one in the summary, since Cheby and most languages have no server.
- **Warm compile** is a second column for the two languages whose normal workflow keeps a build
  server running: Scala (Bloop) and C# (the .NET build server and shared compiler). The runner
  starts the server, does three warm-up builds, then times five builds after `clean`.
- **Third-party libraries are not part of compile time.** `clean` removes only the program's own
  outputs and keeps the fetched and compiled dependencies (JSON libraries, tokio, core.async,
  Eio), so the number is the time to compile the program, not its libraries. For Cheby, `clean`
  resets its build cache to one that holds std (see "Cheby's three rows").
- **Ruby runs with `--yjit`**, its recommended production setting. Other interpreters run with
  their defaults.
- **Peak memory** is the maximum resident set size of one bench-size run under
  `/usr/bin/time` (`-l` on macOS, `-v` on Linux). **Artifact size** is the size of the built
  executable, jar or dll. **Lines of code** count non-blank lines that are not only a comment, without manifests.
- Builds use each language's release defaults, and runs use the deployable form, never a build
  tool's run command. The runner measures one thing at a time, and nothing else should run.
- **Comparisons.** The summary gives each language's geometric mean of its per-benchmark ratio
  to Rust. Rows marked `comparable = false` are shown but left out of the means and of the
  "vs fastest" baseline, and the library variants get their own table.

### Cheby's three rows

Cheby has three rows on the same programs, `benchmarks/<bench>/cheby/`. They differ in how the
program is run, in the target and in the build profile. Each has its own build cache under `build/`,
through `CHEBY_CACHE`, so a measurement never touches the machine's cache.

- **Cheby (AOT)**, id `cheby-aot`, is `cheby build --release`. Its run time is the executable, its
  artifact size is the executable, and its compile time is a release build from a cache that holds
  the standard library and none of the program. This is the row to compare with the other languages,
  which all build with their release defaults.
- **Cheby (JS)**, id `cheby-js`, is `cheby build --target js --release --bundle`: one ES module with
  the program, the part of the standard library it uses and the JavaScript runtime. Its run time is
  node on that module, its artifact size is the module, not minified, and its compile time starts
  from a cache that holds the standard library, as for AOT. Node is the binary that runs the
  TypeScript row, so these two compare the code and not the engine. On this target an `Int` holds
  53 bits and a fiber runs on node's one thread.
- **Cheby (JIT, whole process)**, id `cheby`, is `cheby run` as a developer types it: the debug
  profile, with the program's code in the cache. Its run time is the whole process: start-up,
  loading the cached code and the program. It has no compile time of its own, so it shows none and
  is left out of the compile means.

**The release profile.** Cheby gained `--release` on 2026-11-22. A release build calls functions
directly, runs Cranelift's optimizer (not for JS), inlines small functions across modules and from
the standard library, and makes its own copies of generic functions for the dictionaries and
callbacks it passes them. The debug profile does none of that across modules, so that an edit rebuilds one module. Until
2026-11-22 the JIT and AOT rows were both debug builds.

**Why the cache is reset.** `cheby build` caches each module's compiled code, so a rebuild that only
removes the executable compiles nothing. `clean` runs `runner/cheby-cache.sh`, which restores a seed
that holds std, as other languages keep their compiled standard library. Untimed builds of
`runner/cheby-seed/`, a program that reaches every std module the benchmarks use, fill the seed once
per `cheby` binary: one in each profile for the JIT and AOT rows, and a release bundle for the JS row.
A timed build compiles the program and links it. Most of an executable's time is the link.

**Why the JIT has no estimate any more.** Until M3 the runner estimated compile time as a size-0 run
and run time as a bench-size run minus that. `cheby run` now loads cached code, so a warm size-0 run
compiles nothing, and that estimate would be a cache load.

For `compile_large`, the JIT row is one cold `cheby run` of the generated project from the same
seed, and the AOT and JS rows are one build each. `cheby check` is timed from the seed too, on
the JIT row, and reported as front-end time.
