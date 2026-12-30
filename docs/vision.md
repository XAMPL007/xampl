<!-- lore 1 -->
# Xampl's vision: code as memory

<!-- docs/vision.lore: the owner's first idea for Xampl, kept as the direction; what is built is in core.lore, STATUS.md and WORDS.md. -->

Xampl began as one idea: code is memory. A function is remembered by its meaning, recalled by
intent, grows vivid when it is used, and fades but is never lost. This page keeps that idea and the
first design. The rules that are built and tested today are in [core.lore](core.lore), every word
in [WORDS.md](WORDS.md), and what is done in [STATUS.md](STATUS.md).

## The ideas

1. Code as memory. Functions are not files you must remember. Each is stored in the Recall
   Store by its meaning, signature, code and fingerprint (hash). You recall code by intent.
2. Recall in layers. A recall shows the gist first, then deeper layers on request:
   `1 meaning → 2 signature → 3 code → 4 tests + history`.
3. Vividness tiers. Each function has a memory strength (how often and how recently it is
   used). Unused code fades back to faint, but is never lost (tiers in the table below).
4. Consolidation. In quiet time: compile tomorrow's hot paths, merge duplicates, drop unused
   compiled copies, snapshot the memory into git.
5. Built-in AI math. Math Blood lacks (exp, ln, pow, trig, tanh, sigmoid, softmax, KL) and
   quantization formats (ashta, sama, chatur, tri, dvi, rasa) are part of the language.
6. Safe by default. Code may not touch files, network, screen or processes unless the caller
   grants that capability. Cking-written code runs with no grants unless the owner allows.
7. Git link. Every saved memory records the git commit it came from; checks (tests) must pass
   before a memory is committed; the Recall Store snapshots into git, so history and rollback are free.

| Tier | Strength | Form |
|---|---|---|
| faint | rarely used | compact bytes, interpreted on recall |
| clear | in regular use | parsed tree kept in RAM, interpreted |
| vivid | hot | compiled to native fast loops, later GPU |

## The Recall Store (designed, not built yet)

| Part | Design |
|---|---|
| Memory log | append-only file of records `{hash, name, meaning, signature, code, tests, commit, time}`; never rewritten |
| Fingerprint index | memory-mapped hash table, 32-byte hash → log offset (`std.MmapTable`) |
| Meaning index | keyword + fuzzy match over name/meaning/signature; embeddings later |
| Strength | use counts and last-use time, kept in RAM, flushed periodically |
| Hot cache | parsed trees and compiled code for clear/vivid memories |
| Safety | self-check on every write; append-only so old memories cannot be damaged |

Commands: `xampl run F`, `xampl test F`, `xampl remember F` (store its functions), `xampl recall "intent" [--deeper N]`.

## The first roadmap (2026)

- v0 (done): lexer, parser, interpreter, math + quant library, tests, `run`/`test`. Still open: Recall Store v0 + `remember`/`recall`, strength counters, git commit link.
- v1: type checker, clear errors, capabilities, vivid tier (compile hot functions via Blood), consolidation pass, VS Code syntax colours.
- v2: GPU tensor backend, Cking writes/recalls its own Xampl skills.
- v3: packages, language server, formatter.
