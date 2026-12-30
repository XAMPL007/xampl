<div align="center">

# Xampl

**Code that remembers.**

A programming language where code is kept the way a mind keeps memories:
recalled by what you mean, sharpened every time it is used, and turned into fast native loops once it matters.
Math and model compression are part of the language, not libraries bolted on.

`v0.0.2` · pre-alpha · files end in `.xampl`

</div>

---

## The story

It started with a slime.

A small green blob that lives on a desktop: a local voice assistant called **Cking**, built to run on one ordinary
home PC with one 10 GB graphics card and no cloud. The blob could talk, watch the screen, open apps and remember
what it was told. But its brain was small, and small brains say small things.

So we went looking for a bigger one.

We found a 30-billion-parameter model built from **128 experts per layer**. For every word it reads, a router
wakes up just 8 of them. Most of the brain sleeps at any moment. That model weighs 61 GB, six times the size of
the card it had to live on.

We tried everything the old way offered. Cut it to 4 bits: 17 GB, still too big. Push the sleeping experts out to
system RAM: it ran, but it limped. Count which experts Cking's own conversations actually woke up: more than a
quarter of them almost never fired. Prune those and the model got smaller, but also a little worse at everything
else.

Then we had an idea we liked a lot. *What if the experts are mostly the same?* What if all 128 were one expert
with 128 shadows, a shared base plus small differences? Store the base once, store the shadows cheaply, and a
giant model folds into a small one without losing anything.

We wrote the probe and ran it on the real weights.

**The idea was wrong.** The similarity between any two experts was 0.000. The shared base held 0.8% of the
energy. Every expert is its own mind. Lossless packing hit a hard floor near 10.6 bits per weight, and no clever
trick gets under a floor you have measured.

That failure taught us more than any success so far. Every tool we had used came from a different world with its
own language and its own assumptions: the compiler, the quantizer, the database, the training scripts, all glued
together by hand. The math we needed (`exp`, `ln`, `pow`, `tanh`) was not even in the systems language we had
picked. Every experiment meant rebuilding the same plumbing. And code itself, the thing we write all day, sat in
flat text files that remember nothing about how they were used, what failed, or why.

Human memory doesn't work like that. You don't remember a whole thing at once. You recall a *feeling* of it, then
an outline, then the details come back, sharper each time you use them. What you use every day becomes reflex.
What you never touch fades, but doesn't vanish.

**Xampl is the language that grew out of that.** It rests on three ideas:

1. **Code is memory.** You recall a function by what it *means*, not by where it sits on disk. A memory comes back
   in layers: meaning, then signature, then code, then its tests and history. Every use makes it stronger.
2. **Memories get vivid.** Code starts *faint* (interpreted), becomes *clear* when it is used, and turns *vivid*
   when it is hot: compiled to native loops, and later to the GPU. Nobody has to decide what to optimize; the
   language notices.
3. **The math is built in.** Exponentials, logarithms, trigonometry, tensors, softmax, KL divergence and the
   quantization formats that shrink models (`q8_0`, `q4_0`, `nf4`, `int3`, `int2`) are words of the language
   itself, and every claim is proved by `pro` blocks that live next to the code.

It is early. The very first run of Xampl proved one of our own assumptions wrong: at the same 4.5 bits, the plain
`q4_0` format beat the fancier `nf4` on normal weights. The test failed, we corrected the test, and the measurement
stayed. That is the whole point.

---

## A taste

```xampl
# how much does each format lose?
w := randn(4096, 7) * 0.02

#: print the bits and the error of one format
mem report(name: str) {
    q := quant(w, name)
    say(name, "bits", bits(q), "error", mse(w, q))
}

report("q8_0")
report("q4_0")
report("int2")

pro "more bits, less error" {
    ok mse(w, quant(w, "q8_0")) < mse(w, quant(w, "int3"))
}
```

Xampl has its own short words: `mem` (a memory, i.e. a function), `:=` keep, `<-` change, `^` give back,
`on / or / el` to choose, `rep` to repeat, `pro` + `ok` to prove, `rem` to bring in a file, `say` to print.
Each one is explained in [docs/WORDS.md](docs/WORDS.md).

Output of `examples/quant.xampl` on the same idea:

```
q8_0  bits 8.5  SNR(dB) 45.4
q4_0  bits 4.5  SNR(dB) 21.3
nf4   bits 4.5  SNR(dB) 20.6
int3  bits 3.5  SNR(dB) 14.2
int2  bits 2.5  SNR(dB) 6.8
```

```xampl
mem fact(n: num) -> num {
    on n <= 1 { ^ 1 }
    ^ n * fact(n - 1)
}
say("fact(10) =", fact(10), " e =", exp(1), " ln 10 =", ln(10))
```

## Fast to read: millions of lines per second

`xampl check` reads, parses and checks code on every CPU core at once. A big file is cut at
top-level lines, each core reads its piece into flat number columns (no per-node allocation), and
the name tables are joined in parallel. Measured with `xampl speed` on a 1,000,000-line file
(20 MB), Ryzen 7 5700X:

