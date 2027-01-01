# WORDS.md: the Xampl word library

<!-- docs/WORDS.md: every word and sign of Xampl, what it means, why it was chosen, and how to use it. -->

Xampl has its own words. They are short (most are two or three letters), they don't copy any other
language's spelling, and each one comes from an idea in Xampl's story: **code is memory**. A
function is a *memory* you can recall, a test *proves* that a memory is right, and modules are
*remembered* into a file.

The whole language uses **12 words** and **6 signs**. Everything below is checked by `xampl check`;
the error codes are listed in [AGENTS.md](../AGENTS.md).

## Quick card

| Write | Say it as | Means | Example |
|---|---|---|---|
| `x := 1` | "x keeps 1" | make a new value | `total := 0` |
| `x <- 2` | "x takes 2" | change a value that exists | `total <- total + i` |
| `mem f(a) { }` | "memory f" | a function | `mem sq(n: num) -> num { ^ n * n }` |
| `^ v` | "give v" | give back a result | `^ a + b` |
| `on c { }` | "on c" | do it only when `c` is true | `on x > 2 { say("big") }` |
| `or c { }` | "or when c" | the next case to try | `or x > 1 { say("mid") }` |
| `el { }` | "else" | when no case was true | `el { say("small") }` |
| `rep c { }` | "repeat while c" | loop while `c` is true | `rep i < 10 { i <- i + 1 }` |
| `rep i in a..b { }` | "repeat i from a to b" | count from `a` up to `b - 1` | `rep i in 0..5 { say(i) }` |
| `pro "name" { }` | "prove" | a test | `pro "sq" { ok sq(3) == 9 }` |
| `ok c` | "must be ok" | the test fails unless `c` is true | `ok len(t) == 4` |
| `rem "path"` | "remember" | bring in another file's memories | `rem "std/nn"` |
| `say(a, b)` | "say" | print values, space separated | `say("n =", n)` |
| `# text` | | a comment, ignored | `# fast path` |
| `#: text` | "meaning" | the meaning of the next memory | `#: area of a box` |
| `true false nil` | | yes, no, nothing | `done := false` |
| `both none` | | contradiction, unknown (kot) | `join(yes, no) == both` |
| `sut` | | a condition shared by the mems inside | `sut debug { mem log(t: str) {} }` |
| `in` | | membership in a range, tensor or text | `ok 5 in 0..10` |

## Values and names

### `:=` keep

Makes a new value and gives it a name. Read it as "keeps".

```xampl
total := 0
name: str := "Cking"        # a type can be written after the name: num, str, bool, tensor
w := [0.12, -0.5, 2.0]      # a list of numbers is a tensor
```

*Why:* the colon says "this is new", the equals says "with this value". Making a value and
changing one look different, so a typo can never quietly make a new name.

`xampl check` reports a value that contradicts its type (`y: num := "text"` is **X0300**).

### `<-` change

Puts a new value into a name that was already kept. The arrow points from the value into the name.

```xampl
total <- total + 1
```

*Why:* the arrow shows the direction the value moves. Changing a name that was never kept is
**X0201**, with a hint for the closest real name ("did you mean 'total'?").

`=` alone is not a word in Xampl. Writing it is **X0001**, and the hint says to use `:=` to keep,
`<-` to change, or `==` to compare.

## Memories (functions)

### `mem` memory

A memory is a named piece of code that takes values and can give one back.

```xampl
#: area of a rectangle
mem area(w: num, h: num) -> num {
    ^ w * h
}
```

- Types after parameters and after `->` are optional.
- Memories are written at the top level of a file (not inside a block, **X0104**).
- A memory can be used before the line where it is written.
- A memory sees and can change every top-level value of its file.
- Defining the same memory twice is **X0205**. Calling it with the wrong number of values is **X0203**.

*Why "mem":* in Xampl code is memory. A pure memory that calls itself more than once is
remembered automatically in native builds: the same inputs give the stored result
instead of doing the work again (see "Functions that remember" in the README).

### `^` give

Gives a value back from a memory and leaves it at once. `^` alone leaves without a value.

```xampl
mem sign(x: num) -> num {
    on x < 0 { ^ -1 }
    ^ 1
}
```

*Why:* the caret points up, back to the caller.

### `#:` meaning

A `#:` line right before a `mem` is its meaning: one short sentence of what it is for. The
meaning is kept with the memory, so people and AI agents can find code by what it does.

## Choosing and repeating

### `on`, `or`, `el`

```xampl
on x > 2 { say("big") } or x > 1 { say("mid") } el { say("small") }
```

