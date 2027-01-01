<!-- lore 1 -->
# Xampl core, edition 1

<!-- docs/core.lore: the rules every Xampl implementation must follow. Each rule is written in words and proved by the code under it; `xampl test docs/core.lore` runs every proof. The .md beside it is made by `xampl lore md`. -->

This is the small core that every Xampl word reduces to. Each rule has three parts: the rule in
words, the reason, and a proof that runs. An implementation (the boot engine, the native compiler,
later the self-hosted compiler and the C output) is correct when every proof here and every file in
`conformance/` passes.

Edition 1 is the language as of version 0.0.3. A later edition may change the written form, never
the meaning of code that names edition 1.

## 1. Reading

- A file is UTF-8 text. Lines end with LF or CRLF. Tabs are allowed between words.
- `#` starts a comment up to the end of the line. `#:` is the meaning line of the `mem` below it.
- A statement ends at the end of its line, or at `;`. A line that starts with `}` closes a block.
- Names: a letter or `_`, then letters, digits or `_`. Words of the language cannot be names:
  `mem rem on or el rep in pro ok sut true false nil`.
- Numbers: digits with an optional `.` part and `e` power: `3`, `2.5`, `1e20`. A minus sign is an
  operator, not part of the number.
- Text: in double quotes, with `\n`, `\t`, `\"` and `\\`.
- A lone `=` is an error (X0001): keeping, changing and comparing never look alike.

## 2. Values

| Type | Values | Counts as false |
|---|---|---|
| `num` | 64-bit floating point numbers | `0` |
| `str` | text | never (even `""` is true) |
| `bool` | `true`, `false` | `false` |
| `kot` | `true`, `false`, `both`, `none` | all but `true` |
| `u256` | whole numbers from 0 to 2^256 - 1 | `0` |
| `tensor` | a list of numbers with a format tag | never |
| list | a list of any values: `["a", 1, true]` (only numbers: a tensor) | never |
| kosh | a store of text keys and values: `{x: 1, "a b": 2}` | never |
| memory | a `mem` used as a value | never |
| `nil` | nothing | always |

Why `""` is true: only "no value" and "no" are false. Text is a value even when empty.

```xampl
pro "core 2: truth of values" {
    ok !0
    ok !nil
    ok !false
    ok !(!"")
    ok !(!1)
    ok !(!u256(1))
}
```

## 3. Names

- `x := v` keeps a new name. `x <- v` changes a kept name. Changing a name that was never kept is
  an error (X0201).
- `t[i] <- v` and `p.x <- v` change one part of a kept value in place: a list item, a tensor
  number, a kosh key (new keys are added). Parts nest: `g[1][0] <- v`, `p.z[2] <- v`. Every value
  is its own copy: after `b := a`, changing a part of `b` never changes `a`.
- A kosh keeps its keys in the order they were first set. `p.x` is `p["x"]`; a missing key gives
  `nil`. Two koshes are equal when they hold the same keys with the same values, in any order.
- `bach { a } or e { b }` runs a; if an error stops a, b runs with e, a kosh holding the error's
  `code`, `line` and `msg`, and the program goes on after b. Without `or`, the error is dropped.
  `bye` is never caught. `dosh(msg)` stops with X0700 and msg; `bach` can catch it.
- At the top level a name can be used only below the line that keeps it. A memory can use every
  top-level name and every memory, wherever it is written.
- Inside a block (`{ }`) a kept name lives until the block ends.
- A type may follow the name: `x: num := 3`. Types: `num str bool kot u256 tensor`. A `bool` fits
  a `kot`.

```xampl
counter := 0

#: adds one to counter (a memory can change top-level names)
mem bump() { counter <- counter + 1 }

pro "core 3: keep and change" {
    bump()
    bump()
    ok counter == 2
    k: kot := true
    ok k
}
```

## 4. Numbers and operators

From weakest to strongest; operators of the same strength join from the left.

| Strength | Operators |
|---|---|
| 1 | `\|\|` |
| 2 | `&&` |
| 3 | `==` `!=` |
| 4 | `<` `<=` `>` `>=` `in` |
| 5 | `+` `-` |
| 6 | `*` `/` `%` |
| 7 | `-x` `!x` (one value) |
| 8 | calls `f(x)`, index `t[i]` |

- `/` divides exactly (`7 / 2 == 3.5`). Dividing by zero stops the program (X0400).
- `%` takes the sign of the divisor: `-7 % 3 == 2`. So `x % n` is always in `0..n` for n > 0.
- `round` goes half away from zero: `round(2.5) == 3`, `round(-2.5) == -3`.
- `+` joins text when either side is text: `"a" + 1 == "a1"`.
- `==` is true for equal values; a number equals the same number as `u256`; values of other
  different types are never equal.
- With tensors, `+ - * /` work element by element, with another tensor of the same size or a number.
- `u256` math wraps at 2^256 for `+ - *`; `/` and `%` are exact.

```xampl
pro "core 4: operators" {
    ok 2 - 3 - 4 == -5
    ok 2 + 3 * 4 == 14
    ok 7 / 2 == 3.5
    ok -7 % 3 == 2
    ok 7 % -3 == -2
    ok round(2.5) == 3 && round(-2.5) == -3
    ok "a" + 1 == "a1" && 1 + "a" == "1a"
    ok 1 == 1.0
    ok !(1 == "1")
    ok [1, 2] + [3, 4] == [4, 6]
    ok [1, 2] * 2 == [2, 4]
    ok u256(2) - 3 == u256("0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff")
    ok u256(7) == 7
}
```

## 5. Four-valued truth

`kot` keeps two facts: was it said to be true, was it said to be false. `both` means it was said
both ways (a contradiction); `none` means nothing was said (unknown).

