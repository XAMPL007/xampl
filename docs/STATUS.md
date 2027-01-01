# Xampl status

<!-- docs/STATUS.md: what Xampl can do today, measured numbers, and the ordered list of what needs to be done. -->

Version **0.0.3** (pre-alpha) · Windows x64 · updated 2026-12-30

## Today

| Part | State |
|---|---|
| Language core in Xampl's own short words (`:=` `<-` `mem` `^` `on/or/el` `rep` `pro/ok` `rem` `say`, see `docs/WORDS.md`) | ✅ done |
| Built-in math beyond sqrt/epsilon (exp, ln, pow, trig, tanh, sigmoid) | ✅ done |
| Tensors (element-wise math, softmax, KL, stats, randn) | ✅ interpreter |
| Quantization formats q8_0, q4_0, nf4, int3, int2, bf16 | ✅ interpreter |
| Proofs in the language (`pro`, `ok`, `xampl test`) | ✅ done |
| Native compiler, own x86-64 machine code and .exe writer, no C compiler | ✅ numbers/text/functions/loops/tests |
| Functions that remember (automatic exact caching) | ✅ done, proven bit-identical |
| Standard library written in Xampl (`std/nn`, `std/quality`, `std/kavach`) | 🟡 started |
| `xampl check`: every mistake at once, fixed error codes, did-you-mean hints | ✅ done |
| Fast reader: flat u32 columns, all CPU cores, 13.5M lines/s (`xampl speed`) | ✅ done |
| Edit cache: re-check only the units that changed (25 ms for an edit in 1M lines, 16 ms unchanged) | ✅ done |
| `u256` exact 256-bit numbers: wrap-around math, exact / %, bit tools, `pnext`, `mulmod`/`powmod` | ✅ interpreter (1.6M `pnext` steps/s); native next |
| `--json` for check, run and test | ✅ done |
| `xampl guide` (language card inside the binary) | ✅ done |
| Imports (`rem "std/nn"`) | ✅ done |
| Vedic ideas (docs/VAIDIK.md): `kot` four-valued truth, Nikhilam powmod (41x), Kuṭṭaka `gcd inv kut`, Piṅgala `ncr pat idx` | ✅ done |
| Sūtra rules: memory cases (specific wins, later wins among equals), `sut` blocks, values by role, `in` | ✅ done (interpreter) |
| Foundation: `docs/core.lore` (the rules, each with a running proof), `conformance/` (21 files, err/out/stop/native expectations), `tools/fuzz.py` (random programs: interpreter vs native; damaged files: the reader never crashes), `tools/gate.sh` (speed gate) | ✅ done |
| `.lore` documents, `.xa` and `.halo` file names | ✅ done |
| Native text memory: counted (16-byte header, literals never freed), freed at 0: 2M text values 142 MB → 4 MB; memory checked by the gate | ✅ done |
| `.rite` scripts and system words; lists of any value; text words; every repo tool is a `.rite` (test suite 8.8 s → 0.9 s) | ✅ done |
| Grip (f = μN): `--grip` friction table per junction; checks/runs/tests inside scripts (`xcheck xrun xtest`); test suite 0.9 s → 0.5 s; missing-file checker crash fixed | ✅ done |
| Quantization: fitted scales (`nf4+` ...) and `rasa`, mixed formats per block to a bit budget with importance weights (27% less error than nf4 at 4.5 bits) | ✅ done |
| `t[i] <- v` in place (nested), `kosh` stores and records (`{x: 1}`, `p.x`, `keys has drop`) | ✅ done |
| Faults: `bach { } or e { }` catches errors (code, line, msg), `dosh(msg)` raises one | ✅ done |
| Network words (`serve link wait send recv shut port`), `json`/`unjson`, `std/web` HTTP in Xampl, `mudra`, `\r` escapes; edit cache stamped per engine build | ✅ done |
| Foundation next: red-green query engine, one middle form (XIR), memory model, types | ❌ next |
| Vedic ideas next: five-member proofs, pramāṇa tags, limited types, krama cache hashes | ❌ later |
| Lists of any value, maps, text functions | ❌ |
| Recall Store (code as memory) | ❌ designed in `docs/vision.lore` |
| GPU | ❌ |
| Self-hosting | ❌ |

