# boot/: the bootstrap engine

This folder is the starter engine that runs Xampl until Xampl can run itself.
It is written in [Blood](https://github.com/anomalyco/blood) (MIT) and compiles to one native program, `bin/xampl`.

| File | What it does |
|---|---|
| `package.blood` | Blood package manifest |
| `main.blood` | the `xampl run` / `xampl test` command line |
| `lang.blood` | lexer and parser (source text to tree) |
| `interp.blood` | interpreter (runs the tree) |
| `builtins.blood` | built-in functions: print, math, tensors, quality, quantization |
| `xmath.blood` | exp, ln, pow, sin, cos, tanh, floor, round, written from scratch |
| `quant.blood` | the quantization formats q8_0, q4_0, nf4, int3, int2, bf16 |
| `native.blood` | native compiler: tree to x86-64 machine code, type inference, functions that remember |
| `x64.blood` | own x86-64 assembler and PE32+ .exe writer (imports only msvcrt.dll) |
| `AGENTS.md` | notes for AI coding agents working on the Blood code |

Build: `bash tools/build.sh` from the repo root. Once Xampl is self-hosting, this folder is kept only as history.
