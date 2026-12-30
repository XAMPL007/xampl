<!-- lore 1 -->
# .rite: Xampl's own script files

<!-- docs/rite.lore: .rite scripts, the system words only they may use, and the text and list words every file may use. -->

A `.rite` file is a script: the steps of a task, done in order. It is ordinary Xampl with one
difference: only a `.rite` may use the **system words** (run programs, read and write files, read
the environment). An ordinary program can never start a program or write a file, so running
someone's `.xa` stays safe.

Every tool of the Xampl repo is a `.rite`: `tools/build.rite`, `test.rite`, `conform.rite`,
`gate.rite`, `fuzz.rite` and `dist.rite`. They replaced the bash and Python tools and are much
faster on Windows, because many steps run inside one `xampl` and `cmds` runs programs side by
side: the whole test suite went from 8.8 s (bash) to 0.9 s.

```text
bin/xampl tools/test.rite              run a script (or: bin/xampl run tools/test.rite)
bin/xampl tools/fuzz.rite read 800 5   words after the file are the script's args()
```

*Why "rite":* a rite is a set of steps done in order.

## System words (.rite only)

| Word | Gives |
|---|---|
| `cmd(argv)` | runs a program: `[exit code, output, error output, milliseconds]` |
| `cmdin(dir, argv)` | the same, run inside folder `dir` |
| `cmds(list)` | runs many programs at once (one argv each): a list of results like `cmd`'s |
| `fread(p)`, `fwrite(p, t)` | a file's text; writes text to a file |
| `files(dir, ending)` | the files in `dir` whose names end with `ending`, sorted |
| `exists(p)` | is there a readable file at `p` |
| `env(name)` | an environment value, or `""` |
| `now()` | milliseconds (for timing) |
| `args()` | the words after the script's name on the command line |
| `bye(code)` | ends the script with this exit code |

A system word in any other file stops with X0303.

## Text and list words (every file)

| Word | Gives |
|---|---|
| `split(t, sep)` | the pieces of `t`; with `" "` runs of spaces count as one |
| `lines(t)` | the lines of `t` (LF or CRLF) |
| `trim(t)` | `t` without spaces and new lines at both ends |
| `find(t, s)` | where `s` first starts in `t`, or `-1` |
| `cut(t, a, b)` | the part of `t` from byte `a` up to `b` |
| `starts(t, p)`, `ends(t, p)` | does `t` start or end with `p` |
| `val(t)` | the number written in `t`, or `nil` |
| `push(xs, v)` | `xs` with `v` added at the end (`xs <- push(xs, v)` adds in place) |
| `sort(xs)` | numbers or texts in order |
| `glue(xs, sep)` | the items as one text, `sep` between them |
| `seed(n)`, `rand(n)` | a random whole number from 0 to n-1; the same seed gives the same numbers |

A list holds any values: `["a", 1, true]`. A list of only numbers is a tensor. Lists work with
`len`, `xs[i]`, `in`, `==` and `rep x in xs { }`, which also walks a tensor's numbers or a text's
characters.

```xampl
#: the words of a line, without the empty ones
mem words(t: str) { ^ split(trim(t), " ") }

pro "rite: text and list words" {
    ws := words("  red  green blue ")
    ok len(ws) == 3 && ws[1] == "green"
    ok glue(sort(ws), ",") == "blue,green,red"
    ok find("hello", "ll") == 2 && cut("hello", 1, 3) == "el"
    ok starts("xampl", "xa") && ends("xampl", "pl") && val(" 2.5 ") == 2.5
    xs := []
    rep i in 0..3 { xs <- push(xs, i * i) }
    ok xs == [0, 1, 4]
    n := 0
    rep w in ws { n <- n + len(w) }
    ok n == 12
    seed(7)
    a := rand(100)
    seed(7)
    ok rand(100) == a
}
```