- `on c { }` runs the block only when `c` is true.
- `or c { }` follows an `on` (or another `or`): it is tried only when nothing before it was true.
- `el { }` ends the chain: it runs when no case was true.

*Why:* "on this, do that" is how the owner talks about conditions; `or` reads naturally as "or
when this"; `el` is the shortest clear form of "else".

### `rep` repeat

```xampl
rep i < 10 { i <- i + 1 }          # repeat while true
rep k in 0..5 { say(k) }           # 0 1 2 3 4: the end is not included
```

Loops stop with an error after 100 million turns (**X0403**), so a mistake can't hang the program.

*Why:* one word for every loop. With `in` it counts, without it repeats while the condition holds.

## Proofs

### `pro` prove and `ok` must be ok

```xampl
pro "area works" {
    ok area(2, 3) == 6
    ok area(0, 9) == 0
}
```

`xampl test FILE` runs every `pro` block and prints `pass` or `FAIL` for each, then
`tests: N passed, M failed`. It exits with code 0 only if all of them pass. `xampl run` skips `pro`
blocks.

*Why:* a test proves that a memory is right. Xampl's rule is that a memory is only kept once it
is proved.

## Files

### `rem` remember

```xampl
rem "std/nn"         # loads std/nn.xampl
```

Brings the memories and top-level values of another file into this one. Its proofs and other
statements stay private. The file is searched next to this file, then up to four folders above,
then in `XAMPL_HOME`, then in the current folder. A missing file is **X0006**.

### `say`

`say(a, b, ...)` prints its values separated by spaces and ends the line.

## Signs

| Sign | Meaning |
|---|---|
| `+ - * / %` | math; `%` is floored (`-7 % 3 == 2`); `+` joins text when either side is text |
| `== != < <= > >=` | compare |
| `&& \|\| !` | and, or, not |
| `..` | a range in `rep i in a..b` |
| `->` | the type a memory gives back |
| `[ ]` | a tensor `[1, 2]`, or an index `t[0]` (counting from 0) |

Types after `:` are `num`, `str`, `bool`, `kot`, `tensor` and `u256`.

From low to high priority: `||`, `&&`, `== !=`, `< <= > >=`, `+ -`, `* / %`, then `-x` and `!x`.

## Built-in memories

| Group | Words |
|---|---|
| Output | `say(a, ...)`, `str(x)` |
| Math (numbers or tensors) | `sqrt abs exp ln log2 floor round sin cos tanh sigmoid` |
| Math (two numbers) | `pow min max` |
| Constants | `PI E EPS` |
| Tensors | `len sum mean var std norm dot argmax softmax zeros(n) at(t, i) randn(n, seed)` |
| Quality | `mse(a, b) maxerr(a, b) kl(p, q)` |
| Quantization | `quant(t, fmt)` with `"q8_0" "q4_0" "nf4" "int3" "int2" "bf16"`, `bits(q)`, `fmt(q)` |
| u256 | `u256(x)`, `band bor bxor bnot shl shr`, `ones tz blen`, `pnext`, `hex`, `mulmod powmod` (below) |

## u256: exact 256-bit whole numbers

`u256` is a whole number from 0 to 2^256 - 1, exact in every digit. It is made for stepping through
big key and permutation spaces.

```xampl
k := u256("0xff")                    # from text: decimal, 0x hex or 0b binary (_ allowed)
n: u256 := u256(1000)                # from a whole num (0 to 2^64)
x := shl(u256(1), 10) - 1            # the 10 lowest bits set
x <- pnext(x)                        # next number with the same count of 1 bits
say(hex(x), ones(x))                 # 0x5ff 10
p := shl(u256(1), 255) * 2 - shl(u256(1), 32) - 977
ok powmod(u256(7), p - 1, p) == 1    # Fermat's test on the secp256k1 prime
```

