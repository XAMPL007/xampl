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
| `xcheck(p)`, `xrun(p)`, `xtest(p)` | `xampl check`, `run` or `test` done inside this program, with no new program started: a result like `cmd`'s (the program run gets no system words) |
| `fread(p)`, `fwrite(p, t)` | a file's text; writes text to a file |
| `files(dir, ending)` | the files in `dir` whose names end with `ending`, sorted |
| `exists(p)` | is there a file or folder at `p` |
| `nest(p)` | makes folder `p` and any missing folders above it; true when it is there |
| `env(name)` | an environment value, or `""` |
| `now()` | milliseconds (for timing) |
| `args()` | the words after the script's name on the command line |
| `bye(code)` | ends the script with this exit code |
| `serve(host, port)`, `port(l)` | listen for connections (`"127.0.0.1"` = this PC only; port 0 = any free one); the port it got |
| `wait(l)`, `link(host, port)` | the next connection to a listener; connect to a server (names are looked up) |
| `send(c, t)`, `recv(c)`, `shut(c)` | send text; what has arrived (up to 64 KB, `""` when closed); close |

A system word in any other file stops with X0303.

## Grip: friction at junction barriers (f = μN)

Every system word crosses a junction barrier: from the script into a new program, into a file,
into a folder. Like friction between two surfaces, each crossing costs f = μN: μ is how rough the
barrier is (ms per crossing) and N is how many crossings press through it. `--grip` prints the
table after the script ends, the costliest barrier first:

```text
bin/xampl --grip tools/conform.rite
grip (f = μN)        N     μs cold ms   μk warm ms   f ms     bad
  program batch      10         12.0         17.6    170.6      0%
  inside check       26          0.5          0.4     10.3      0%
  inside run         26          0.2          0.1      3.1      0%
```

- μs (cold, static friction) is the first crossing; μk (warm, moving friction) is the mean of the
  rest. Starting costs more than keeping going: a cold program start is ~47 ms on Windows.
- Lower N: cross fewer times. `cmds` starts many programs side by side (~7 ms each).
- Lower μ: smooth the barrier. `xcheck`, `xrun` and `xtest` stay inside: 0.1 to 0.5 ms each.
- Grip also holds: a barrier is where bad input is stopped (`bad` counts failed crossings). A
  separate program is the strongest barrier, since a crash stays inside it, so the tools take
  `--apart` to run every file in its own program again when that matters more than speed.

The repo's tools went from 8.8 s (bash) to 0.9 s (`.rite` with `cmds`) to 0.5 s (inside).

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
| `sort(xs)` | in order: numbers by size, then texts, then other values (kept in their order) |
| `glue(xs, sep)` | the items as one text, `sep` between them |
| `seed(n)`, `rand(n)` | a random whole number from 0 to n-1; the same seed gives the same numbers |
| `keys(p)`, `has(p, k)`, `drop(p, k)` | a kosh's keys in order; is key k there; the kosh without k |
| `json(v)`, `unjson(t)` | a value as JSON text; JSON text back as a value (objects become koshes) |
| `low(t)`, `mudra(t)` | lower-case text; a 64-bit fingerprint (मुद्रा, seal) as 16 hex digits |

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
