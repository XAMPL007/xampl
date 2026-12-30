<div align="center">

# Xampl

**Code that remembers.**

A small, fast language with its own words: math, exact big numbers and model compression built in,<br>
every claim proved next to the code, native `.exe` with no C compiler.

![version](https://img.shields.io/badge/version-0.0.3-7c3aed)
![stage](https://img.shields.io/badge/stage-pre--alpha-orange)
![read](https://img.shields.io/badge/reads-13.5M%20lines%2Fs-16a34a)
![tests](https://img.shields.io/badge/conformance-34%2F34-16a34a)
![platform](https://img.shields.io/badge/platform-Windows%20x64-0ea5e9)

[Words](docs/WORDS.md) · [Core rules](docs/core.lore) · [Scripts](docs/rite.lore) · [Status](docs/STATUS.md) · [For AI agents](AGENTS.md) · [Vision](docs/vision.lore)

</div>

---

```xampl
#: how much does each format lose?
w := randn(4096, 7) * 0.02

rep f in ["ashta", "chatur", "chatur~", "tri"] {
    say(f, bits(quant(w, f)), "bits  error", mse(w, quant(w, f)))
}
r := rasa(w, 4.5, 1)               # every block picks its own format
say("rasa", bits(r), "bits  error", mse(w, r))

pro "rasa beats chatur at the same size" {
    ok mse(w, r) < mse(w, quant(w, "chatur"))
}
```

`mem` function · `:=` keep · `<-` change · `^` give back · `on/or/el` choose · `rep` repeat · `pro`/`ok` prove · `rem` bring in · `say` print. Every word, and why: [WORDS.md](docs/WORDS.md).

## ⚡ Numbers

| | |
|---|---|
| Read + check 1M lines, all cores | **~75 ms** (13.5M lines/s) |
| Re-check after editing one function | **~50 ms** (edit cache) |
| `fib(38)` native, functions that remember | **8–11 ms** (Python 3.13: 4,457 ms) |
| Native `.exe` size | 3–6 KB, no C compiler, no linker |
| Whole test suite | **0.3 s** |
| `rasa` vs nf4 at 4.5 bits | **27% less error** |

## ✨ What's inside

| | |
|---|---|
| 🧠 **Own words** | short, never borrowed: `mem` `on` `rep` `pro` `sut` `kot`. A lone `=` is an error. |
| 🔢 **Exact math** | `u256` 256-bit numbers, `mulmod` `powmod` (Nikhilam, 41× faster), `gcd` `inv` `ncr` |
| ☯️ **Four-valued truth** | `kot`: true, false, both, none |
| 🗂️ **Kosh** | stores and records in one: `p := {x: 1}`, `p.x <- 2`, `t[i] <- v` in place |
| 📜 **Rules like sūtras** | memory cases where the most specific wins, `sut` conditions, values by role, `in` |
| 🗜️ **Compression** | `dvi tri chatur sama ashta ardha` (= int2 int3 nf4 q4_0 q8_0 bf16), `~` fitted scales, `rasa` mixed formats |
| ✅ **Proofs** | `pro` blocks beside the code; `xampl test` runs them |
| 🧲 **Grip (f = μN)** | `--grip` shows the cost at every crossing between parts, costliest first |
| 🤖 **AI-ready** | `check --json` gives every mistake at once; `xampl guide` is the language on one page |

## 📁 Own file types

| File | Is |
|---|---|
| `.xa` `.xampl` | code |
| `.halo` | proofs |
| `.lore` | docs whose code blocks really run |
| `.rite` | scripts: the only files that may run programs or touch files |

## 🚀 Start

Download `xampl.exe` from [Releases](https://github.com/XAMPL007/xampl/releases): no install, no dependencies.

```bash
xampl run examples/hello.xampl      # run
xampl test examples/quant.xampl     # run the proofs
xampl check file.xa --json          # every mistake, nothing runs
xampl build fib.xa                  # -> fib.exe
xampl tools/test.rite               # every test in the repo
```

<details>
<summary><b>Build from source and all tools</b></summary>

The boot engine is written in [Blood](https://github.com/anomalyco/blood). First build, in `boot/`
(Blood on PATH; on Windows `BLOOD_CC` set to clang.exe):

```bash
blood build xampl.main -o ../bin/xampl.exe --release --opt 3
```

Then everything runs through Xampl's own scripts:

```bash
bin/xampl tools/build.rite          # check, test, build, swap in
bin/xampl tools/test.rite           # every test, doc proofs and conformance (--apart: one program each)
bin/xampl tools/conform.rite        # the conformance suite, interpreter vs native too
bin/xampl tools/fuzz.rite diff 300  # random programs: interpreter and native must agree
bin/xampl tools/fuzz.rite read 800  # damaged files: the checker must never crash
bin/xampl tools/gate.rite           # speed gate: fails if anything got slower
bin/xampl --grip tools/test.rite    # friction at every junction (f = μN)
bin/xampl speed big.xa              # lines per second, one core and all cores
```
</details>

<details>
<summary><b>Project layout</b></summary>

```
docs/          core.lore (rules) · WORDS.md · rite.lore · lore.lore · VAIDIK.md · vision.lore · STATUS.md
examples/      hello · area · modules · quant
std/           nn · quality · web (HTTP in Xampl)
tests/         lang · rules · u256 · vaidik
conformance/   34 .halo files every implementation must pass
tools/         build · test · conform · fuzz · gate · dist (.rite)
boot/          the engine in Blood, to be replaced by Xampl itself (see boot/README.md)
```
</details>

<details>
<summary><b>The story</b></summary>

It started with a slime: **Cking**, a small green voice assistant living on one home PC with a
10 GB graphics card and no cloud. Its brain was small, so we went looking for a bigger one: a
30-billion-parameter model of 128 experts per layer, six times too big for the card.

We cut it to 4 bits, pushed experts to RAM, pruned the ones that never fired. Then we tried an
idea we loved, that the 128 experts were one expert with 128 shadows. We measured it on the real
weights: the similarity was 0.000. The idea was wrong, and that taught us the most.

Every tool came from a different world, glued together by hand, and code itself sat in flat files
that remember nothing. Human memory doesn't work like that: you recall a feeling, then an outline,
then the details, sharper each time. **Xampl grew out of that**: code that is recalled by meaning,
grows vivid when used, and has the math built in. The plan: [vision.lore](docs/vision.lore).
</details>

## 🧭 Status

- [x] Language edition 1: memories, cases, `sut`, roles, lists, text, `u256`, `kot`, tensors, proofs
- [x] Reader 13.5M lines/s, edit cache, `check --json`
- [x] Native `.exe` for numbers, text, memories, loops, proofs; text memory freed
- [x] `.lore` docs, `.rite` scripts, grip, conformance, fuzzing, speed gate
- [x] Quantization: Sanskrit names, fitted scales, `rasa`
- [x] `t[i] <- v` in place, `kosh` stores and records
- [x] Faults: `bach { } or e { }` catches errors, `dosh` raises them
- [x] Networking: sockets, JSON, HTTP in Xampl (`std/web`)
- [ ] Websites · windows and games · native for every value
- [ ] Query engine · XIR middle form · native for every value · types and `lim`
- [ ] `xampl mind`: the brain distro, signals both ways, routed by grip
- [ ] Self-hosting · C output · Recall Store (code as memory)

Details: [STATUS.md](docs/STATUS.md).

## 🙏 Credits

[Blood](https://github.com/anomalyco/blood) by Anomaly (MIT): the boot engine's language ·
[ggml / llama.cpp](https://github.com/ggml-org/llama.cpp) (MIT): the q8_0 and q4_0 formats ·
QLoRA (Dettmers et al., 2023): the NF4 levels · [Soup](https://trysoup.dev) (Apache-2.0): ideas
from its quantization workflows. License: not chosen yet.
