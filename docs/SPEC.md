# Xampl (`.xampl`) — specification v0 (draft)

Xampl is a small, safe, typed language where **code is memory** and **tensors and quantization are
built in**. It is written in Blood (and so runs as native code), with no outside database or
runtime. Owner's idea; designed for humans and for Cking to write, recall and strengthen code.

## 1. Core ideas

1. **Code as memory.** Functions are not files you must remember. Each is stored in the Recall
   Store by its meaning, signature, code and fingerprint (hash). You recall code by intent.
2. **Recall in layers.** A recall shows the gist first, then deeper layers on request:
   `1 meaning → 2 signature → 3 code → 4 tests + history`.
3. **Vividness tiers.** Each function has a memory strength (how often and how recently it is used).
   | Tier | Strength | Form |
   |---|---|---|
   | faint | rarely used | compact bytes, interpreted on recall |
   | clear | in regular use | parsed tree kept in RAM, interpreted |
   | vivid | hot | compiled to native fast loops (Xampl → Blood → native), later GPU |
   Unused code fades back to faint, but is never lost.
4. **Consolidation.** In quiet time: compile tomorrow's hot paths, merge duplicates, drop unused
   compiled copies, snapshot the memory into git.
5. **Built-in AI math.** Math Blood lacks (exp, ln, pow, trig, tanh, sigmoid, softmax, KL) and
   quantization formulas (Q8_0, Q4_0, NF4, int3, int2) are part of the language.
6. **Safe by default.** Code may not touch files, network, screen or processes unless the caller
   grants that capability. Cking-written code runs with no grants unless the owner allows.
7. **Git link.** Every saved memory records the git commit it came from; checks (tests) must pass
   before a memory is committed; the Recall Store snapshots into git, so history and rollback are free.

## 2. Language (v0)

```xampl
# comments start with #
x: num := 3                    # keep a value; types: num, str, bool, kot, tensor, u256 (optional)
name := "Cking"
w := [0.12, -0.5, 2.0, 0.03]   # number arrays are tensors

#: square of a number          (meaning line, kept with the memory)
mem square(n: num) -> num {
    ^ n * n
}

on x > 2 { say("big") } or x > 1 { say("mid") } el { say("small") }
i := 0
rep i < 3 { i <- i + 1 }
rep k in 0..4 { say(k) }

q := quant(w, "nf4")           # quantize: returns the dequantized tensor, tagged with its format
say(bits(q))                   # bits per weight of q's format
say(mse(w, q))                 # error vs the original

mem fib(0) -> num { ^ 0 }      # cases: the most specific one that fits wins
mem fib(1) -> num { ^ 1 }
mem fib(n: num) -> num { ^ fib(n - 1) + fib(n - 2) }
say(area(h: 3, w: 2))          # values by role

pro "square works" {
    ok square(3) == 9
}
```

- Statements: `:=` keep, `<-` change, `mem` (top level only), `^` give, `on / or / el`, `rep c`,
  `rep x in a..b`, `pro`, `ok`, `rem "module"`, `sut c { mem ... }`, expression statements.
  Newlines separate statements.
- Memory cases: fixed values, ranges and `on` guards; the most specific fitting case wins, the
  later among equals (from Pāṇini's rules; [VAIDIK.md](VAIDIK.md)).
- `=` alone is an error: keeping (`:=`), changing (`<-`) and comparing (`==`) never look alike.
- Operators: `+ - * / %`, comparisons, `&& || !` (also on four-valued `kot`), `in`. `+` joins text. Tensor ⊕ tensor and
  tensor ⊕ number work element-wise.
- Values: number (f64), text, bool, kot (true/false/both/none), u256, tensor (f64 list + format tag), memory, nil.
- Every word, with its meaning and the reason it was chosen: [WORDS.md](WORDS.md).

## 3. Built-in library (v0)

| Group | Functions |
|---|---|
| Output | `say(a, ...)`, `str(x)` |
| Math | `sqrt exp ln log2 pow abs floor round sin cos tanh sigmoid min max` and `EPS PI E` |
| Tensors | `len sum mean var std dot norm softmax argmax randn(n, seed) zeros(n) at(t, i)` |
| Compare | `mse maxerr kl(p, q)` (KL-divergence of two probability tensors) |
| Quantize | `quant(t, fmt)`, `bits(t)`, formats below |

Quantization formats (block-wise, symmetric):

| Format | Block | Bits/weight | Rule | Source |
|---|---|---|---|---|
| `q8_0` | 32 | 8.5 | d = max\|x\|/127, q = round(x/d) | ggml (MIT) |
| `q4_0` | 32 | 4.5 | d = (signed max)/-8, q = clamp(round(x/d)+8, 0, 15), x' = (q-8)·d | ggml (MIT) |
| `nf4` | 64 | 4.5 | absmax scale, nearest of the 16 NormalFloat4 levels | QLoRA paper; used by Soup via bitsandbytes |
| `int3` | 32 | 3.5 | 8 symmetric levels, d = max\|x\|/3.5 | Xampl |
| `int2` | 32 | 2.5 | 4 symmetric levels ±0.5d, ±1.5d, d = max\|x\|/1.5 | Xampl |

## 4. Recall Store (no SQLite; purpose-built in Blood)

| Part | Design |
|---|---|
| Memory log | append-only file of records `{hash, name, meaning, signature, code, tests, commit, time}`; never rewritten |
| Fingerprint index | memory-mapped hash table, 32-byte hash → log offset (`std.MmapTable`) |
| Meaning index | keyword + fuzzy match over name/meaning/signature; embeddings later |
| Strength | use counts and last-use time, kept in RAM, flushed periodically |
| Hot cache | parsed trees and compiled code for clear/vivid memories |
| Safety | self-check on every write; append-only so old memories cannot be damaged |

CLI: `xampl run F`, `xampl test F`, `xampl remember F` (store its functions), `xampl recall "intent" [--deeper N]`.

## 5. Roadmap

- **v0:** lexer, parser, interpreter, math + quant library, tests, `run`/`test`. Then Recall Store v0 + `remember`/`recall`, strength counters, git commit link.
- **v1:** type checker, clear errors, capabilities, vivid tier (compile hot functions via Blood), consolidation pass, VS Code syntax colours.
- **v2:** GPU tensor backend, Cking writes/recalls its own Xampl skills.
- **v3:** packages, language server, formatter.

## Credits
- Implemented in Blood (MIT, Anomaly); ideas only, no Blood code copied.
- Q8_0/Q4_0 formulas from ggml/llama.cpp (MIT). NF4 levels from QLoRA (Dettmers et al., 2023), as used by Soup (Apache-2.0) through bitsandbytes.