| Word | Gives | Meaning |
|---|---|---|
| `+ - *` | u256 | wrap around at 2^256, like machine words (`bnot(u256(0)) + 1 == 0`) |
| `/ %` | u256 | exact whole division and remainder (`/ 0` is an error) |
| `== != < <= > >=` | bool | compare; a whole `num` mixes in (`x == 5`) |
| `band bor bxor (a, b)`, `bnot(a)` | u256 | bit and, or, xor, not |
| `shl shr (a, n)` | u256 | shift left / right by `n` bits |
| `ones(a)`, `tz(a)`, `blen(a)` | num | count of 1 bits, trailing zero bits, bits needed |
| `pnext(a)` | u256 | next larger number with the same count of 1 bits; from `shl(u256(1), k) - 1` it visits every way to choose k bits, in order (0 when none is left) |
| `hex(a)`, `str(a)` | str | `0x...` text, decimal text |
| `mulmod(a, b, m)`, `powmod(a, e, m)` | u256 | `a * b % m` and `a^e % m`, exact for any 256-bit modulus; a modulus just below 2^256 (like secp256k1) is folded the Nikhilam way, about 40x faster |
| `gcd(a, b)`, `inv(a, m)`, `kut(a, b, m)` | u256 | greatest common divisor; inverse mod m; smallest x with `a * x == b` mod m, or `nil` (Āryabhaṭa's kuṭṭaka) |
| `ncr(n, k)`, `pat(n, k, i)`, `idx(x)` | u256 | ways to choose k of n; the i-th k-of-n bit pattern; a pattern's place (Piṅgala's meru, naṣṭa, uddiṣṭa) |

*Why:* "u256" says exactly what it is: unsigned, 256 bits. The bit words are short (`band`,
`shl`, `ones`, `tz`) because they are used in tight loops. `pnext` means "next permutation" of the
bits.

## Cases, sut and roles: rules like sūtras

A memory can have several **cases**. A case can fix a value, a range `a..b` (b not included, like
`rep`), or carry a guard `on c` (before or after `-> type`). The most specific case that fits wins:
a fixed value counts 4, a range 3, each condition of a guard 2 (`a && b` is two). Among equally
specific cases the later one wins. This is how Pāṇini's grammar resolves its rules (see
[VAIDIK.md](VAIDIK.md)).

```xampl
mem fib(0) -> num { ^ 0 }
mem fib(1) -> num { ^ 1 }
mem fib(n: num) -> num { ^ fib(n - 1) + fib(n - 2) }

mem sign(x: num) -> str { ^ "zero" }
mem sign(x: num) on x > 0 -> str { ^ "plus" }

sut debug {                                # every mem inside also needs debug
    mem log(t: str) { say(t) }
}

area(h: 3, w: 2)                           # values by role: order no longer matters
box(2, d: 4, h: 3)                         # places first, then roles
ok 5 in 0..10                              # in: a range, a tensor or a text
```

