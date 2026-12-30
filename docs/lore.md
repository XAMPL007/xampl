<!-- lore 1 -->
# .lore: Xampl's own document files

<!-- docs/lore.lore: the rules of .lore files, why they exist, and the commands that read them. -->

A `.lore` file is a document written in a strict form of Markdown. Three promises:

1. **Compatible.** Every `.lore` is also a valid `.md` file and shows the same in GitHub, editors
   and any Markdown viewer. `xampl lore md` writes the `.md` copy for places that only know `.md`.
2. **Fast.** Each line's kind is known from its first bytes, so a `.lore` is read in one pass
   with no going back. Markdown in general needs many passes and guesses (lazy lines, underlined
   headings, indented code, raw HTML); `.lore` leaves those out. `docs/core.lore` (258 lines)
   reads in about 35 microseconds.
3. **Alive.** Its ```` ```xampl ```` code blocks are real Xampl. `xampl check`, `xampl test` and
   `xampl run` accept a `.lore` file and run only those blocks, with the same line numbers, so an
   example in the docs can never go out of date without a failing proof.

*Why "lore":* the knowledge of a people, passed on: the part of Xampl that teaches.

## Rules

| A line that starts with | Is |
|---|---|
| `<!-- lore 1 -->` | line 1 of every `.lore` (shows nothing in Markdown) |
| `#` to `####`, then a space | a heading |
| `- ` | a list item; `  - ` is one level deeper (two spaces a level) |
| `1. ` | a numbered item |
| spaces, inside a list | the list item goes on |
| `> ` | a note |
| `\|` and ends with `\|` | a table row |
| ```` ```word ```` | a code block, until ```` ``` ```` alone on a line |
| `<!--` and ends with `-->` | a comment on one line |
| `---`, after an empty line | a rule line |
| anything else | text |

Not allowed, each with an X0600 error that says what to write instead:

- tabs (use spaces)
- `*` or `+` list items (use `- `)
- underlined headings with `===` or `---` (use `#`)
- indented code (use a code block)
- raw HTML other than one-line comments
- a code block without a word after ```` ``` ````
- a heading deeper than `####`, or ending with `#`

## Code blocks

- ```` ```xampl ````: real Xampl. All such blocks of one file form one program, in order.
- ```` ```xampl sketch ````: Xampl shown as an example but not run (a part, or a deliberate mistake).
- Any other word (```` ```text ````, ```` ```bash ````): shown only.

```xampl
#: twice a number (a real block: the proof below runs with `xampl test docs/lore.lore`)
mem twice(n: num) -> num { ^ 2 * n }

pro "lore: code blocks run" {
    ok twice(21) == 42
}
```

```xampl sketch
x = 1        # a sketch may hold a mistake to show it; this one is X0001
```

## Commands

```text
xampl lore check FILE.lore     the rules, then `xampl check` on the code blocks
xampl lore toc FILE.lore       the headings with their line numbers
xampl lore md FILE.lore        write FILE.md (the same text; .lore is already Markdown)
xampl test FILE.lore           run the proofs in the code blocks
```
