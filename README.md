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
   itself, and every claim is checked by `test` blocks that live next to the code.

It is early. The very first run of Xampl proved one of our own assumptions wrong: at the same 4.5 bits, the plain
`q4_0` format beat the fancier `nf4` on normal weights. The test failed, we corrected the test, and the measurement
stayed. That is the whole point.

---

## A taste

```js
// how much does each format lose?
let w = randn(4096, 7) * 0.02

fn report(name: str) {
    let q = quant(w, name)
    print(name, "bits", bits(q), "error", mse(w, q))
}

report("q8_0")
report("q4_0")
report("int2")

test "more bits, less error" {
    assert mse(w, quant(w, "q8_0")) < mse(w, quant(w, "int3"))
}
```

Output of `examples/quant.xampl` on the same idea:

```
q8_0  bits 8.5  SNR(dB) 45.4
q4_0  bits 4.5  SNR(dB) 21.3
nf4   bits 4.5  SNR(dB) 20.6
int3  bits 3.5  SNR(dB) 14.2
int2  bits 2.5  SNR(dB) 6.8
```

```js
fn fact(n: num) -> num {
    if n <= 1 { return 1 }
    return n * fact(n - 1)
}
print("fact(10) =", fact(10), " e =", exp(1), " ln 10 =", ln(10))
```

## Native: Xampl writes its own .exe

```bash
bin/xampl build fib.xampl            # -> fib.exe, a 3-6 KB native Windows program
bin/xampl build --test file.xampl    # native build that runs the test blocks
```

No C compiler, no LLVM, no linker. Xampl turns the program into x86-64 machine code and writes
the Windows executable itself (`boot/native.blood`, `boot/x64.blood`). Types are worked out
automatically, so numbers stay raw 64-bit floats in registers.

**Functions that remember.** A pure function (no printing, no globals) that calls itself more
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
# needs: Blood on PATH (and clang on Windows, set BLOOD_CC to clang.exe)
bash tools/build.sh                 # builds bin/xampl
bin/xampl run examples/hello.xampl  # run a program
bin/xampl test std/nn.xampl         # run a file's tests
bin/xampl check examples/modules.xampl --json   # every mistake at once, as JSON
bin/xampl guide                     # the whole language on one page
bash tools/test.sh                  # run every test in the repo
```

---

## Project layout

```
xampl/
├── README.md            you are here
├── AGENTS.md            the whole language on one page, for AI coding agents
├── docs/
│   ├── SPEC.md          the language specification (v0 draft)
│   └── STATUS.md        what works, measured numbers, what needs to be done
├── examples/            small programs that show the language
│   ├── hello.xampl      a first tour: functions, recursion, math, loops, tests
│   ├── modules.xampl    using the standard library with `use`
│   └── quant.xampl      every quantization format compared on the same weights
├── std/                 the standard library, written in Xampl itself
│   ├── nn.xampl         relu, gelu, silu, cosine, rms
│   └── quality.xampl    snr_db, effective_bits, wasted_bits
├── tests/
│   └── lang.xampl       tests for every language feature
├── tools/
│   ├── build.sh         builds bin/xampl from boot/
│   ├── test.sh          runs every test in the repo
│   └── dist.sh          packages the release zip
├── boot/                the bootstrap engine (Blood), to be replaced by Xampl itself
│   ├── README.md        what each boot file does
│   ├── package.blood    Blood package manifest
│   ├── main.blood       command line: xampl run | test
│   ├── lang.blood       lexer and parser
│   ├── interp.blood     interpreter
│   ├── builtins.blood   built-in functions
│   ├── xmath.blood      exp, ln, pow, sin, cos, tanh, floor, round
│   ├── load.blood       loads a program and its `use` modules
│   ├── check.blood      `xampl check`: every mistake without running
│   ├── guide.blood      AGENTS.md embedded for `xampl guide` (generated)
│   ├── native.blood     native compiler: tree -> x86-64, types, functions that remember
│   ├── x64.blood        own assembler and Windows .exe writer
│   └── quant.blood      quantization formats
└── bin/                 build output (not in git)
```

Every file starts with a header saying what it is and how it fits.

---

## What works today (v0)

| Area | Status |
|---|---|
| Numbers, text, booleans, `nil`, tensors | ✅ |
| `let`, assignment, `fn`, recursion, optional types (`n: num`) | ✅ |
| `if / else if / else`, `while`, `for i in a..b` | ✅ |
| Math: `exp ln log2 pow sqrt abs floor round sin cos tanh sigmoid` | ✅ |
| Tensors: arithmetic, `sum mean var std norm dot argmax softmax kl` | ✅ |
| Quantization: `quant(w, fmt)` with `q8_0 q4_0 nf4 int3 int2 bf16`, plus `bits mse maxerr` | ✅ |
| `test "name" { assert ... }` and `xampl test` | ✅ |
| Error messages with line numbers and fixed codes | ✅ |
| `xampl check`: every mistake at once, did-you-mean hints | ✅ |
| `--json` output (check, run, test) for tools and AI agents | ✅ |
| Imports: `use "std/nn"` | ✅ |
| Lists of any value, maps, text functions | 🔜 |
| Recall Store (code as memory) | 🔜 |
| Native compile to .exe, no C compiler (`xampl build`) | ✅ numbers, text, functions, loops, tests |
| Functions that remember (automatic exact caching) | ✅ |
| Native tensors and quantization | 🔜 |
| Self-hosting | 🔜 |

## Roadmap

1. **v0: it runs.** ✅ Xampl runs on the boot engine, 21 tests pass.
2. **Standard library in Xampl.** Started: `std/nn`, `std/quality`. Needs imports next.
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
