# AGENTS.md: writing Xampl (for AI coding agents)

<!-- AGENTS.md: the complete Xampl language card, so an AI agent can write correct Xampl without guessing. -->

Xampl is small on purpose: everything an agent needs is on this page. Xampl has its own short
words (`mem`, `on`, `rep`, `pro`, `:=`, `<-`, `^` ...); every word is explained in
[docs/WORDS.md](docs/WORDS.md). Do not write words from other languages (`fn`, `if`, `let`, `=`).
Files end in `.xampl`. Workflow for agents: write, run `xampl check FILE --json` (every mistake at
once, nothing runs), fix, then `xampl test FILE --json` (exits 0 only if every test passes).
`xampl guide` prints this page.

## Commands

| Command | What it does |
|---|---|
| `xampl check FILE.xampl [--json]` | find every mistake without running: syntax, unknown names, wrong number of values, misspelled functions, literal type clashes, a value of a sure kind given for a typed parameter or from a memory with a result type. Shapes: number lists of sure, different lengths in `+ - * / %` or `dot` (literals, memory locals whose every `:=`/`<-` agrees) are reported before running, in run's words (`tensor sizes differ: 3 vs 2`). `mm(a, b, n)` with sure lengths and a written n too (`mm: sizes differ: ...`), and its answer's length is known for later checks. Re-checks only the parts that changed since the last check (`--no-cache` reads everything, `--time` shows how long) |
| `xampl run FILE.xampl [--json] [--interp] [--strict]` | run it (`--strict`, before FILE: keep every promise, see below; always the interpreter). A program the native writer takes is built once (kept by a fingerprint of its source) and run natively, printing all at the end; anything else, and any run that stops, goes to the interpreter (every feature), so the output and errors are the same. `--interp` (or `XAMPL_INTERP=1`) always uses the interpreter |
| `xampl test FILE.xampl [--json]` | run and execute `pro` blocks; prints `pass` / `FAIL` lines, then `tests: N passed, M failed` |
| `xampl build FILE.xampl [-o OUT.exe]` | compile to a native Windows program (subset, see below) |
| `xampl build --test FILE.xampl` | native build that runs the `pro` blocks |
| `xampl fix FILE [--show]` | ready edits (written in Xampl, `tools/fix.rite`): each mistake check finds that has one sure answer becomes an edit `{line, col, old, new, why}`: a misspelt name with a `did you mean` (2 letters or more) `<-` on a name never kept (becomes `:=`) and a whole line `push(xs, v)` / `sort(xs)` whose value is thrown away (X0208, becomes `xs <- push(xs, v)`). `--show` prints the edits as json and writes nothing (for an AI or editor to apply in one step); without it they are made in FILE, only where the old text stands at its place, and check runs again up to 5 rounds |
| `xampl run --krama FILE` | krama (क्रम, order): the results a pure memory remembers are kept on disk between runs (in the XAMPL_CACHE folder, else LOCALAPPDATA/xampl/cache, as krama/HASH.txt, one file per program path), keyed by a fingerprint of the memory and every memory it can call, so a later run answers at once and any change to that code drops the old answers (tests/krama.rite). Only values that read back as the very same value are kept (at most 100000) |
| `xampl sanket FILE [--back]` | Sanket (संकेत, signal), the dense machine form of a program for AI-to-AI and AI-to-compiler exchange (written in Xampl, `rem "std/sanket"`: `sanket(t)`, `sanket_back(s)`): a first line `~` and the names used twice or more, then the tokens with no space unless two would read as one, line breaks kept, comments and notes left out, listed names as `~0 ~1 ...`. Back gives exactly the same tokens (tests/sanket.rite: every repo file, about 54% of the bytes). `xampl run`, `check` and `build` read a Sanket file directly (a file starting with `~`; its errors name the dense file's lines); reading it is as fast as reading the text (measured: equal, not faster) |
| `xampl lsp` | the editor helper (written in Xampl, `tools/lsp.rite`): an editor starts it and speaks the language-server protocol over stdin/stdout; it reports every mistake check finds as you type (line and column) and lays the file out (formatting, std/fmt). Nothing leaves the computer |
| `xampl rasa` | the try-it-now prompt (written in Xampl, `tools/rasa.rite`): type a line; a value (`2 + 3`, `f(4)`) shows, a statement (`:=`, `<-`, `mem`, `on`, `rep` ...) is kept for later lines; a block is read until its brackets close; `:show :drop :clear`, `bye` ends. Reads lines with `sun()` (a `.rite` word: one line from the keyboard or a pipe, nil at the end) |
| `xampl fmt [--check] FILE_OR_FOLDER...` | lay out .xa .xampl .rite files the one way (4 spaces per open `{ ( [`, no spaces at line ends, one empty line at most, LF); only space changes, never the code; `--check` writes nothing and exits 1 when a file would change. Written in Xampl: `tools/fmt.rite` over `rem "std/fmt"` (`fmt_text`) |
| `xampl tokens FILE [--time]` | the reader's tokens, one `kind start end line` a line (`--time`: best of 9 lexes in µs). `rem "std/pada"`: the same reader written in Xampl (`pada(t)`, `pada_text(t)`), proven token for token by tests/pada.rite; it replaces the Blood reader only once it is faster |
| `xampl speed FILE.xampl` | measure reading + checking speed (lines per second, one core and all cores) |
| `xampl guide` / `xampl version` | this page / the version |

Errors look like `error X0200: line 7: unknown name 'count' (did you mean 'cont'?)` (exit code 1).
An error also names the column (letters from the line's start, from 1): `error X0100: line 2,
col 7: unexpected ','`; for check and run errors it is where the name quoted in the message stands; in `--json` it is `"col"` (0 when not known).
Proof failures look like `  FAIL  <proof name>: line N: message`.

### JSON (`--json`)

```json
check: {"ok":false,"errors":[{"code":"X0202","file":"a.xampl","line":3,"col":1,"message":"unknown function 'sy'","hint":"did you mean 'say'?"}]}
run:   {"ok":true,"output":["line printed", "..."],"error":null}
test:  {"ok":false,"output":[...],"passed":1,"failed":1,"tests":[{"name":"t","ok":false,"error":{...}}],"error":null}
```

Check mistakes name a column (from 1, in letters; 0 only where none is known yet): a quoted name's place, or the operator, sign
or called memory it is about. A word from another language (`import print return if def while let
try None ...`) gets Xampl's own way as its hint (`rem`, `say`, `^`, `on`, `mem`, `rep`, `:=`, `bach`, `nil`); so do `and or x++ x += 1 // 'a' f".." el if` and methods (`xs.append(v)`, `t.length`: Xampl has no methods, words take the value first: `push(xs, v)`, `len(t)`).

### Error codes

| Code | Meaning | Code | Meaning |
|---|---|---|---|
| X0001 | unexpected character (also a lone `=`) | X0201 | changed with `<-` but never kept with `:=` |
| X0002 | text never closed | X0202 | unknown function |
| X0003 | bad number | X0203 | wrong number of values in a call |
| X0005 | cannot read file | X0205 | memory defined twice |
| X0006 | module not found | X0300 | wrong type |
| X0100 | syntax: expected something else | X0301 | called something that is not a function |
| X0101 | syntax: unexpected token | X0302 | operator not valid for these values |
| X0102 | block never closed | X0400 | division by zero |
| X0103 | `pro` or `rem` needs a quoted name | X0401 | index outside the tensor |
| X0104 | `mem` inside a block (top level only) | X0204 | `^` outside a memory (native) |
| X0200 | unknown name | X0402 | `ok` failed |
| X0208 | a call of `push jod drop sort trim low` as a whole line: its new value is thrown away (write `xs <- push(xs, v)`) | | |
| X0500 | not available in native builds yet | X0403 / X0404 | loop / recursion limit |
| X0910 | a promise (`pro NAME(..) -> r`) is broken | X0407 | a value outside what a word takes (`rand(0)`, zero modulus, no inverse) |
| X0303 / X0304 | system word outside `.rite` / `guard` refused | X0700 | your own `dosh`, or a size cap |
| X0800 / X0801 / X0802 | network / `unjson` / the system failed (not written, not started) | X0999 | engine fault (a check inside Xampl failed; report it) |

## Files

`.xa` source (short name), `.xampl` source (always accepted), `.halo` proof files, `.lore` docs,
`.rite` scripts (the only files that may use system words; run with `xampl FILE.rite args...`;
`xampl --grip FILE.rite` prints each junction's friction, f = μN, see docs/rite.lore).
A `.lore` is strict Markdown whose ```` ```xampl ```` blocks are real code: `xampl test x.lore`
runs them (```` ```xampl sketch ```` blocks are shown only). `xampl lore check|toc|md FILE.lore`.
The core rules: `docs/core.lore`. The tests every implementation must pass: `conformance/`.

## Syntax

```xampl
# comment
x := 1.5                    # keep a new value (required before use)
name: str := "Cking"        # optional type: num, str, bool, kot, tensor, u256
x <- x + 1                  # change a kept value
t[0] <- 5                   # change one part in place (lists, tensors, koshes; nests: g[1][0])
p := {x: 1, "a b": 2}       # kosh: a store of keys and values (records too)
p.x <- p.x + 1              # p.x is p["x"]; a missing key gives nil
bach { risky() } or e { say(e.code, e.line, e.msg) }   # catch an error and go on
dosh("bad input")           # raise your own error (X0700)

#: area of a rectangle      (the meaning of the next memory)
mem area(w: num, h: num) -> num {   # types on parameters/result are optional
    ^ w * h                 # give back
}

on x > 2 { say("big") } or x > 1 { say("mid") } el { say("small") }
rep x < 10 { x <- x + 1 }   # repeat while true
rep i in 0..5 { say(i) }    # 0,1,2,3,4 (end excluded)

pro "area works" {
    ok area(2, 3) == 6
}

pro area(w, h) -> r {       # a promise about every call of area (its values, its result r)
    ok r == w * h           # kept after each call by xampl test and xampl run --strict
}
```
- A promise (`pro NAME(a, b) -> r { ok ... }`) names each value of memory NAME and its result.
  `xampl test` and `xampl run --strict` check it after every call (not from inside a promise);
  a broken one stops with the call as it happened: `X0910 ... area(10, 1) gave -1, assertion
  failed at line 6`. A plain run and a native build skip promises (no cost); a native `build --test` refuses them (X0500), so `xampl test` is where they are kept. `check` knows the
  names and that NAME is a memory taking that many values.

- Values: numbers (64-bit float), text `"..."` (escapes `\n \t \" \\`), `true`/`false`, `nil`, tensors `[1, 2, 3]`, lists `["a", 1]`, koshes `{x: 1}`,
  `u256` exact 256-bit whole numbers (`u256("0xff")`; `+ - *` wrap at 2^256, `/ %` exact; under `xampl test` and `run --strict` every u256 `*` and `mulmod` is looked at twice by its remainders mod 9 and mod 2^64 - 1, casting out nines, and stops if they disagree),
  `kot` four-valued truth: `true false both none` (`ok` fails on `both`/`none`).
- Operators, low to high: `||` `&&` `== !=` `< <= > >=` `+ -` `* / %` then unary `-` `!`.
- `+` joins text when either side is text: `"n=" + 5` gives `"n=5"`.
- `%` is floored modulo: `-7 % 3 == 2`. Division or `%` by zero is an error.
- Memories see and can change top-level values. Memories may be used before their definition.
  Memories are only written at the top level.
- Tensor math is element-wise: `[1, 2] * 2 + 1 == [3, 5]`; index with `t[i]` (0-based).
- No semicolons needed. No classes.
- Seals: every native exe carries a seal (`mudra`) of its source; `xampl mudra EXE` prints it,
  `xampl mudra EXE FILE` says whether FILE (and its modules) is what it was built from.
  `xampl pe EXE` shows its armour: ASLR, high-entropy addresses, NX, no written-and-run section.
- Modules: `rem "std/nn"` at the top loads `std/nn.xampl` (searched next to the file, in parent
  folders, in `XAMPL_HOME`, then the current folder). Only its memories and top-level values come in.
  The path stays inside the project: no `..`, drive letter, leading `/` or `\` (else X0007).

## Cases, sut, roles, in

```
mem fib(0) -> num { ^ 0 }                    # a case for a fixed value (or a range 1..5)
mem fib(n: num) -> num { ^ fib(n - 1) + fib(n - 2) }
mem sign(x: num) on x > 0 -> str { ^ "+" }   # a guard; the most specific fitting case wins,
                                             # among equally specific ones the later one
sut debug { mem log(t: str) { say(t) } }     # every mem inside also needs debug
area(h: 3, w: 2)                             # values by role
ok 5 in 0..10                                # in: range (end not included), tensor, text
```
Cases, guards, sut and roles are native too (a role value that must be worked out out of order, or roles for a memory with cases, still needs `xampl run`).

## Built-in memories

| Group | Functions |
|---|---|
| Output | `say(a, b, ...)` (space separated), `str(x)` |
| Math (numbers or tensors) | `sqrt abs exp ln log2 floor round sin cos tanh sigmoid` |
| Math (two numbers) | `pow(x, y) min(a, b) max(a, b)` |
| Constants | `PI E EPS` |
| Tensors | `len sum mean var std norm dot argmax softmax zeros(n) at(t, i) randn(n, seed)` |
| Ganita | `mm(a, b, n)`: matrix a (m x k, rows one after another) times b (k x n) gives m x n; AVX2 4 columns at once, rows over all cores; each answer is s + a*b in k order (no fusing), the same bits on any number of cores and in a native build (std/kut.xa) |
| Quality | `mse(a, b) maxerr(a, b) kl(p, q)` |
| Standard library | `rem "std/nn"`: relu gelu silu cosine rms · `rem "std/quality"`: snr_db effective_bits wasted_bits · `rem "std/path"`: path_join path_base path_dir path_ext path_clean path_abs · `rem "std/date"`: date_days(y, m, d) date_of(n) → [y, m, d] date_week(n) (0 Mon) date_leap date_month_days date_text(t) date_read(t) (nil if not a real date; local now = kal()[0] + kal()[1]) · `rem "std/rupa"`: text patterns with holes: rupa(p, t) (whole text → catches or nil), rupa_all, rupa_has; holes {num} (caught as a number) {digits} {word} {letters} {space} {one} {any} {rest}, {{ }} for braces · `rem "std/csv"`: csv_rows(t) csv_text(rows) csv_field(v) (quotes, "", line breaks in fields) · `rem "std/sha256"`: `sha256(t)` the 64 hex letters of the SHA-256 of t's bytes, `sha256_bytes(bs)` · `rem "std/shamir"`: `shamir_split(bs, k, n)` a secret (bytes) in n shares, any k give it back, fewer tell nothing (GF(256), random part from guptbytes), `shamir_join(shares)`, `shamir_hex shamir_unhex`; each share `sh1-K-X-HEX-CHECK` carries a SHA-256 check (catches damage and mix-ups, not forgery) · `rem "std/shamir256"`: `shamir_split_big(s, k, n)` / `shamir_join_big(shares)` one u256 below the secp256k1 prime, over the field mod p (shares `sh2-...`; not native, u256) · `rem "std/kavach"`: `tulya(a, b)` equal texts in a time that does not show where they differ (keys, tokens) |
| u256 | `u256(x)` from num or text (decimal, `0x`, `0b`), `band bor bxor shl shr gcd inv ncr` (2 values), `bnot ones tz blen pnext hex idx` (1 value), `mulmod powmod kut pat` (3 values) |
| 32-bit words | `and32 or32 xor32 shl32 shr32 rotr32` (2 values), `not32` (1): on plain whole numbers taken mod 2^32, answers 0..2^32-1 (hashes, checksums) |
| kot | `kot(x)`, `join(a, b)`, `meet(a, b)`, constants `both none` |
| Text | `json(v) unjson(t) low(t)` (escapes `\n \t \r \0`), `mudra(v)` (the 64-bit FNV-1a fingerprint of v's text, 16 hex digits), `split(t, sep) lines(t) trim(t) find(t, s) cut(t, a, b) starts(t, p) ends(t, p) val(t) ank(t, i)` (`cut` never splits a letter; `ank` is the byte at i, -1 outside) |
| Kosh | `{x: 1}`, `p.x`, `p["k"]`, `keys(p) has(p, k) drop(p, k) len`, `rep k in p {}` (keys in first-set order) |
| Kinds | `kind(x)` the kind as text, in the words stops use: `nil num bool str list tensor kosh u256 kot fn` (`[]` and lists of numbers are tensors; a push of anything else makes a list) |
| Lists | `["a", 1]` any values; `push(xs, v) jod(a, b) sort(xs) glue(xs, sep) len xs[i] in` (`jod`, जोड़ join: the items of a then of b, a new list; `+` on lists is tensor math, not joining), `rep x in xs {}`; `seed(n) rand(n)` (repeatable, for tests), `guptbytes(n)` n bytes 0..255 from the system's secure random source (for keys and secrets; native too, by rand_s) |
| System (`.rite` only, else X0303) | `cmd(argv)` → `[code, out, err, ms]`, `cmdin(dir, argv)`, `cmds(list)` (parallel), `xcheck(p) xrun(p) xtest(p)` (inside, no new program), `serve(host, port) port(l) wait(l) link(host, port) send(c, t) recv(c) recv(c, ms) shut(c)` (network; `recv(c, ms)` gives nil when nothing came in ms; `rem "std/web"` for HTTP: `ask answer fetch`, with caps WEB_HEAD_MAX WEB_BODY_MAX WEB_WAIT_MS and `why`; `web_file(c, root, path, kind)` answers with a file from under root only (403 for `..`, `\`, `:`, `%`, empty parts; 404 when missing), `web_path(root, path)` the file or nil; a run holds at most 512 network handles open at once, past that `serve wait link` stop with X0700), `fread fwrite files(dir, ending) exists nest(dir) env now() args() bye(code)`, `finfo(p)` → `[kind, bytes, changed secs]` or nil, `fdel(p)` (a file or an empty folder), `fmove(a, b)`, `rem "std/fs"`: fs_walk fs_dirs fs_size fs_time fs_bytes fs_add fs_copy fs_copy_tree fs_drop_tree fs_newer run_out run_lines run_all_ok, `kal()` → `[seconds since 1970 UTC, zone offset seconds]`, `sun()` one line typed or piped in (nil at the end), `sun(n)` the next n bytes; `guard(dirs, progs, net)` limits the rest of the script to those folders, programs and (net true) the network, and a later guard can only narrow (X0304); `gupt(t)` marks t secret and the run prints it as `[gupt]` everywhere (say, errors, json), as it does env values whose names hold key/token/secret/pass/pwd/auth |
| Quantization | `quant(t, fmt)` with fmt `"ashta"/"q8_0" "sama"/"q4_0" "chatur"/"nf4" "tri"/"int3" "dvi"/"int2" "ardha"/"bf16"` (both names work; add `~` or `+` for a fitted scale: `"chatur~"`), `rasa(t, bits, imp)` mixed formats per block to a bit budget (`imp` a tensor of importance or `1`), `bits(q)`, `fmt(q)` |

`round` is half away from zero. `randn(n, seed)` is repeatable for the same seed (a whole seed 0..2^53; native builds give the very same numbers).
`quant` returns the dequantized values, so `mse(w, quant(w, "q4_0"))` is the error of that format.

## Native builds (`xampl build`)

Supported: numbers, bools, text, `nil`, `:=`/`<-`, memories, recursion, top-level values,
`on/or/el`, `rep` (over ranges, lists, a kosh's keys, a text's letters), the math built-ins,
`say str len seed rand`, `ok`, `pro`, `dosh`, `in`, lists (`[a, b]`, `xs[i]`, `t[i] <- v`, `push`, nested,
mixed values too) and koshes (`{k: v}`, `p.k`, `p[k]`, `p.a.b <- v`, `keys has drop`, `==`).
A value whose kind is known only while running (a mixed list, a name given a number and then a
text, `nil`) lives in a box and is checked when used: `left side of + should be a number but is
str`. `xs <- push(xs, v)` and `p.k <- v` change in place when no other name shares the value;
otherwise it is copied first, the same as `xampl run`.
Words written in Xampl (`std/kut.xa`), taken into a build only when used: `split lines trim find
starts ends glue jod sort low val json unjson`, the list numbers (`sum mean var std norm argmax dot
softmax mse maxerr kl zeros`), the math core (`exp ln log2 sin cos pow tanh sigmoid`, the same
digits as `xampl run`) and the kosh words. They stand on a few primitives: `ank(t, i)` (the byte at
i, -1 outside), `cut(t, a, b)`, and inside std/kut.xa `kut_raw kut_mk kut_kind kut_list
kut_strtod kut_chr`. A memory called with other types than before gets its own copy for those
types. `s <- s + x` (and `s <- s + a + b + ...`) adds onto s in place when no other name shares it.
Tensor math is native: `[1, 2] + 1`, `2 * xs`, `xs * ys` (one size), `-xs`, the one-value math words on a tensor (`abs(xs)`, `exp(xs)`); so is `xs == ys`. Not yet native (use
`xampl run`): ordering lists (`<`), quantization (`quant rasa`), the `u256` word `kut` (it can give `nil`) and a `u256` kept with other kinds (a mixed list, an untyped memory; `u256(x)`, `+ - * / %`, orders, showing, `band bor bxor bnot shl shr ones tz blen pnext hex`, `mulmod powmod gcd inv` and `ncr pat idx` are native), `kot` (`join meet both none`), and system words. A stop inside
a std/kut.xa word names that word's line, not the caller's.

A memory that is pure (no `say`, no top-level values, no `ok`) and calls itself more
than once is remembered automatically: identical results, repeated work skipped. A memory written
as cases is remembered too when every case (fixed values, guards, bodies) is pure: `fib(0)`,
`fib(1)`, `fib(n)` gives fib(90) at once, run and native.

## Rules of thumb for agents

1. Put a `pro` block next to every memory you write; run `xampl check --json`, then `xampl test --json`.
2. Keep with `:=` before changing with `<-`; a name kept twice in the same block replaces the first.
3. Keep a variable's type the same everywhere (native builds reject `num` here and `str` there).
4. For speed, write the hot memory pure (inputs in, result out) and build it native.
5. Start each memory with a `#:` meaning line; it is how code is found later.
