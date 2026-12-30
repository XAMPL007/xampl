# AGENTS.md: writing Xampl (for AI coding agents)

<!-- AGENTS.md: the complete Xampl v0 language card, so an AI agent can write correct Xampl without guessing. -->

Xampl is small on purpose: everything an agent needs is on this page.
Files end in `.xampl`. Check your work with `xampl test FILE.xampl`; it exits 0 only if every test passes.

## Commands

| Command | What it does |
|---|---|
| `xampl run FILE.xampl` | run with the interpreter (every feature) |
| `xampl test FILE.xampl` | run and execute `test` blocks; prints `pass` / `FAIL` lines, then `tests: N passed, M failed` |
| `xampl build FILE.xampl [-o OUT.exe]` | compile to a native Windows program (subset, see below) |
| `xampl build --test FILE.xampl` | native build that runs the test blocks |

Errors always look like `error: line N: message` (exit code 1). Test failures look like
`  FAIL  <test name>: line N: message`.

## Syntax

```js
// comment
let x = 1.5                 // declare (required before use)
let name: str = "Cking"     // optional type: num, str, bool, tensor
x = x + 1                   // assign an existing name

fn area(w: num, h: num) -> num {   // types on parameters/result are optional
    return w * h
}

if x > 2 { print("big") } else if x > 1 { print("mid") } else { print("small") }
while x < 10 { x = x + 1 }
for i in 0..5 { print(i) }  // 0,1,2,3,4 (end excluded)

test "area works" {
    assert area(2, 3) == 6
}
```

- Values: numbers (64-bit float), text `"..."` (escapes `\n \t \" \\`), `true`/`false`, `nil`, tensors `[1, 2, 3]`.
- Operators, low to high: `||` `&&` `== !=` `< <= > >=` `+ -` `* / %` then unary `-` `!`.
- `+` joins text when either side is text: `"n=" + 5` gives `"n=5"`.
- `%` is floored modulo: `-7 % 3 == 2`. Division or `%` by zero is an error.
- Functions see and can change top-level variables. Functions may be used before their definition.
- Tensor math is element-wise: `[1, 2] * 2 + 1 == [3, 5]`; index with `t[i]` (0-based).
- No semicolons needed. No classes, no imports yet (one file = one program).

## Built-in functions

| Group | Functions |
|---|---|
| Output | `print(a, b, ...)` (space separated), `str(x)` |
| Math (numbers or tensors) | `sqrt abs exp ln log2 floor round sin cos tanh sigmoid` |
| Math (two numbers) | `pow(x, y) min(a, b) max(a, b)` |
| Constants | `PI E EPS` |
| Tensors | `len sum mean var std norm dot argmax softmax zeros(n) at(t, i) randn(n, seed)` |
| Quality | `mse(a, b) maxerr(a, b) kl(p, q)` |
| Quantization | `quant(t, fmt)` with fmt `"q8_0" "q4_0" "nf4" "int3" "int2" "bf16"`, `bits(q)`, `fmt(q)` |

`round` is half away from zero. `randn(n, seed)` is repeatable for the same seed.
`quant` returns the dequantized values, so `mse(w, quant(w, "q4_0"))` is the error of that format.

## Native builds (`xampl build`)

Supported: numbers, bools, text, `let`, functions, recursion, top-level variables, `if/while/for`,
the math built-ins, `print str len`, `assert`, `test`.
Not yet native (use `xampl run`): tensors, quantization, `nil`, functions defined inside blocks.

A function that is pure (no `print`, no top-level variables, no `assert`) and calls itself more
than once is cached automatically: identical results, repeated work skipped.

## Rules of thumb for agents

1. Put a `test` block next to every function you write, then run `xampl test`.
2. Declare with `let` before assigning; a name declared twice in the same block replaces the first.
3. Keep a variable's type the same everywhere (native builds reject `num` here and `str` there).
4. For speed, write the hot function pure (inputs in, result out) and build it native.
