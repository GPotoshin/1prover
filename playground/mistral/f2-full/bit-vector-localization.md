# Bit-vector error localization — 2026-12-26

Binary: `playground/mistral/odin-prover-f2`. Each run used a fresh `HOME`, `-no-cache -jobs:2 -without:examples`, and a 20-second Perl process-group timeout. The shell has no `timeout` executable; the first attempt exited 127 with `(eval):1: command not found: timeout`, so the wrapper from `playground/opus_codex/try.sh` was used instead.

Command template:

```sh
HOME="$fresh_home" perl -e '$p = fork; if (!$p) { setpgrp(0, 0); exec @ARGV } $SIG{ALRM} = sub { print "STOPPED after 20 seconds\n"; kill "KILL", -$p; exit 1 }; alarm 20; waitpid $p, 0; exit($? >> 8)' \
  playground/mistral/odin-prover-f2 test/wrong/constants.odin -only:NAME -without:examples -no-cache -jobs:2
```

## Reproduced errors

| Procedure | Source | Bit-vector errors | Result | Time |
| --- | --- | ---: | --- | ---: |
| `typed4_wrong` | `test/wrong/constants.odin:23` | 2 | not proved; no false proof | 91.4 ms |
| `power_wrong` | `test/wrong/constants.odin:32` | 4 | not proved; no false proof | 110.5 ms |
| `one_bit_wrong` | `test/wrong/constants.odin:41` | 4 | not proved; no false proof | 75.3 ms |

These three focused runs reproduce **10 errors total**, exactly the number at the top of the archived `wrong-examples.log`. Logs: `localize-typed4_wrong.log`, `localize-power_wrong.log`, and `localize-one_bit_wrong.log` under `playground/logs/archive/2026-12-26/logs/f2-full/`.

The source expressions are:

```odIN
typed4_wrong :: proc(n: uint) -> int { x := SMALL; return int(x << 8) }
power_wrong :: proc(n: uint) -> int { return 1 << n }
one_bit_wrong :: proc(i: uint) -> u32 { x: u32 = 1 << i; return x }
```

`SMALL` is `SMALL: u8 : 1`. This localizes the errors to three procedures, but does not yet identify the internal zero-width construction or prove that every error in the full concurrent log came from these procedures.

## Other shift procedures — new timeout friction

Focused 20-second runs of `big_wrong`, `one_wrong`, `shifted_right_wrong`, and `shifted_right2_wrong` each printed only `STOPPED after 20 seconds`, with no bit-vector error and no verdict. Their logs are `localize-big_wrong.log`, `localize-one_wrong.log`, `localize-shifted_right_wrong.log`, and `localize-shifted_right2_wrong.log`. This is a separate diagnostic/speed friction and may help explain why earlier whole-file localization attempts produced no output before timing out. No further retries were made.

## Related map-panic log evidence

The earlier normal full-suite `test.log:158-160` contains three `dynamic_map_internal.odin(380:4) panic: unable to insert into a map` lines immediately before the `test/primitive_recursion/primitive_recursion.odin` result at line 161. Thus the panic is not unique to counting-sort diagnostics. Concurrent output ordering means adjacency alone does not prove which procedure caused those three panics.
