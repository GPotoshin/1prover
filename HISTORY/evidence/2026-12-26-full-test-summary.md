# Full test run after ff_old_a fix — summary

Command: /tmp/odin-prover-ffold-mistral test -all -no-cache -jobs:2 -times
Raw log archived at playground/logs/archive/2026-12-26/logs/full-ffold-test.log

  test/wrong/wrong.odin:198: smallest_wrong
  test/wrong/wrong.odin:202: smallest2_wrong
  test/wrong/wrong.odin:206: smallest_text_wrong

217 files and 4 that they use (44 without clauses), 996 procedures and lemmas: 775 proved (21 if they terminate, 6 with axioms), 12 trusted, 2 supposed, 9 found, 207 not proved, 2 not verified
385.95 s, 19004 checks for 12482 lines, 30.9 s per 1000, 700.84 s of work on 2 processes at once
slowest one:    40.63 s  test/toccata/base64/base64.odin:72: decode
slowest check:   6.84 s  test/toccata/base64/base64.odin:103: decode_encode, never: the return breaks 'ensures result == s'
find files: 54.5 ms
load files: 1.89 s
prove: 384.00 s
clean the cache: 0.5 ms
