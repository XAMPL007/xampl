<div align="center">

<img src="docs/xampl-logo.png" width="120" alt="Xampl logo">

# Xampl

**Code that remembers.**

A small, fast language with its own words: exact big numbers, model compression and proofs built in,<br>
native `.exe` with no C compiler.

![version](https://img.shields.io/badge/version-0.0.3-7c3aed)
![stage](https://img.shields.io/badge/stage-pre--alpha-orange)
![tests](https://img.shields.io/badge/conformance-161%2F161-16a34a)
![fuzz](https://img.shields.io/badge/fuzz-0%20crashes-16a34a)
![platform](https://img.shields.io/badge/platform-Windows%20x64-0ea5e9)

[Words](docs/WORDS.md) · [Core rules](docs/core.lore) · [Scripts](docs/rite.lore) · [Status](docs/STATUS.md) · [For AI agents](AGENTS.md) · [Vision](docs/vision.lore)

</div>

```xampl
mem fib(0) -> num { ^ 0 }
mem fib(1) -> num { ^ 1 }
mem fib(n: num) -> num { ^ fib(n - 1) + fib(n - 2) }   # pure cases: remembered on their own

say(fib(90))                                           # at once, run and native

pro "fib grows" { ok fib(20) > fib(19) }               # proofs live beside the code
```

`mem` function · `:=` keep · `<-` change · `^` give back · `on/or/el` choose · `rep` repeat · `pro`/`ok` prove · `bach`/`dosh` catch/raise · `rem` bring in · `say` print. All words: [WORDS.md](docs/WORDS.md).

## ⚡ Numbers

| | |
|---|---|
| Read + check, all cores | **13.5M lines/s**; one edited function re-checked in ~50 ms |
| `fib(38)` native, no remembering | **34 ms** with Pingala's ladder, 123 ms call by call (clang C -O2: 107 ms) |
| `fib(32)` in the interpreter | **131 ms** (Python 3.13: 243 ms) |
| SHA-256 of 1 MB, native, written in Xampl | **0.13 s** |
| `xampl run` | native code run inside its own process (no second program start), kept per source |
| Hopper (`xampl hop`) | a job in **0.9 ms** on a live local connection; private heap per job, memory flat over 9000 jobs |
| Native `.exe` | a few KB, no C compiler, no linker, ASLR + NX, source fingerprint stamped |
| `rasa` vs nf4 at 4.5 bits | **27% less error** |

Against others, compute only (each one's empty-program start taken off; Xampl by the hopper,
its 0.9 ms a job left in). ms, one Windows x64 PC, lower is better; Xampl does not win them all yet:

| | fib | loop | sieve | str | matmul | tree | hash | mandel |
|---|---|---|---|---|---|---|---|---|
| **Xampl** | **1.0**\* | **25** | **32** | **3.0** | **4.9** | 44 | **68** | 17 |
| LuaJIT 2.1 | 10.2 | 30 | 70 | 6.7 | 6.4 | 51 | 72 | **13** |
| Node | 17 | 35 | 105 | 42 | 12.5 | **33** | 136 | 20 |

\* `fib(32)`: the native build works the two-call recursion as Pingala's ladder, not call by call.

## ✨ Inside

| | |
|---|---|
| 🔢 **Exact math** | `u256`, `mulmod` `powmod` (Nikhilam), `gcd` `inv` `ncr`; 32-bit words for hashing |
| 🗂️ **Kosh** | stores and records in one: `p := {x: 1}`, `p.x <- 2`, `db[0]["n"] <- 5` in place |
| 📜 **Rules like sūtras** | memory cases (most specific wins), guards, `sut`, roles, four-valued `kot` |
| 🗜️ **Compression** | `dvi tri chatur sama ashta ardha` (int2 int3 nf4 q4_0 q8_0 bf16), `rasa` mixed formats |
| 🛡️ **Kavach** | hostile-input limits, `guard` for system words, secret texts hidden, constant-time `tulya`, `tests/attack.rite` in the speed gate |
| 🔐 **Crypto in Xampl** | `std/sha256`, `std/shamir` (k-of-n secret split), OS-secure `guptbytes` |
| 🤖 **AI-ready** | `check --json` lists every mistake with line + column, `xampl fix` gives ready edits, `xampl guide`, Sanket dense form |
| 🧰 **Tools** | `fmt`, `rasa` (REPL), `lsp`, `test`, `fuzz`, `sweep`, speed `gate` |

## 🔁 Compatibility

| | |
|---|---|
| Platform | Windows x64 (native `.exe`); the interpreter runs the same programs |
| Run vs native | same output, same stop code, line and column, checked on every commit (conformance, fuzz, sweep of 189 programs) |
| Not native yet (run falls back to the interpreter) | `quant`/`rasa`, `--krama`, a `kot` inside a list or kosh (`u256`, `mm` and plain `kot` are native) |
| Files | `.xa` `.xampl` code · `.halo` proofs · `.lore` docs that run · `.rite` scripts (the only files that may touch files or run programs) |
| Data | `json`/`unjson`, CSV (`std/csv`), dates (`std/date`), paths, own patterns (`std/rupa`) |

## 🚀 Start

Download `xampl.exe` from [Releases](https://github.com/XAMPL007/xampl/releases): no install.

```bash
xampl run hello.xa           # run (native when it can)
xampl test file.xa           # run the proofs
xampl check file.xa --json   # every mistake, nothing runs
xampl build fib.xa           # -> fib.exe
xampl tools/test.rite        # every test in the repo
```

<details>
<summary><b>Build from source</b></summary>

The boot engine is written in [Blood](https://github.com/anomalyco/blood). In `boot/` (Blood on PATH; on Windows `BLOOD_CC` = clang.exe):

```bash
blood build xampl.main -o ../bin/xampl.exe --release --opt 3
bin/xampl tools/build.rite          # then: check, test, build, swap in
bin/xampl tools/conform.rite        # conformance, interpreter vs native
bin/xampl tools/fuzz.rite diff 600  # random programs must agree
bin/xampl tools/gate.rite --ab      # speed gate, side by side
```
Layout: `boot/` engine (to be replaced by Xampl) · `std/` library in Xampl · `tools/` scripts · `tests/` · `conformance/` · `docs/`.
</details>

<details>
<summary><b>The story</b></summary>

It started with **Cking**, a small voice assistant on one home PC with a 10 GB graphics card and no cloud.
Fitting a bigger brain meant cutting models to 4 bits, pushing experts to RAM, measuring every idea on real
weights. The tools came from different worlds and code sat in flat files that remember nothing.
**Xampl grew out of that**: code recalled by meaning, with the math built in. The plan: [vision.lore](docs/vision.lore).
</details>

## 🧭 Status

- [x] Language, proofs, native `.exe`, conformance, fuzzing, speed gate
- [x] Std library in Xampl: files, paths, CSV, dates, patterns, web, SHA-256, Shamir
- [x] Tooling: `fmt`, `rasa`, `lsp`, `fix`, Sanket; Kavach S1–S9 first pass
- [ ] Native for every value (`quant` and boxed `kot` left; `u256`, `kot`, matrices done)
- [ ] Flat number lists at C speed · faster kosh lookups · nil tests proved away
- [ ] Self-hosting: Xampl written in Xampl, each piece swapped in only when faster
- [ ] Studio, `xampl mind`, Recall Store

Details: [STATUS.md](docs/STATUS.md).

## 🙏 Credits

[Blood](https://github.com/anomalyco/blood) by Anomaly (MIT): the boot engine's language ·
[ggml / llama.cpp](https://github.com/ggml-org/llama.cpp) (MIT): q8_0 and q4_0 formats ·
QLoRA (Dettmers et al., 2023): NF4 levels · [Soup](https://trysoup.dev) (Apache-2.0): quantization ideas. License: not chosen yet.
