# Frictions found by M1

`-json` looked finished — there was a document, and `log.odin` had
`if options.json do return`. Six things were wrong around it.

## H1. The human log was thrown away, not moved

```odin
write_log :: proc() {
	if options.json do return
```

The intent was "stdout stays clean", the effect was "nothing is written at all".
A `-json` run gave one document at the end and no line while it ran, and when a
proof failed the only trace was inside `messages`. M1 asks for the other
stream, not for silence: everything now goes to stderr.

## H2. `-h` wrote usage to stdout even with `-json`

`flags.parse_or_exit` prints a help request to stdout and exits 0. It has no
parameter for the stream, so `odin-prover -json -h` produced 37 lines of usage on
stdout — not JSON, and an editor reading stdout would break on it.

The fix scans the arguments before parsing: when both `-json` and a help flag
are there, `flags.write_usage` writes to stderr and the program exits 0. It
duplicates the flag names (`-h`, `-help`, `--help`), which is the price of not
changing the flags package.

## H3. A missing file gave an empty stdout and exit 1

```
$ odin-prover missing.odin -json > out.json
$ python3 -c 'import json; json.load(open("out.json"))'
json.decoder.JSONDecodeError: Expecting value: line 1 column 1 (char 0)
```

The reason was on stderr, where a JSON consumer does not look. There is now a
document with `"proved": false` and `"error": "there is no file or directory
missing.odin, did you mean 'main.odin'?"`, and the same sentence on stderr.

`write_report` could not be called that early anyway: it read
`sections[0].start` without checking that a section existed. It now does.

## H4. Two tools printed to stdout without the log

`jobs.odin` (`-attempts`) used `fmt.print(result.log)`, and `choices.odin`
(`-train`) used `fmt.printfln` for its table. Both bypassed `write_log`, so
`if options.json do return` never saw them. Both go through `human_out` now.

That is the same mistake in two more places: a rule enforced in one function is
not a rule. The names `say_human` / `say_human_line` make the intent visible at
the call site.

## H5. The log writer wrote to stdout in three places after the check

`write_in_paragraphs` had `os.write_string(os.stdout, ...)` directly, while
`write_log` decided whether to call it. Redirecting the decision without
redirecting the writes would have left half the output in the wrong stream. All
of them use `human_out` now, and there is exactly one write to `os.stdout` in
the whole program: the report itself.

## H6. `-json -watch` is several documents

Each change writes a pretty-printed document. Concatenated, they are not one
JSON value, so a reader has to split on `}\n{`. A line per document would be
easier, but no editor has asked, and changing the shape now would break the
readers that exist. Recorded, not changed.

## Small notes

- `error` is omitted when empty (`json:",omitempty"`), so the document is the
  same as before for every run that could be verified.
- The tree was being edited while this was built (`ghosts.odin` changed under
  the compiler at 00:01). The binary used for the checks is the one built at
  00:03 from a consistent tree; a build failure at 00:01 was a half-written
  file, not M1.
