# Xampl status

<!-- docs/STATUS.md: what Xampl can do today, measured numbers, and the ordered list of what needs to be done. -->

Version **0.0.2** (pre-alpha) · Windows x64 · updated 2026-12-30

## Today

| Part | State |
|---|---|
| Language core (let, fn, if/while/for, recursion, types optional) | ✅ done |
| Built-in math beyond sqrt/epsilon (exp, ln, pow, trig, tanh, sigmoid) | ✅ done |
| Tensors (element-wise math, softmax, KL, stats, randn) | ✅ interpreter |
| Quantization formats q8_0, q4_0, nf4, int3, int2, bf16 | ✅ interpreter |
| Tests in the language (`test`, `assert`, `xampl test`) | ✅ done |
| Native compiler, own x86-64 machine code and .exe writer, no C compiler | ✅ numbers/text/functions/loops/tests |
| Functions that remember (automatic exact caching) | ✅ done, proven bit-identical |
| Standard library written in Xampl (`std/nn`, `std/quality`) | 🟡 started |
| `xampl check`: every mistake at once, fixed error codes, did-you-mean hints | ✅ done |
| `--json` for check, run and test | ✅ done |
| `xampl guide` (language card inside the binary) | ✅ done |
| Imports (`use "std/nn"`) | ✅ done |
| Lists of any value, maps, text functions | ❌ |
| Recall Store (code as memory) | ❌ designed in `docs/SPEC.md` |
| GPU | ❌ |
| Self-hosting | ❌ |

### Measured

| | |
|---|---|
| `xampl.exe` size | 623 KB, no dependencies |
| Native program size | 3-6 KB, imports only `msvcrt.dll` (part of Windows) |
| `fib(38)` Python 3.13 | 4457 ms |
| `fib(38)` Xampl native, plain machine code | 569 ms |
| `fib(38)` Xampl native, functions that remember | 8-11 ms |
| Tests | 22 passing, every file also passes `xampl check` (`bash tools/test.sh`) |
| Code | about 3,200 lines (boot engine + std + tests + examples) |

## What needs to be done

Ordered by impact on Xampl's two goals: an AI can write it reliably, and AI models run fast in it.

### 1. Usable by AI agents
- [x] `xampl check FILE`: every error without running, several at once, with did-you-mean hints.
- [x] `--json` output for check, run and test, with stable error codes (`X0200 unknown name`).
- [x] `xampl guide`: print the language card (`AGENTS.md`) from the binary itself.
- [x] Imports (`use "std/nn"`) so `std/` works from any file.
- [ ] Column numbers in errors; deeper type checking in `check` (types of expressions, not only literals).
- [ ] Lists of any value, maps, text functions (split, find, slice).
- [ ] Interpreter uses the same math library as native, so both give identical last digits.

### 2. Fast for AI models
- [ ] Native tensors: flat arrays, SIMD (AVX2, 4 floats per instruction), all CPU cores.
- [ ] Native quantization and dequantization kernels, matmul on 4-bit data without unpacking.
- [ ] GGUF reader: load real model weights (`load("model.gguf")`).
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
- Native builds: no tensors, `nil` or nested functions yet; deep recursion has no depth guard.
- Strings made at run time in native builds are never freed (fine for short programs).
- Interpreter: sin/cos/exp may differ from native in the last 1-2 digits.
- No license chosen yet.