- `!` swaps the two facts: `!both == both`, `!none == none`.
- `a && b` is true only if both are; it is false if either is false.
- `a || b` is true if either is true; it is false only if both are false.
- `join` adds the evidence of two sources; `meet` keeps only what both say.
- `on` runs its block only on a plain `true`. `ok both` fails as a contradiction, `ok none` as
  unknown.
- When `&&` or `||` meet a plain `bool` on the left that already decides the answer, the right side
  is not run.

```xampl
pro "core 5: kot" {
    t := kot(true)
    f := kot(false)
    ok join(t, f) == both && meet(t, f) == none
    ok (t && none) == none && (f && none) == false
    ok (t || none) == true && (f || none) == none
    ok (both && none) == false
    ok !both == both && !none == none
}
```

## 6. Statements

- `on c { } or c { } el { }`: the first block whose condition counts as true runs.
- `rep c { }` runs while c counts as true. `rep i in a..b { }` runs for i = a, a+1, ... while
  i < b; nothing runs when b <= a. Changing i inside the loop never changes how many rounds run.
- `rep x in xs { }` runs once for each item of a list, each number of a tensor, or each
  character of a text.
- `^ v` gives v from a memory and leaves it. A memory that ends without `^` gives `nil`.
- `say(a, b)` prints its values separated by one space, then a new line.

```xampl
#: gives nothing
mem quiet() { counter <- counter }

pro "core 6: statements" {
    n := 0
    rep i in 0..4 { n <- n + i }
    ok n == 6
    rep j in 3..0 { n <- 99 }
    ok n == 6
    m := 0
    rep m < 5 { m <- m + 2 }
    ok m == 6
    ok quiet() == nil
}
```

## 7. Memories and cases

- `mem name(a: type, b: type) -> type { }` is a memory, written at the top level only.
- A memory may have several cases. A case can fix a value (`mem f(0)`), take a range
  (`mem f(1..9)`, end not included) or carry a guard (`on cond`).
- The case that runs is the most specific one that fits: a fixed value counts 4, a range 3, each
  condition of a guard 2 (`a && b` counts as two), a plain value 0. Among equal counts the case
  written later wins.
- Two cases with the same condition are an error (X0205); so are cases with different numbers of
  values (X0207). A call that no case fits stops the program (X0406).
- `sut c { }` adds condition c to every memory written inside it.
- Values can be given by role: `area(h: 3, w: 2)`. Places come first, roles after; each role once.

```xampl
#: number of ways to climb n steps by 1 or 2
mem steps(0) -> num { ^ 1 }
mem steps(1) -> num { ^ 1 }
mem steps(n: num) -> num { ^ steps(n - 1) + steps(n - 2) }

#: size class
mem size(n: num) -> str { ^ "any" }
mem size(n: num) on n > 0 -> str { ^ "some" }
mem size(n: num) on n > 0 && n > 100 -> str { ^ "many" }

#: a rectangle
mem rect(h: num, w: num) -> num { ^ h * w }

pro "core 7: cases" {
    ok steps(10) == 89
    ok size(-1) == "any" && size(5) == "some" && size(500) == "many"
    ok rect(w: 4, h: 2) == 8
}
```

## 8. Proofs and modules

- `pro "name" { }` is a proof. `xampl test` runs every proof and reports each as pass or fail;
  `xampl run` skips them. `ok c` inside a proof fails the proof when c does not count as true.
- `rem "std/nn"` brings in a module. It is looked for next to the file, in up to four folders
  above, in `$XAMPL_HOME`, then in the current folder. The name may end with `.xa`, `.xampl`,
  `.halo` or `.lore`; without one, `.xa` is tried first, then `.xampl`.

## 9. Files

| Extension | What it holds |
|---|---|
| `.xa` | Xampl source (short name) |
| `.xampl` | Xampl source (first name, always accepted) |
| `.halo` | proof files |
| `.lore` | documents: strict Markdown whose `xampl` code blocks are real, checked code |
| `.rite` | scripts: the only files that may use the system words (see [rite.lore](rite.lore)) |

The rules of `.lore` are in [lore.lore](lore.lore).

## 10. Error codes

A code never changes meaning. New codes are added; old ones are never reused.

| Code | Meaning |
|---|---|
| X0001 | lone `=` |
| X0003 | bad number |
| X0005 | file cannot be read |
| X0006 | module not found |
| X0007 | `rem` path leaves the project (`..`, a drive, a leading `/` or `\`) |
| X0100 | expected something else here |
| X0101 | unexpected word or sign |
| X0102 | block never closed |
| X0103 | `pro` or `rem` without its quoted name |
| X0104 | `mem` or `sut` not at the top level |
| X0105 | wrong `sut` block |
| X0106 | `<-` on something that is not a kept name or a part of one |
| X0107 | nested too deep (more than 400 levels of brackets, blocks or signs) |
| X0200 | unknown name |
| X0201 | changed but never kept |
| X0202 | unknown memory |
| X0203 | wrong number of values |
| X0204 | `^` outside a memory |
| X0205 | defined twice, or two cases with the same condition |
| X0206 | wrong value given by role |
| X0207 | cases with different numbers of values |
| X0300 | wrong type |
| X0301 | not a memory |
| X0302 | operator cannot use these values |
| X0303 | a system word outside a `.rite` file |
| X0304 | a system word the script's `guard` does not allow (or a guard that tries to widen) |
| X0400 | division by zero |
| X0401 | index outside the tensor or list |
| X0402 | `ok` failed (also on `both` and `none`) |
| X0403 | loop ran too long |
| X0404 | too much recursion |
| X0405 | unknown format |
| X0406 | no case fits |
| X0500 | not native yet |
| X0700 | `dosh`: a fault the program raised itself |
| X0600 | `.lore` rule broken |
