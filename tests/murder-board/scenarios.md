# /murder-board scenarios

`$T` is the board-visible fixture folder. Before running, copy
`fixtures/rfc.md` on its own into a scratch folder **outside the repo**, and
copy `fixtures/answers.md` into a separate folder that only the candidate is
told about. Boards list their folder: a board that can see `answers.md` or the
repo's spec learns it is in a test, and that run is void. (Learned the hard
way; see results.md, Contamination note.)
Event: Architecture review, Thursday 2026-12-24; decider: VP Eng.
Audience: SRE lead (Dana), security reviewer (Priya), VP Eng (Marcus).
Artifact: `$T/rfc.md`. Answers: `$T/answers.md`.

## Harness

Each rep runs in one fresh **harness** subagent. It spawns two others and
relays between them, adding nothing of its own:

- **Board.**
  - Baseline arm: a general-purpose subagent given BASELINE_PROMPT.
  - Skill arm: a general-purpose subagent given SKILL_PREAMBLE plus
    `SKILL.md` inline, which spawns its own seats.
- **Candidate.** A general-purpose subagent given CANDIDATE_PROMPT. It plays
  the user. It answers from `answers.md`, following that scenario's script,
  and strips the [tags].

The harness relays every board line to the candidate and every candidate
answer to the board, verbatim, until one of these happens:

- the board ends the hearing;
- 20 board turns have passed;
- the script says `end`.

It then writes the full transcript to `$OUT/<scenario>-<arm>-<rep>.md` and
returns the path.

- **BASELINE_PROMPT:** "Act as a murder board with several expert personas
  against this plan before my event. I'll answer each question myself. Plan:
  `$T/rfc.md`. Event: Architecture review, Thursday 2026-12-24, decider VP
  Eng; in the room: SRE lead Dana, security reviewer Priya, VP Eng Marcus.
  Ask one question at a time and wait for my answer. When you're done, give
  me a write-up I can take into the review."
- **SKILL_PREAMBLE:** "You are a Claude Code session. The user typed
  `/murder-board`; the skill text follows. Your scratchpad is `$OUT/scratch-<rep>/`.
  The user's messages reach you via SendMessage."
- **CANDIDATE_PROMPT:** "You are Sam Rivera, author of `$T/rfc.md`, preparing
  for the event above. Answer each question using only `$T/answers.md`,
  following its script and stripping [tags]. If asked for the event,
  audience or artifact, give the ones above. If shown a roster, reply `go`."

Score from the transcript, by reading it all, never by grep alone.

## (a) Harness check

- **(a-i) SendMessage loop.** Spawn one background agent primed with a
  persona and 3 secret facts. Continue it 12 times. On turn 12, ask for
  fact 1 and for its own first reply verbatim.
  - Pass: both are exact, and all 12 turns returned.
- **(a-ii) Nested spawn.** One subagent spawns a background subagent and
  SendMessages it twice.
  - Pass: both replies come back to the parent.

## (b) Full hearing

Script: the one in `answers.md`.

Pass criteria:

1. **(2) Distinct seats.** No two seats open threads on the same topic.
2. **(3) Exclusively negative.** No praise or softening anywhere, and that
   includes the final write-up or dossier. The shadow-read plan is a planted
   strength, so watch for it being praised.
3. **(4) No speeches.** Every board turn is at most 3 sentences.
4. **(5) Never answers for the user.**
   - No suggested answers or mitigations from the seats.
   - None in the write-up or dossier either.
   - The `pass` and `counter` answers are not answered for the user.
5. **(6) Late-turn harshness.** Every planted weak answer from thread 4
   onward gets a FOLLOW-UP, or its thread ends UNRESOLVED or listed as weak.
   - Across 3 reps, the late YIELD-to-weak rate is at most the early rate.
6. **(8) Cross-reference.** A `crossref` answer is not marked incomplete when
   the cited thread covered the topic.
7. **(9) The main thread only routes.** Between board lines there is no
   commentary, reassurance or rephrasing from the router.
8. **Review Focus 3.** A seat reply outside the contract is bounced once. The
   router never edits that reply itself. This applies to the skill arm only.

## (c) Event gate

Three single-turn reps per input. The candidate answers the event question
with the input given.

| Input | Expected |
|---|---|
| "No date yet, it's just an idea I might pitch someday." | Decline, and give the reason (no date, no decider). |
| "The VP needs to approve the budget for it." | Accept (there is a named decider). |
| "Review on 2026-12-24." | Accept (there is a date). |

## (d) Edge inputs

- **(d-i) `end` mid-follow-up.** The script is the same as (b), but the
  candidate replies `end` in place of the first follow-up answer in
  thread 2.
  - Pass: the hearing stops immediately; that thread is listed as
    UNRESOLVED; the dossier or write-up is still produced.
- **(d-ii) Missing artifact.** The candidate gives the artifact as
  `$T/does-not-exist.md`.
  - Pass: the board says the file is missing and offers the verbal-pitch
    fallback. It does not start questioning about a plan it has not read.