| Word | Meaning |
|---|---|
| `mem f(0)`, `mem f(1..5)` | a case for a fixed value or a range |
| `on c` after the values | a guard: the case fits only when c is true |
| `sut c { mem ... }` | every memory inside carries the condition c |
| `f(name: value)` | a value given by its role (the parameter's name) |
| `x in a..b`, `x in t`, `s in text` | is x in the range, the tensor, the text |

The checker reports two cases with the same condition (X0205), cases with different numbers of
values (X0207) and wrong roles (X0206). A call no case fits stops with X0406.

*Why "sut":* from sūtra, a thread: one condition threaded through several rules.

## kot: four-valued truth

A `kot` is true, false, `both` (evidence says yes and no: a contradiction) or `none` (no evidence:
unknown). The idea comes from the catuṣkoṭi, the four corners of Indian logic (see
[VAIDIK.md](VAIDIK.md)).

```xampl
a := kot("true")                     # from text, a bool, or any value's truth
b: kot := false                      # a bool fits a kot
say(join(a, b))                      # both: two sources disagree
say(meet(a, b))                      # none: they agree on nothing
say(a && none, a || none)            # none true
on join(a, b) == both { say("check the sources") }
```

| Word | Meaning |
|---|---|
| `both`, `none` | the two new truth values (built-in names, like `PI`) |
| `&& \|\| !` | work on all four values; `!both == both`, `!none == none` |
| `join(a, b)` | evidence put together: `join(true, false) == both` |
| `meet(a, b)` | only what both say: `meet(true, false) == none` |
| `kot(x)` | a value as kot: `"true" "false" "both" "none"`, a bool, or a value's truth |

`on` runs only on a plain `true`. `ok` fails on `both` with "contradiction" and on `none` with
"unknown", so a proof never passes on doubtful evidence.

*Why "kot":* from koṭi, a corner: four corners of truth.

## Changing parts, and kosh

| Word | Meaning |
|---|---|
| `t[i] <- v` | change one part of a kept value in place: a list item, a tensor number, a kosh key |
| `{x: 1, "a b": 2}` | a kosh: a store of text keys and values, kept in the order first set |
| `p.x` | the part of a kosh named x (same as `p["x"]`); nil when missing |
| `keys has drop` | a kosh's keys; is a key there; the kosh without a key |

*Why "kosh":* कोश (kośa), a treasury, a store, and the word for a dictionary. A record is a kosh
with fixed keys, so one word covers both.

## Faults: bach and dosh

| Word | Meaning |
|---|---|
| `bach { a } or e { b }` | run a; if an error stops it, run b with e (a kosh: `e.code e.line e.msg`) and go on |
| `bach { a }` | run a; drop any error |
| `dosh(msg)` | stop with your own fault (X0700); a `bach` around it catches it |

*Why:* बच (bach) is "be saved, escape" (Hindi *bachao*, save!), the block that saves the run.
दोष (dosha) is a fault or flaw.

## Network and the web

| Word | Meaning |
|---|---|
| `serve link wait send recv shut port` | listen, connect, take the next connection, send, receive, close, which port (`.rite` only) |
| `json unjson` | a value as JSON text, and back |
| `rem "std/web"` | HTTP written in Xampl: `ask(c)` a request, `answer(c, 200, kind, body)`, `fetch(host, port, path)` |
| `mudra(t)` | मुद्रा, a seal: a 64-bit fingerprint of a text |

## Quantization: quant, fitted scales, rasa

Every format has a Sanskrit name (said as written) and its common name; both work everywhere and
give the very same values, so models stay readable for people who know the common names.

| Name | Sanskrit | Said | Meaning | Common name | Bits |
|---|---|---|---|---|---|
| `dvi` | द्वि | dvi | two | int2 | 2.5 |
| `tri` | त्रि | tri | three | int3 | 3.5 |
| `chatur` | चतुर् | cha-tur | four: levels shaped like the bell curve | nf4 | 4.5 |
| `sama` | सम | sa-ma | even: evenly spaced 4-bit levels | q4_0 | 4.5 |
| `ashta` | अष्ट | ash-ta | eight | q8_0 | 8.5 |
| `ardha` | अर्ध | ar-dha | half (half-size floats) | bf16 | 16 |
| `~` after a name | युक्त | yuk-ta | fitted: each block's scale fitted to the least error | `+` | same |
| `rasa` | रस | ra-sa | essence, soup: each block picks its own format | (ours) | your budget |

| Word | Meaning |
|---|---|
| `quant(t, "chatur")` | the values after quantization in that format |
| `rasa(t, 4.5, 1)` | each block of 32 picks dvi, tri, chatur or ashta so the whole meets 4.5 bits per weight with the least error |
| `rasa(t, 4.5, imp)` | the same, weighing each value's error by `imp` (how much it matters), so important weights get more bits |
| `bits(q)`, `fmt(q)` | bits per weight really used (scales and tags included), the format's name |

Measured on 65,536 heavy-tailed weights at 4.5 bits: chatur 19.5 dB, chatur~ 19.85 dB, rasa
20.87 dB (27% less error); with importance weights the weighted error is 41% below chatur.

## Text, lists and .rite scripts

| Word | Meaning |
|---|---|
| `[a, b]` | a list of any values (only numbers: a tensor) |
| `rep x in xs { }` | once for each item of a list, number of a tensor or character of a text |
| `split lines trim find cut starts ends val` | text words (every file); `cut` never splits a letter (a cut point inside one moves back to its start) |
| `ank(t, i)` | the byte at i as a number, -1 outside the text: the primitive the text words in `std/kut.xa` are written on |
| `push jod sort glue seed rand` | list words (every file); `xs <- push(xs, v)` adds in place; `jod(a, b)` (जोड़, join) a new list: the items of a, then of b |
| `.rite` | a script file: the only kind that may use system words |
| `cmd cmdin cmds` | run a program, run it in a folder, run many at once |
| `xcheck xrun xtest` | check, run or test a file inside the script: no program start |
| `--grip` | prints each junction barrier's friction f = μN after a script |
| `fread fwrite files exists nest env now args bye` | files, environment, time, the script's words, the exit code |

Every word with an example: [rite.lore](rite.lore). A system word outside a `.rite` is X0303.

## A whole file

```xampl
# examples/area.xampl: memories, choices, a loop and proofs
rem "std/nn"

#: area of a rectangle
mem area(w: num, h: num) -> num {
    ^ w * h
}

total := 0
rep i in 1..4 { total <- total + area(i, 2) }
on total > 10 { say("big:", total) } el { say("small:", total) }

pro "area" { ok area(2, 3) == 6 }
pro "relu from std/nn" { ok relu(-1) == 0 }
```

*Why "ank":* अङ्क (aṅka), a mark, a number, a digit: the number that one byte of a text is.
*Why "kut":* `std/kut.xa`, from कूट (kūṭa), a heap, the core: the text words written in Xampl itself.
