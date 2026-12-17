# Cheby's strengths and weaknesses

_This analysis and the per-benchmark notes are about the Cheby rows of 2026-11-22, measured at commit
`7a586d82` on an Apple M3 with macOS. Cheby was measured there again on 2026-11-24 at commit
`6341ff2b`, after a round of optimization that the analysis below asked for, and on 2026-12-04 at
commit `38922efb`. The AOT row has been a release build since 2026-11-24. The other languages' rows
are from 2026-10-19 on the same machine. Those runs are in
[results/2026-12-04-apple-m3.json](results/2026-12-04-apple-m3.json) and the files next to it._

_The tables in the [README](README.md#results) and [RESULTS.md](RESULTS.md) are newer, and from
another machine: an Intel Linux box. Times and ratios from the two machines do not compare. Where
this analysis and the tables differ, the tables are right._

**What changed by 2026-11-24.** Against Rust, Cheby's executables now take 3.84× on the CPU group,
7.15× on the data group and 4.85× on both together, where the analysis below quotes 9.68×, 13.1× and
10.8×. That puts Cheby ahead of Clojure (5.13×) and Koka (5.70×) on CPU and data together, where it
was level with the BEAM languages. `cheby run`, still the debug profile, stands at 4.31×, 7.86× and
5.40×. Median run times:

| Benchmark        | AOT, 11-22 | AOT, 11-24 | `cheby run`, 11-22 | `cheby run`, 11-24 |
| ---------------- | ---------: | ---------: | -----------------: | -----------------: |
| `binary_trees`   |     1.06 s |     875 ms |             1.04 s |             894 ms |
| `nbody`          |    27.24 s |    12.70 s |            28.20 s |            13.74 s |
| `spectral_norm`  |    21.48 s |     5.23 s |            21.55 s |             5.65 s |
| `mandelbrot`     |     1.67 s |     958 ms |             1.67 s |             964 ms |
| `fannkuch_redux` |     3.74 s |     680 ms |             3.56 s |             1.01 s |
| `word_freq`      |     2.07 s |     1.65 s |             2.13 s |             1.80 s |
| `json_roundtrip` |     3.76 s |     2.66 s |             3.87 s |             2.70 s |
| `lru_cache`      |    25.75 s |     7.41 s |            26.48 s |             8.94 s |
| `ping_pong`      |      57 ms |      56 ms |              64 ms |              61 ms |
| `spawn_many`     |      76 ms |      52 ms |              84 ms |              60 ms |
| `prime_sieve`    |      19 ms |      20 ms |              26 ms |              26 ms |

Most of the costs that the weaknesses below name are gone or smaller: the `Some` of every
`list::get`, the boxed result of `float::from_int`, the list pattern step that called the runtime,
the full call per loop iteration, the sorted tree inside `ordered_map`, and the module constant that
doubled a cold build. `json_roundtrip`'s parser no longer calls the runtime for each byte it reads;
the tree of values it builds and the field lookup over it remain. `docs/perf/optimization-log.md` in
the Cheby repository lists each change with its measurement, and what is still open.

**What changed by 2026-12-04.** Two changes in Cheby show in the tables. `string::split` followed
by `list::fold` is now a loop over byte positions that builds no list (D-2147). `word_freq`'s
executable takes 1.30 s instead of 1.65 s and peaks at 182 MiB instead of 229 MiB. The allocator
changes of D-2143 to D-2145 lower `binary_trees`' peak from 57.9 MiB to 28.2 MiB, close to its
25 MB of live data, and `json_roundtrip`'s from 205 MiB to 184 MiB. Against Rust, the executables
now take 3.83× on CPU, 6.65× on data and 4.71× on both; `cheby run` takes 4.28×, 7.33× and 5.24×.
Three rows got slower by more than their spread: `spawn_many` from 52 ms to 57 ms, `nbody` from
12.70 s to 13.08 s and `hello_world` from 1.3 ms to 1.7 ms. Their cause is not known yet.

On run time, Cheby's executables are 9.68× slower than Rust on the CPU group (5 benchmarks), 13.1×
on the data group (3) and 10.8× on both together (8). These are the Summary's geometric means.
`cheby run` is within a few percent of them (9.62×, 13.5× and 10.9×), because it loads the same
compiled code. On CPU, Gleam (10.1×), Ruby (17.0×) and Python (38.2×) are slower. On data, Cheby is
level with Clojure (13.0×) and ahead of Koka (17.8×), Elixir (18.7×), Erlang (19.9×) and Gleam
(27.6×). The per-benchmark notes trace most of the gap to the current compiler, runtime and standard
library, and a smaller part to the language's design.

The October JIT stood at 14.5×, 39.5× and 21.1×. Four benchmarks moved most: `json_roundtrip` from
49.1 s to 3.76 s, `spectral_norm` from 52.6 s to 21.5 s, `nbody` from 44.0 s to 27.2 s and
`word_freq` from 3.58 s to 2.07 s.

On the concurrency group, Cheby's executables need 0.07× the time of Rust's standard row, which uses
OS threads. Go (0.05×) and the Rust tokio variant (0.06×) are ahead. Against tokio alone, Cheby
needs 1.18× the time: 1.11× on `ping_pong`, 2.62× on `spawn_many` and 0.56× on `prime_sieve`.

`cheby build` takes 0.34× the time of Rust's cold build over 12 benchmarks. Only TypeScript (0.18×)
is lower. The build is unoptimised and starts with the standard library already compiled.

Strengths:

- **Cheap fibers and channels.** `ping_pong` runs in 57 ms, second of the 23 comparable rows. Only
  the rust-tokio variant (51 ms) is faster. Go takes 63 ms and Rust's OS threads 677 ms. A handoff
  stays on one worker thread and never enters the kernel: the whole run spent 1 ms there.
  `prime_sieve` (19 ms) is the fastest row, level with Go within noise. `spawn_many` (76 ms) is
  seventh of 23. M:N fibers are a design choice. The one allocation per message that remains is
  current implementation.
- **Fast builds and a fast start.** `cheby build` compiles `hello_world` in 55 ms and the 200-module
  `compile_large` project in 716 ms, where Rust's clean release build takes 2.29× as long. This
  compares unoptimised code against release builds: Cheby's release profile comes with M6. The
  executable starts in 1.5 ms, like the other AOT languages (1.1 ms to 1.7 ms). `cheby run` prints
  `hello_world` in 6.1 ms, faster than every VM and interpreter: Python takes 18 ms, Java 22 ms and
  the BEAM languages 87 ms to 105 ms.
- **Allocation-heavy code runs near the malloc/free languages.** `binary_trees` takes 1.07× Rust,
  ahead of C++ (1.12 s), Odin (1.26 s) and Swift (1.66 s). There is one heap object per node, freed
  by its count (D-005), and `check` borrows its tree, so the walk touches no counts.
- **Unique values are updated in place.** In `fannkuch_redux`, 137.7 million `list::set` calls
  update in place and 3.27 million copy. In `nbody` every record update reuses its record: 770
  million reuses and no miss. In `lru_cache` and `word_freq` the counters report no copied map
  update. This is Perceus reuse, part of the language's design (D-005, spec §9.3).
- **Low peak memory.** A Cheby executable's floor is 3.5 MB (`hello_world`), inside the 1.6 MB to
  4.2 MB of the other AOT languages. `lru_cache` peaks at 18.2 MB, against about 320 MB for Erlang
  and Elixir and 2.1 GB for Clojure. `word_freq` peaks at 230 MB, against 1.8 GB to 2.8 GB for the
  BEAM rows. `cheby run` adds the compiler and the JIT: its floor is 16.4 MB.

Weaknesses:

- **`List` is the only general sequence type, and list code pays for it.** `fannkuch_redux` is last
  at 24× Rust, `spectral_norm` is 18th of 21 at 27× and `nbody` 18th at 53×. No arrays and no
  mutation are design (D-017, D-039). The rest is current implementation. Every `list::get`
  allocates a `Some`, and every indexed read or write is a runtime call into the tree. Building a
  list with `[x, ..xs]` allocates tree nodes, which costs a third of `spawn_many`'s run. One cost
  has gone since October: a `[x, ..rest]` pattern step was three runtime calls, and is now inline or
  one call (D-1757 to D-1760).
- **Float code pays for the calling convention.** A function returns one uniform word (D-453), so a
  returned `Float` is boxed. `float::from_int` allocates on every call: `spectral_norm` makes 1.21
  billion allocations, one per matrix entry. A local-function loop is several times slower (the
  `mandelbrot` SPEC), so the programs use top-level loops. Even then, `mandelbrot` (2.34× Rust) runs
  a full call per iteration through the function's slot (D-015, D-043). The notes class the boxed
  `from_int` result and the call overhead as current implementation.
- **The runtime's own allocation and free path is heavy.** In `binary_trees`, Koka, also Perceus
  over mimalloc, is 2.67× faster. The profile puts 44% of Cheby's samples in the runtime's
  allocation and free code and 6% in mimalloc. The same code takes 35% to 42% of `nbody`,
  `spectral_norm` and `json_roundtrip`. That is current implementation.
- **Persistent maps cost more work per operation, and std lacks some shortcuts.** `lru_cache` is 39×
  Rust, among the other rows that keep two persistent maps, while Koka is 1.84× faster. With no
  move-to-end, a hit is four hash operations and two tree updates. The tree is Cheby code and takes
  most of the run. It compares keys through a dictionary until specialization, planned for M6
  (D-251). `word_freq` (5.9× Rust) copies most of the text twice when it splits, and calls back into
  a closure for every word. No mutable hash table or linked list is design (D-017). The rest is
  current std and runtime.
- **`std::json` is ten times slower than Rust's library.** `json_roundtrip` is 17th of 21 at 9.7×
  Rust, behind OCaml (Cheby 1.09×) and ahead of Erlang. It was last in October, at 127×: the parser
  now scans bytes where it walked a list of code points. Allocation (35% of samples) and compiled
  Cheby code (33%) share the time that is left. This is the current standard library, not a limit of
  the language.
- **A module constant is slow to compile.** Each constant is evaluated in a JIT module of its own
  and cached on its own (D-977 to D-979), and every use reads it through a slot. In `compile_large`,
  replacing the 200 modules' one-literal constant with the literal cut a cold `cheby build` from 757
  ms to 346 ms.

Caveats:

- Cheby has two rows on the same programs. This section quotes the executable unless it names `cheby
  run`. `cheby run`'s time is a whole process with the program's code already in the cache, so that
  row has no compile time.
- The concurrency group compares task runtimes. Rust's standard row uses OS threads, so the 0.07×
  ratio measures Cheby's fibers against kernel threads. The Rust tokio variant is the closer
  comparison. The Summary never averages run time over all groups for this reason.
- Each row is one session on one machine. Runs over 5 s get 3 timings, which covers Cheby's `nbody`,
  `spectral_norm` and `lru_cache`. Python's `spectral_norm`, over 60 s, was timed once (n=1).
- The profile shares in the notes come from one sampling run of each executable at the bench size.
  The three concurrency runs are too short to sample, so their notes cite Cheby's own longer fiber
  benchmarks.
- Koka's concurrency rows are not comparable and are left out of the means: its `std/async` is
  cooperative, single-threaded and has no dynamic spawn.
- Some rows do different work: the JSON libraries differ, Koka writes its own parser, and the
  `compile_large` rows range from in-memory bytecode to optimised, linked release builds.