| Reader | lines per second |
|---|---|
| first Xampl reader | 0.2 million |
| new reader, one core | 3.6 million |
| new reader, all 16 threads | **13.5 million** (1M lines in 74 ms) |

Errors are the same either way: if a cut lands somewhere awkward, the file is read again on one
core.

**Edit cache.** After the first check, Xampl remembers every top-level unit (a `mem` with its body,
a kept value, a `rem`) by a hash of its text. The next check re-reads only the units that changed and
reuses everything else, patching its cache files in place. If an edit changes what other code
depends on (a `mem` name or its number of values, a kept name, a module), it reads everything again.
Same 1M-line file:

| `xampl check` after... | time |
|---|---|
| no change | 16 ms |
| editing one `mem` body | 25 ms |
| the first check (full read + saving the cache) | 145 ms |

## Native: Xampl writes its own .exe

```bash
bin/xampl build fib.xampl            # -> fib.exe, a 3-6 KB native Windows program
bin/xampl build --test file.xampl    # native build that runs the pro blocks
```

No C compiler, no LLVM, no linker. Xampl turns the program into x86-64 machine code and writes
the Windows executable itself (`boot/native.blood`, `boot/x64.blood`). Types are worked out
automatically, so numbers stay raw 64-bit floats in registers.

**Functions that remember.** A pure memory (no printing, no top-level values) that calls itself more
than once gets an automatic cache keyed by the exact bits of its arguments. Same inputs, same
output, so answers are bit-for-bit identical (checked: cache on vs off), while repeated work is
skipped.

| `fib(38)`, whole program incl. start-up | time |
|---|---|
| Python 3.13 | 4457 ms |
| Xampl native, plain machine code | 569 ms |
| Xampl native, functions that remember | **8-11 ms** |

---

## Getting started

