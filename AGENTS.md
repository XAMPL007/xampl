# AGENTS.md: writing Xampl (for AI coding agents)

<!-- AGENTS.md: the complete Xampl v0 language card, so an AI agent can write correct Xampl without guessing. -->

Xampl is small on purpose: everything an agent needs is on this page.
Files end in `.xampl`. Workflow for agents: write, run `xampl check FILE --json` (every mistake at
once, nothing runs), fix, then `xampl test FILE --json` (exits 0 only if every test passes).
`xampl guide` prints this page.

## Commands

| Command | What it does |
|---|---|
| `xampl check FILE.xampl [--json]` | find every mistake without running: syntax, unknown names, wrong number of values, misspelled functions, literal type clashes |
| `xampl run FILE.xampl [--json]` | run with the interpreter (every feature) |
| `xampl test FILE.xampl [--json]` | run and execute `test` blocks; prints `pass` / `FAIL` lines, then `tests: N passed, M failed` |
| `xampl build FILE.xampl [-o OUT.exe]` | compile to a native Windows program (subset, see below) |
| `xampl build --test FILE.xampl` | native build that runs the test blocks |
| `xampl guide` / `xampl version` | this page / the version |

Errors look like `error X0200: line 7: unknown name 'count' (did you mean 'cont'?)` (exit code 1).
Test failures look like `  FAIL  <test name>: line N: message`.

### JSON (`--json`)

```json
check: {"ok":false,"errors":[{"code":"X0202","file":"a.xampl","line":3,"message":"unknown function 'prnt'","hint":"did you mean 'print'?"}]}
run:   {"ok":true,"output":["line printed", "..."],"error":null}
test:  {"ok":false,"output":[...],"passed":1,"failed":1,"tests":[{"name":"t","ok":false,"error":{...}}],"error":null}
```

### Error codes

| Code | Meaning | Code | Meaning |
|---|---|---|---|
| X0001 | unexpected character | X0201 | assigned but never declared (add `let`) |
| X0002 | text never closed | X0202 | unknown function |
| X0003 | bad number | X0203 | wrong number of values in a call |
| X0005 | cannot read file | X0205 | function defined twice |
| X0006 | module not found | X0300 | wrong type |
| X0100 | syntax: expected something else | X0301 | called something that is not a function |
| X0101 | syntax: unexpected token | X0302 | operator not valid for these values |
| X0102 | block never closed | X0400 | division by zero |
| X0103 | test or use needs a quoted name | X0401 | index outside the tensor |
| X0200 | unknown name | X0402 | assertion failed |
| X0500 | not available in native builds yet | X0403 / X0404 | loop / recursion limit |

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
- No semicolons needed. No classes.
- Modules: `use "std/nn"` at the top loads `std/nn.xampl` (searched next to the file, in parent
  folders, in `XAMPL_HOME`, then the current folder). Only its functions and `let` constants come in.

## Built-in functions

| Group | Functions |
|---|---|
| Output | `print(a, b, ...)` (space separated), `str(x)` |
| Math (numbers or tensors) | `sqrt abs exp ln log2 floor round sin cos tanh sigmoid` |
| Math (two numbers) | `pow(x, y) min(a, b) max(a, b)` |
| Constants | `PI E EPS` |
| Tensors | `len sum mean var std norm dot argmax softmax zeros(n) at(t, i) randn(n, seed)` |
| Quality | `mse(a, b) maxerr(a, b) kl(p, q)` |
| Standard library | `use "std/nn"`: relu gelu silu cosine rms · `use "std/quality"`: snr_db effective_bits wasted_bits |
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

1. Put a `test` block next to every function you write; run `xampl check --json`, then `xampl test --json`.
2. Declare with `let` before assigning; a name declared twice in the same block replaces the first.
3. Keep a variable's type the same everywhere (native builds reject `num` here and `str` there).
4. For speed, write the hot function pure (inputs in, result out) and build it native.
