<!-- lore 1 -->
# conformance: the tests every Xampl must pass

<!-- conformance/README.lore: what this folder is and how its files say what they expect. -->

Every rule of [core.lore](../docs/core.lore) has at least one file here. An implementation of
Xampl (the boot engine, the native compiler, later the self-hosted compiler and the C output) is
correct when `bin/xampl tools/conform.rite` passes on all of them.

A file says what it expects in lines that start with `#!`:

| Line | Means |
|---|---|
| `#! err X0205 4` | `xampl check` must report this code on this line (list every error) |
| `#! out text` | `xampl run` must print this line (in order, all lines) |
| `#! stop X0400` | `xampl run` must stop with this code |
| `#! native` | `xampl build` must work and its program must print the same as `xampl run` |

A file with no `err` or `stop` line must check clean, and its proofs must all pass under
`xampl test`.