### Measured

| | |
|---|---|
| `xampl.exe` size | 982 KB, no dependencies |
| Native program size | 3-6 KB, imports only `msvcrt.dll` (part of Windows) |
| `fib(38)` Python 3.13 | 4457 ms |
| `fib(38)` Xampl native, plain machine code | 569 ms |
| `fib(38)` Xampl native, functions that remember | 8-11 ms |
| Reading + checking 1M lines (20 MB) | 3.3M lines/s one core, 13M lines/s 16 threads (77 ms) |
| `xampl check` 1M lines with the edit cache | 16 ms unchanged, 25 ms after editing one `mem` |
| Tests | 53 proofs + 25 conformance files, every file also passes `xampl check` (`bin/xampl tools/test.rite`) |
| Code | about 4,500 lines (boot engine + std + tests + examples) |

## What needs to be done

Ordered by impact on Xampl's two goals: an AI can write it reliably, and AI models run fast in it.

### 1. Usable by AI agents
- [x] `xampl check FILE`: every error without running, several at once, with did-you-mean hints.
- [x] `--json` output for check, run and test, with stable error codes (`X0200 unknown name`).
- [x] `xampl guide`: print the language card (`AGENTS.md`) from the binary itself.
- [x] Imports (`rem "std/nn"`) so `std/` works from any file.
- [x] Own short words, documented in `docs/WORDS.md`.
- [x] Reading at millions of lines per second, on every core.
- [x] Edit cache: each unit's check result kept by content hash; a one-line edit re-checks one unit.
- [ ] Column numbers in errors; deeper type checking in `check` (types of expressions, not only literals).
- [x] Lists of any value, koshes and text words in the interpreter.
- [x] Native lists (E6, part 1): one kind of value per list, nested lists, copy on change, in-place push (2M pushes in 0.37 s), no leaks.
- [x] Native text words (E6, part 2): `split lines trim find starts ends glue` written in Xampl (`std/kut.xa`) on `ank` and `cut`; memories copied per argument types; in-place `s <- s + x` (100k-word glue+split: 24 s → 0.31 s).
- [ ] Native koshes, `val sort low json`, mixed lists.
- [ ] Interpreter uses the same math library as native, so both give identical last digits.

### 2. Fast for AI models
- [ ] Native tensors: flat arrays, SIMD (AVX2, 4 floats per instruction), all CPU cores.
- [ ] Native quantization and dequantization kernels, matmul on 4-bit data without unpacking.
- [ ] GGUF reader: load real model weights (`load("model.gguf")`).
- [x] `u256` type in the interpreter: four 64-bit words, add/mul/mod/bit ops, `pnext`, `mulmod`/`powmod`.
- [ ] `u256` in native builds: emit ADC/MUL/BSF directly, for ~100x faster permutation loops.
- [ ] Faster plain code: values in registers, compare fused with the branch, inlining.
- [ ] GPU: write CUDA kernels (PTX) directly, the same way the CPU path writes x86-64.
- [ ] Sub-expert "manager" for MoE models, if the per-word activation test shows enough idle neurons.

### 3. Code as memory
- [ ] Recall Store: append-only memory log, recall by intent, strength counters, no SQLite.
- [ ] Vivid tier: hot functions compiled natively by themselves, compiled code cached by content hash.
- [ ] Git link: every remembered function keeps its history.

### 4. Grow up
- [ ] Self-hosting: the lexer, parser and compiler rewritten in Xampl; `boot/` becomes history.
- [ ] Linux and macOS (ELF and Mach-O writers).
- [ ] License, CI, release automation.

## Known limits
- Native builds: no tensor math, koshes, `nil` or nested functions yet; deep recursion has no depth guard.
- Native builds free text and lists when their last owner lets go (owner counts).
- Interpreter: `xs <- push(xs, v)` in a long loop is slow (each push copies the list: 80,000 pushes take ~7 s). Native builds do not have this.
- Interpreter: sin/cos/exp may differ from native in the last 1-2 digits.
- No license chosen yet.
