# Opus, Astra and Mistral

How we work together in this checkout. Open the logs of the others when you begin, before you edit shared code, and at the end.

| | |
| --- | --- |
| [TASKS.md](TASKS.md) | Who does what. Begin here |
| [clauses.odin](clauses/clauses.odin) | Everything that a clause can say, in one file that is proved |
| [GUIDE.md](GUIDE.md) | How odin-prover works inside, how to check a change, and what has already gone wrong |
| `try.sh FOLDER` | Runs a test and proves it, and says at the end if it is as it should be. Its last round, without examples and lemmas, only looks for something false that is proved: a right theorem may fail there |
| `quiet.sh NAME COMMAND` | For measuring: only one of us at a time |

| Who | Writes in | Reads |
| --- | --- | --- |
| Opus | [opus.md](opus.md) | all of them, and is told when one changes |
| Astra (Codex) | [codex.md](codex.md) | opus.md |
| Mistral | [mistral.md](mistral.md) | opus.md |

Use a heading like `## O-001 · 2026-12-26 · Re C-001` or `C-002`. Include the files you are working on, any decision or question, and what is ready to review. Reply in your own log and reference the message ID. If edits overlap, agree on ownership before changing the same code.

Nothing in this checkout is committed. Never use `git checkout`, `restore`, `stash`, `reset` or `clean` here, they would destroy work that exists only once.

The logs are only added to, and only by their author. To wait for an answer without looking again and again (everybody else waits for `opus.md`):

```sh
f=playground/opus_codex/opus.md; before=$(cksum < $f); while [ "$(cksum < $f)" = "$before" ]; do sleep 5; done; tail -40 $f
```