**Download:** the Windows zip on the [Releases](https://github.com/XAMPL007/xampl/releases) page (`bin/xampl.exe`, no install, no dependencies).

**Build from source:**

Xampl currently runs on its boot engine, which is written in [Blood](https://github.com/anomalyco/blood).

```bash
# first build only (needs Blood on PATH, and on Windows BLOOD_CC set to clang.exe), in boot/:
#   blood build xampl.main -o ../bin/xampl.exe --release --opt 3
bin/xampl tools/build.rite          # every later build: guide, check, test, build, swap in
bin/xampl run examples/hello.xampl  # run a program
bin/xampl test std/nn.xampl         # run a file's proofs
bin/xampl speed big.xampl           # lines per second, one core and all cores
bin/xampl check examples/modules.xampl --json   # every mistake at once, as JSON
bin/xampl guide                     # the whole language on one page
bin/xampl tools/test.rite           # every test, the docs proofs and the conformance suite
bin/xampl tools/conform.rite        # the conformance suite alone (interpreter vs native too)
bin/xampl tools/fuzz.rite diff 300  # random programs: interpreter and native must agree
bin/xampl tools/fuzz.rite read 800  # damaged files: the checker must never crash
bin/xampl tools/gate.rite           # speed and memory gate: fails if anything got slower
bin/xampl --grip tools/test.rite    # friction at every junction barrier (f = μN), costliest first
```

---

## Project layout

```
xampl/
├── README.md            you are here
├── AGENTS.md            the whole language on one page, for AI coding agents
├── docs/
│   ├── core.lore        the core rules of Xampl, each with a proof that runs (core.md is its copy)
│   ├── lore.lore        .lore, Xampl's own document files
│   ├── rite.lore        .rite, Xampl's own script files, and the text, list and system words
│   ├── WORDS.md         the word library: every word, its meaning and why
│   ├── VAIDIK.md        ideas from Vedic logic and mathematics, and their sources
│   ├── vision.lore      the first idea: code as memory, the Recall Store (not built yet)
│   └── STATUS.md        what works, measured numbers, what needs to be done
├── examples/            small programs that show the language
│   ├── hello.xampl      a first tour: memories, recursion, math, loops, proofs
│   ├── area.xampl       the whole-file example from WORDS.md
│   ├── modules.xampl    using the standard library with `rem`
│   └── quant.xampl      every quantization format compared on the same weights
├── std/                 the standard library, written in Xampl itself
│   ├── nn.xampl         relu, gelu, silu, cosine, rms
│   └── quality.xampl    snr_db, effective_bits, wasted_bits
├── tests/
│   ├── lang.xampl       proofs for every language feature
│   ├── u256.xampl       proofs for u256 (checked against Python)
│   ├── vaidik.xampl     proofs for kot, Nikhilam, Kuṭṭaka, Piṅgala
│   └── rules.xampl      proofs for memory cases, sut, roles and in
├── conformance/         the tests every Xampl implementation must pass (*.halo, README.lore)
├── tools/
│   ├── build.rite       builds bin/xampl from boot/ (writes the guide, checks, tests, swaps in)
│   ├── test.rite        runs every test in the repo, all at once
│   ├── conform.rite     runs conformance/ (check errors, output, stops, native = run)
│   ├── fuzz.rite        random programs and damaged files
│   ├── gate.rite        the speed and memory gate (gate.base holds the numbers to beat)
│   ├── peakmem.ps1      peak memory of a program (used by gate.rite until cmd reports it)
│   └── dist.rite        packages the release zip
├── boot/                the bootstrap engine (Blood), to be replaced by Xampl itself
│   ├── README.md        what each boot file does
│   ├── package.blood    Blood package manifest
│   ├── main.blood       command line: run, test, check, build, speed, guide
│   ├── lang.blood       errors with fixed codes, the run tree, JSON helpers
│   ├── front.blood      fast lexer + parser for the short words (flat u32 columns)
│   ├── par.blood        reads big files on every core at once
│   ├── units.blood      a file as units with hashes, reading-order keys
│   ├── cache.blood      the edit cache: re-check only what changed
│   ├── interp.blood     interpreter
│   ├── builtins.blood   built-in functions
│   ├── xmath.blood      exp, ln, pow, sin, cos, tanh, floor, round
│   ├── fload.blood      loads a program and its `rem` modules
│   ├── fcheck.blood     `xampl check`: every mistake without running, in parallel
│   ├── guide.blood      AGENTS.md embedded for `xampl guide` (generated)
│   ├── native.blood     native compiler: tree -> x86-64, types, functions that remember
│   ├── x64.blood        own assembler and Windows .exe writer
│   ├── u256.blood       exact 256-bit numbers: math, bit tools, pnext, Nikhilam, Kuṭṭaka, Piṅgala
│   ├── kot.blood        four-valued truth: true, false, both, none
│   ├── lore.blood       .lore documents: one-pass reader, code blocks run as Xampl
│   ├── rite.blood       text and list words; system words for .rite scripts
│   └── quant.blood      quantization formats
└── bin/                 build output (not in git)
```

Every file starts with a header saying what it is and how it fits.

---

## What works today (v0)

| Area | Status |
|---|---|
| Numbers, text, booleans, `nil`, tensors | ✅ |
| `:=` keep, `<-` change, `mem`, `^`, recursion, optional types (`n: num`) | ✅ |
| `on / or / el`, `rep c`, `rep i in a..b` | ✅ |
| Math: `exp ln log2 pow sqrt abs floor round sin cos tanh sigmoid` | ✅ |
| Tensors: arithmetic, `sum mean var std norm dot argmax softmax kl` | ✅ |
| Quantization: `quant(w, fmt)` with `q8_0 q4_0 nf4 int3 int2 bf16`, plus `bits mse maxerr` | ✅ |
| `pro "name" { ok ... }` and `xampl test` | ✅ |
| Error messages with line numbers and fixed codes | ✅ |
| `xampl check`: every mistake at once, did-you-mean hints | ✅ |
| Reading + checking at 13.5 million lines/s (all cores) | ✅ |
| Re-checking only what changed (edit cache): 25 ms for an edit in 1M lines | ✅ |
| `u256` exact 256-bit numbers, `pnext` permutation stepping, `mulmod`/`powmod` | ✅ interpreter, native 🔜 |
| Ideas from Vedic logic and math ([VAIDIK.md](docs/VAIDIK.md)): `kot` true/false/both/none, Nikhilam powmod 41x faster, Kuṭṭaka, Piṅgala; memory cases like Pāṇini's rules, `sut`, roles, `in` | ✅ |
| `--json` output (check, run, test) for tools and AI agents | ✅ |
| Imports: `rem "std/nn"` | ✅ |
| Lists of any value, maps, text functions | 🔜 |
| Recall Store (code as memory) | 🔜 |
| Native compile to .exe, no C compiler (`xampl build`) | ✅ numbers, text, memories, loops, proofs |
| Functions that remember (automatic exact caching) | ✅ |
| Native tensors and quantization | 🔜 |
| Self-hosting | 🔜 |

## Roadmap

1. **v0: it runs.** ✅ Xampl runs on the boot engine with its own short words, 40 proofs pass.
2. **Standard library in Xampl.** Started: `std/nn`, `std/quality`, brought in with `rem`.
3. **Recall Store.** An append-only memory log with an intent index and strength counters: its own storage instead
   of SQLite, linked to git so every memory has a history.
4. **Vivid tier.** Hot functions compiled to native code, then to the GPU.
5. **Self-hosting.** The Xampl lexer, parser and interpreter rewritten in Xampl; `boot/` kept only as history.
6. **Back to the slime.** Compress and run the big brain with Xampl, and give Cking a mind that fits.

---

## Credits

Xampl stands on the shoulders of:

- **[Blood](https://github.com/anomalyco/blood)** by Anomaly (MIT): the boot engine's language, and the
  inspiration for fast feedback loops, capability safety and verification.
- **[ggml / llama.cpp](https://github.com/ggml-org/llama.cpp)** (MIT): the `q8_0` and `q4_0` block formats.
- **QLoRA** (Dettmers et al., 2023): the NormalFloat4 (`nf4`) levels.
- **[Soup](https://trysoup.dev)** (Apache-2.0): ideas from its fine-tuning and quantization workflows.

License: not chosen yet.
