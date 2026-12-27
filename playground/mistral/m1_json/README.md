# M1 — `-json` puts nothing but JSON on stdout

Before this, `-json` kept the report on stdout but the rest of the tool did not
agree: the human log was dropped altogether, `-h` wrote usage to stdout, a
missing file wrote an empty stdout, and `-attempts` and `-train` printed to
stdout directly. An editor reading stdout could get a parse error with no idea
why.

Now **stdout is one JSON document; every line a person would read is on
stderr**. A missing file still produces a document, with `error` in it.

## What changed

| File | Change |
| --- | --- |
| `log.odin` | `human_out` is `os.stdout`, or `os.stderr` with `-json`. Every human write goes through it, including the whole log, which used to be dropped in JSON mode. `write_log` no longer returns early. `say_human` / `say_human_line` are the `fmt.print` that follows it. |
| `report.odin` | `error` field (omitted when empty), `write_error_report`, and `sections[0]` is only read when a section exists, so a report can be written before any work starts. |
| `main.odin` | `-json -h` prints usage on stderr; a missing file writes a JSON error report; the `-watch` marker goes to `human_out`. |
| `jobs.odin` | `-attempts` text goes to `human_out`. |
| `choices.odin` | `-train` output goes to `human_out`. |

## How it is checked

```sh
ODIN_PROVER=/tmp/odin-prover-m1 sh playground/mistral/m1_json/check.sh
```

Twenty-one checks, all passing:

- a run that proves: exit 0, stdout parses, `proved` true, stderr has the log;
- a run that fails: exit 1, stdout parses, `proved` false, messages on both;
- a missing file: exit 1, stdout parses, `error` says which file;
- `-json -h`: exit 0, **stdout empty**, usage on stderr;
- `-times`, `-checks`, `-hints`, `-mutate`, `-try`: stdout still parses;
- without `-json`: log on stdout, stderr empty, as before.

`sh playground/type_audit/check.sh /tmp/odin-prover-m1` passes, and
`try.sh test/control_flow` gives 34 right and proved, 0 false.

## Behaviour worth knowing

- `-json -watch` writes a document per change. Each is valid JSON, but a reader
  must split them; pretty printing makes that more work than a line per
  document would. Left as it is because no editor has asked yet.
- In JSON mode the same text is in two places: `messages` inside the document,
  and the log on stderr. That is deliberate — one is for the program, the other
  for the person watching.

## Frictions this removed

See `FRICTIONS.md`. The largest was that the log was silently dropped, so a
`-json` run gave no progress and no explanation, only a final document.
