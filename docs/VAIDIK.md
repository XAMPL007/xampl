# VAIDIK.md: ideas from Vedic logic and mathematics in Xampl

<!-- docs/VAIDIK.md: which ideas Xampl takes from Indian grammar, logic and mathematics, how each became a part of Xampl, and where the ideas come from. -->

Xampl takes **ideas**, never text, from the Indian traditions of grammar (Pāṇini), logic (Nyāya,
Jaina, Buddhist, Mīmāṃsā) and mathematics (Piṅgala, Āryabhaṭa, Bhāskara, the Kerala school).
Each idea is reshaped in Xampl's own words and must earn its place: a clearer way to say
something, or measured speed.

Status: ✅ built and proved (`tests/vaidik.xampl`) · 🔜 planned

## Truth

### ✅ Catuṣkoṭi: four corners of truth → `kot`

The catuṣkoṭi says a statement can be true, false, both, or neither. Modern logicians (Belnap; Priest
and Garfield for the catuṣkoṭi) read these as four values for reasoning with information from
several sources: "both" when sources disagree, "neither" when none says anything. A contradiction
then stays contained instead of making everything true.

In Xampl: the type `kot` with values `true`, `false`, `both`, `none`. A kot is two bits
(told-true, told-false), so `&&`, `||` and `!` are one or two machine instructions. `join(a, b)`
puts evidence together (`join(true, false) == both`), `meet(a, b)` keeps only what both say
(`meet(true, false) == none`). `on` runs only on a plain `true`; `ok both` and `ok none` fail with
"contradiction" and "unknown". Plain `bool` mixes in.

### 🔜 Saptabhaṅgī (seven views), Abhāva (kinds of absence)

A report of a value's stance in each context; and `nil` that says which kind of absence it is
(not yet, gone, never, different).

## Rules

### ✅ Pāṇini's sūtras → memory cases

Pāṇini's grammar is a set of short rules; when two apply, the more specific one (apavāda) beats
the general one (utsarga), and between rules of equal standing the later one wins
(vipratiṣedhe paraṁ kāryam). Mīmāṃsā's readers of ritual texts use the same specificity idea.

In Xampl a memory can have several cases: fixed values (`mem fib(0)`), ranges (`mem grade(90..101)`)
and guards (`on x > 0`). The most specific case that fits runs; among equals the later one. The
checker reports two cases with the same condition and cases with different numbers of values.

### ✅ Anuvṛtti → `sut c { ... }`

In the sūtras a word stated once "keeps running" into the rules that follow. A `sut c { }` block
threads its condition c into every memory inside it.

### ✅ Pratyāhāra → `in` with a range

Pāṇini names a whole set of sounds by its first member and an end marker. Xampl names a set of
numbers by its two ends: `x in 0..10`, also used as a case `mem grade(90..101)`.

### ✅ Vibhakti → values by role

Sanskrit case endings mark each word's role, so word order is free. Xampl calls can give values
by role: `area(h: 3, w: 2) == area(w: 2, h: 3)`.

### 🔜 Vikalpa, paribhāṣā

An explicit choice when two equal rules clash, and rules about how to read rules.

## Knowing

### 🔜 Nyāya's five-member proof, pramāṇa, avacchedaka

Proofs that report claim, reason, rule, application and conclusion; results that say how they are
known (proved, checked, stated); types limited by a condition (`n: num lim n > 0`).

## Numbers

### ✅ Nikhilam: "all from 9 and the last from 10" → fast `mulmod` / `powmod`

Nikhilam works with numbers close to a base by using their small distance from it. Xampl uses the
same idea for a modulus close to 2^256, m = 2^256 - c with c below 2^64 (like the secp256k1
prime): since 2^256 = c (mod m), the high half of a product folds back in as high × c, with no
division. It is chosen automatically and gives exactly the same answers.

Measured: 200 `powmod` on the secp256k1 prime, **1205 ms → 29 ms** (41x).

### ✅ Ūrdhva-tiryagbhyām ("vertically and crosswise") and reused work in squaring

Xampl's u256 multiply is the vertically-and-crosswise scheme on 64-bit digits. A square makes
each cross product once and doubles it, then adds the squares on the diagonal: 10 products
instead of 16. `powmod` uses it for every squaring.

### ✅ Kuṭṭaka (Āryabhaṭa's pulverizer) → `gcd`, `inv`, `kut`

The kuṭṭaka solves a·x = b (mod m) by breaking the numbers into smaller and smaller remainders while
carrying the multipliers, the method later called the extended Euclidean algorithm.

- `gcd(a, b)`: the greatest common divisor.
- `inv(a, m)`: the number that times a gives 1 mod m (an error when there is none).
- `kut(a, b, m)`: the smallest x with a·x = b (mod m), or `nil` when there is none.

### ✅ Piṅgala's meru, naṣṭa and uddiṣṭa → `ncr`, `pat`, `idx`

Piṅgala counted the patterns of long and short syllables. Later commentators describe the
meru-prastāra (a triangle where each cell is the sum of the two above, now called Pascal's
triangle), naṣṭa (from a pattern's number, find the pattern) and uddiṣṭa (from a pattern, find its
number).

- `ncr(n, k)`: ways to choose k of n (n up to 256), exact u256, from a meru table built once by additions.
- `pat(n, k, i)`: the i-th pattern of k one-bits (from 0), in the same order `pnext` walks.
- `idx(x)`: the place of pattern x among the patterns with as many one-bits.

With `pnext`, a search can start at any point of a k-of-n space and split it into equal parts:
`pat(n, k, part * ncr(n, k) / parts)` is where each part begins.

### 🔜 Chakravāla, Mādhava's series

`pell(n)` by Bhāskara's cyclic method; `pi`/`atan` from Mādhava's series with correction terms.

## Code

### 🔜 Pāṭha recitations, Kaṭapayādi

Neighbour-pair (krama) hashes in the edit cache so moved units are caught; numbers as memorable
words and back.

## Sources

- Belnap's logic and the catuṣkoṭi: [Four-valued logic](https://en.wikipedia.org/wiki/Four-valued_logic); T. Jakl, [Belnap's logic in computer science](https://arxiv.org/abs/2503.20679).
- Saptabhaṅgī: [Jaina seven-valued logic](https://en.wikipedia.org/wiki/Jaina_seven-valued_logic); P. Balcerowicz (Springer, 2023).
- Pāṇini as a formal system: J. Kadvany (AISB50); P. Kiparsky, *Pāṇini* (handbook chapter); Goyal, Kulkarni, Goyal, *Computer simulation of Aṣṭādhyāyī*.
- Mīmāṃsā rules: Ciabattoni, Freschi, Genco, Lellmann, [Mīmāṃsā deontic logic](https://arxiv.org/abs/1705.03211).
- Navya-Nyāya: [SEP, Analytic Philosophy in Early Modern India](https://plato.stanford.edu/entries/early-modern-india/).
- Piṅgala: J. Shah, [Recursion and combinatorial mathematics in Chandaḥśāstra](https://arxiv.org/abs/math/0703658).
- Kuṭṭaka: [Kuṭṭaka](https://en.wikipedia.org/wiki/Ku%E1%B9%AD%E1%B9%ADaka); [The Aryabhata algorithm](https://arxiv.org/abs/cs/0604012).
- Mādhava: V. N. Krishnachandran, [Mādhava's correction terms](https://arxiv.org/abs/2405.11134).
- Vedic mathematics sūtra names: Bhāratī Kṛṣṇa Tīrtha, *Vedic Mathematics* (1965).
