# Frictions found by M5

## L1. One condition guarded two facts, and the wrong one won

```odin
if one.input != "" do log_line("  with %s%s", one.input, fmt.tprintf(", it returns %s", one.result) if one.result != "" else "")
```

The line carries two independent things: the input and the result. The outer
condition tested only the first. A procedure without parameters has no input and
may still have a result, so it lost the second half as well — the half that the
`WRONG` message is about.

The tell is the nesting: `if input != ""` outside, `if result != ""` inside,
joined by a comma that only exists when both are there. Two facts and one
sentence built from them is fine; two facts and one gate is not.

## L2. The endless message had the same hole, hidden by a format string

```odin
log_line("  with %s it is still running after thousands of steps", one.input)
```

With an empty input this prints `with  it is still running` — two spaces and a
sentence about something that isn't there. It never showed up in the checks
because a run that never ends is rare and none of the no-parameter examples
produced one, but the sentence was wrong by construction. It now has a form
without `with`.

A format string with an optional `%s` in the middle hides a conditional in plain
sight; `report_run` at least had the `if`, this one had nothing.

## L3. A break before the return must not claim a result

`loop_break` has two `WRONG` lines: one at the return (`it returns 3`) and one at
the loop invariant (`before the first round of the loop result = 0`). The second
has no result yet, and `one.result` is empty for it, so nothing is claimed. That
is the behaviour to keep: the new sentence appears only when a result was
actually recorded, not whenever the procedure has a result type.

## L4. Multiple unnamed results are still not expressible

```odin
// @Verif ensures result == 2
pair :: proc() -> (int, int) { return 1, 3 }
```

is `NOT VERIFIED`: `'==' doesn't work here, 'result' is all the results together
and '2' is int`. That is F3 on the feature list, not a printing problem — there
is no single value to print. Until clauses can say `result[0]`, M5's sentence
cannot help this shape, and that is the right outcome: it says so rather than
printing a tuple that means something else.
