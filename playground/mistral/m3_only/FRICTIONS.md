# Frictions found by M3

## K1. `-only` decided what to prove, and nothing about what to print

`-only:counting_sort` printed all seven procedures of the folder and said
`7 proved` above a list where one line was asked for. The filter existed only in
`is_chosen`, which `need_asked_ones` uses to choose work; every theorem pulled in
as a dependency was then reported like any other.

The counts had to follow the lines as well, or the file line would have stayed
`7 proved` above one line. Both are now driven by `is_shown`.

## K2. `is_listed` was assigned twice, and the second one won

The first attempt still listed all seven. The reason:

```odin
is_listed := is_shown          // my filter
...
is_listed = !options.watch || theorem.state != .In_Cache   // the watch filter, later
```

The second assignment overwrote the first for every proved theorem, so the
filter held for failures and vanished for successes — the worst combination,
because the passing case is the one people look at. It is now one expression:
`is_listed = is_shown && (!options.watch || ...)`.

A boolean written in two places in one iteration is a bug waiting for the second
writer.

## K3. Without `-all`, the one thing that was asked for was not printed

`-only:X` without `-all` printed only the file line, because the list is shown
only with `-all`. Asking for X is a stronger reason to show X than `-all` is;
the chosen line is now printed either way.

## K4. The timing lines named what the chosen one calls

```
slowest one:     3.44 s  ...counting_sort.odin:125: emit_counts_out
slowest check: 452.5 ms  ...counting_sort.odin:133: emit_counts_out, never: ...
```

Both were about dependencies. `slowest one` now only considers the chosen
theorems. `slowest check` is not printed at all under `-only`: its reason is
about the check that failed, which is often a call to a helper, so even a check
of the chosen procedure names another one. The result is what was asked for.

## K5. A typo in `-only:` exited 0

```
$ odin-prover file -only:couting_sort
-only: there is no procedure or lemma 'couting_sort', did you mean 'counting_sort'?
$ echo $?
0
```

The message was right and the exit code was wrong: a script that checks the exit
code saw success. The unknown name now counts as a failure (`statistics.broken`),
so the run exits 1. The proof work that happened before the message is wasted
either way; failing fast would need the name check earlier, which is a larger
change than M3.

## K6. Files with nothing to show printed a header

A directory run with `-only:X` printed `file.odin  3.6 s  nothing to prove` for
every file that didn't contain X. Those files are now silent: a header with no
line under it is noise about procedures nobody asked for.

## K7. JSON repeated the same mistake

`theorems` had all seven entries while `summary` said `1 proved`. That is S2's
`not proved`/`WRONG` inconsistency in a different place: two descriptions of the
same run produced by two different rules. The filter now applies before either
is built.

## K8. The type audit disagreed with the tree for a while — RESOLVED

`check.sh` failed on `conversions` with `wrong` for nine `_wrong` procedures,
where the earlier binary said `not proved`. Between those two builds this task
changed reporting only — `results.odin`, `jobs.odin`, `report.odin`,
`packages.odin` — while `explain.odin` (00:05) and `runs.odin` (00:10) changed in
the tree, and `theorem.is_wrong` is set by `explain.odin` from the runs.

O-015 made `wrong` a result of its own on purpose, and updated the audit's awk to
accept it. `check.sh` exits 0 again. Nothing was changed here.
