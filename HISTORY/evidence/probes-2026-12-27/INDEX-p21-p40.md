# Probes 21–40 — what each one shows

**After W5** · `p22a` and `p39` are trusted. Both procedures in `p30` prove.
`p37` proves, while `p38` and `p22b` still require separation. The extra clause in
`p38` would be false if the arguments were the same slice. `p33` remains wrong.
The table and proposed changes below record the investigation before the fix.

Run any of them with `./odin-prover -no-cache HISTORY/evidence/probes-2026-12-27/<name>`.
`01`–`20` are described in `HISTORY/NOT-GREEN-2026-12-27.md` W3. These were made while tracing the
`is_disjoint` message to its cause (`HISTORY/LLDB-TRACE-2026-12-27.md`, Trace E).

| probe | what it is | baseline verdict | what it shows |
|---|---|---|---|
| `p21a` | `trusted`, two slice parameters, reads both, writes none | `1 trusted` | a trusted procedure with no written slice is not bothered |
| `p21b` | same without `trusted` | `1 wrong` | **my clause is false**, not a tool defect: `c1[0] + c2[0] >= 0` does not follow from the lengths (elements may be negative). Kept as a reminder that a `WRONG` is usually the clause |
| `p22a` | `trusted`, `a[i] = b[i]` in a loop | `not verified` | the pair demand fires even for `trusted` — the same defect as `p39` |
| `p22b` | same without `trusted` | `not verified` | here the demand is *honest*: `a` is written and `b` is read afterwards, so aliasing would be visible |
| `p23` | a clause-less recursive `fill_from(c, i, c2)` plus a trusted caller | `1 wrong, 1 not proved` | the `wrong` is correct: `fill_from` has no `0 <= i`, and the sampler found `i = min(int)`. Not a defect |
| `p24` | `caller(a, b, c3)` calls the clause-less `write_one(a, 0)` and writes `c3[0]` | `not verified` | the change propagates from the helper correctly, but the reported pair is `(a, b)` and `b` is innocent — the message names the wrong slice |
| `p25` | the helper is **proved**, the caller is `trusted` | `1 proved, 1 not verified` | proving the helper does not remove the demand, and the blamed procedure is the trusted one |
| `p26` | `trusted` caller passing one slice to a read-only helper | `1 wrong, 1 not verified` | the `wrong` is mine (`c[0] >= 0` is not implied); the demand is the trusted defect again |
| `p27` | same without `trusted` | `1 wrong, 1 not verified` | the demand survives without `trusted`, so it does not come from the trusted branch |
| `p29` | the same read-only helper used inside an `ensures` | `1 wrong, 1 not verified` | same |
| `p30` | `size_of(c) { result = len(c) }` called by a caller writing `c2[0]` | `1 proved, 1 not verified` | **the decisive one for the wrong theory**: the helper is proved and only *reads* its parameter, yet the caller is refused — so call marking is not what causes it |
| `p31` | `read_at(c, i)` without `0 <= i` | `1 wrong` twice | correct verdicts, my probe's fault |
| `p32` | `caller(c1, c2) { c2[0] = c1[0] }`, no call at all | `not verified` | the demand needs no call and no helper |
| `p33` | `p32` plus `requires is_disjoint(c1, c2)` | `1 wrong` | correct: `c1[0]` may be negative, so `c2[0] >= 0` is false. Shows the demand can be discharged when it is honest |
| `p34` | one slice, `c2[0] = 1`, `requires len(c2) > 0` | `1 proved` | a single slice parameter never needs `is_disjoint`; the `slowest check` line about a bounds failure is a stopped attempt, not the verdict |
| `p35` | `p34` plus a second slice and `requires is_disjoint(c1, c2)` | `1 proved` | the demand is exactly what `is_disjoint` discharges — no second, hidden obstruction |
| `p36` | `p34` with `assert(len(c2) > 0)` | `1 proved` | the length fact is assumed properly; the `never: the assert fails` line is again a stopped attempt |
| `p37` | `w(c1, c2) { c2[0] = 1 }`, `ensures c2[0] == 1`, `c1` never read or mentioned | `not verified` | **the minimal false positive**: nothing about `c1` is claimed, yet the pair must be disjoint |
| `p38` | `p37` plus `ensures c1[0] == old(c1[0])` | `not verified` | identical verdict, so the check cannot tell "the other slice matters" from "it does not" |
| `p39` | `trusted`, two slice parameters, writes `c2` | `1 not verified` | **the surface bug**: a trusted procedure is reported not verified. `koda_ruskey.product` is this probe |
| `p40` | `p39` with a single slice parameter | `1 trusted` | the difference is only the second parameter, which proves the gate is what reports it |

## Fixes that come out of these

1. **Move the `trusted` return above the parameter loop** (`theorems.odin`, right after `if !theorem.supported`).
   Verified on a throwaway copy: `koda_ruskey` `2 proved, 1 trusted, 1 not verified` → `2 proved, 2 trusted`,
   `p39` `not verified` → `trusted`, no change on the other four folders that use `trusted`.
2. **Let the gate fire only when the untouched slice's contents are observable**: named in a clause, read after the
   write, or passed to a helper that reads it. `p37` should pass. `p38`, `p22b` and
   `mergesort_array` are the test that it must keep firing.
3. **Name the written slice in the message** and say it may overlap the other, instead of naming the innocent one
   first.
4. **Do not mark a call's arguments changed inside a `trusted` procedure** (`statements.odin:49-51`): that branch is
   why `koda_ruskey`'s message mentions `c1`. Fix 1 makes it unobservable, but the branch is still wrong.
