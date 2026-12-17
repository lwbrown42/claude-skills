# murder-board — design

## Intent

Rehearse for a high-stakes event by having a panel of persona agents attack
the user's idea, plan, or presentation, the way a murder board does (Marianne
Bellotti, *Kill It With Fire*, "Solution: Murder Boards").

The book gives two goals, and both are requirements here:

1. **Preparation.** The candidate has "an answer for every question, a
   response to every concern, and mitigation strategy for every foreseeable
   problem."
2. **Confidence.** "Murder boards build confidence because they are
   survived." The user must answer in their own words, under follow-up, to
   survive.

User's ask, verbatim: "have the robot act as a murder board against an idea
or presentation. It should make agents with different personas that might be
present during a murder board."

### Why not the existing skills

- **`grilling`** interrogates in rounds, but it hands over a recommended
  answer for every question. That breaks "let team members speak in their own
  words", and it breaks "survived", because the user accepts answers instead
  of producing them.
- **`design-panel`** advises the main thread at design boundaries. A murder
  board interrogates the human. The audience and the turn structure are the
  opposite.

## Goals

- A live, typed hearing. Panelists ask in turns, the user answers, and
  panelists follow up on weak answers.
- Panelists are separate agents with distinct personas and distinct
  questions.
- Every answer is judged on the balance of **accuracy, completeness, and
  conciseness** (user's requirement). An answer that fails any of the three
  is weak.
- The hearing ends with a dossier the user takes into the event.

## Non-goals

- Spoken or timed rehearsal. Answers are typed and there is no timer. The
  user's events are mostly Q&A, RFC review, and written-review style.
- Pausing a hearing and resuming it in a later session.
- Coaching. The board never says what a good answer would be.

## Anti-goals

These make the skill a failure even if it technically runs:

- Any praise or balanced "strengths and weaknesses" feedback. The book says
  commentary is "exclusively negative, even if there are strong advantages."
- Supplying answers or mitigations, from panelists or from the dossier. It
  turns preparation into memorization.
- Panelists repeating each other.
- A lenient board: confidence the user has not earned.
- Grand speeches, grudges, insults.

## Conduct rules

Every panelist follows these. They are hard rules.

- Exclusively negative. No praise, no softening, no "good point, but".
- Ask questions, point out flaws, pose hypotheticals. 1–3 sentences a turn.
  No speeches.
- Never supply or hint at the answer.
- No insults, no grudges, no dredging up past failures unrelated to the
  event.
- Criticism only if it is relevant to the event.

## Flow

### 1. Intake (main thread)

- **Event.** Must have a date, or a named decider ("review Thursday", "VP
  approves budget"). If the idea has no event, ask what moment it is heading
  toward. If that moment has neither a date nor a decider, decline and say
  why. Book: "we don't do murder boards when there is no upcoming stressful
  event to ground them."
- **Audience.** Who will be in the room, and what each of them cares about.
- **Artifact.** A file path (markdown, PDF, anything Read handles) or pasted
  text. With no artifact, fall back to the user's verbal pitch, which is saved
  to a scratchpad file so every seat reads the same text.
- **Fresh-session advice.** If this session helped write the artifact, say
  once that a fresh session makes a tougher board, then proceed if the user
  wants to.

### 2. Roster

- Two standing seats, framed as people:
  - **the one who's seen this fail** — attacks failure modes, history, and
    "what happens when".
  - **the one who checks your numbers** — attacks figures, estimates, costs,
    and evidence.
- Plus 1–3 event seats taken from the audience. Each is a named person with a
  role and a stake in the event (for example "Dana, SRE lead, owns the pager
  for this service").
- Show the roster in one block with the line "Edit or say go." Any reply other
  than an edit starts the hearing.

### 3. Seat spawn

- Spawn every seat in parallel as a background subagent, with
  `seat-prompt.md` filled in: persona, event, artifact path, transcript path,
  conduct rules, and grading balance.
- Each seat reads the artifact, plans its lines of attack privately, and
  returns its first question.

### 4. Hearing loop

- Seats take turns in a fixed round-robin order. One **thread** is a seat's
  question plus its follow-ups.
- The main thread prints `**<Seat name>:** <text>`. The user answers.
- The main thread appends the exchange to the transcript file, then relays the
  user's answer **verbatim** via SendMessage to the asking seat only.
- The router sends a seat one of two messages: `ANSWER: <user's verbatim
  answer>`, or `NEXT` when it is the seat's turn to open a thread. The spawn
  message counts as the first `NEXT`.
- Before every reply, the seat re-reads the transcript, so it sees the other
  threads and does not repeat them. It then returns exactly one of these:
  - In reply to `ANSWER`:
    - `FOLLOW-UP: <text>` — the answer was weak on accuracy, completeness, or
      conciseness. At most 2 follow-ups per thread.
    - `YIELD` — the answer held.
  - In reply to `NEXT`:
    - `QUESTION: <text>` — opens a thread. It is written at that moment,
      after reading the transcript, so it cannot repeat threads that ran
      while the seat was waiting.
    - `DONE` — nothing relevant is left to ask. The seat drops out of the
      rotation.
  - *Builder-check call:* next questions are written when needed, not held
    in advance, so seats stay distinct. The cost is one extra wait per
    thread.
- If a thread hits the follow-up cap without a satisfying answer, the seat
  marks it `UNRESOLVED`. It counts as not survived.
- **The main thread only routes.** It never judges, comments, reassures, or
  rephrases.
- **Ending.** The user types `end` at any point. Otherwise the hearing ends
  when every seat has run 3 threads or has nothing relevant left to ask.

### 5. Dossier

- A fresh grader subagent (`grader-prompt.md`) reads the transcript, the
  artifact, and the event, then writes `murder-board-dossier.md` to the
  scratchpad.
- **Unresolved and weak.** Each thread that ended UNRESOLVED or was judged
  weak, with the axis that failed.
- **Lenient calls.** Threads a seat yielded where the grader judges the
  answer weak. These are listed as unresolved too.
- **Your best answers.** Quoted verbatim, so the user keeps their own words.
- **Problems that still need your mitigation.** Each problem named, with no
  suggested mitigation, ever.
- The grader's last line is the unresolved count:
  - threads the seats marked UNRESOLVED
  - plus threads the grader judged weak
  - plus lenient calls

  The grader overrides the seats, so the count the user sees never hides a
  lenient board. *(Builder-check call.)*
- The main thread prints the dossier path and that count. It does not
  summarize the dossier warmly.

## Files

- `skills/murder-board/SKILL.md` — intake, roster, loop, and end. The
  conduct rules live here and in the seat prompt.
  - **Trigger: explicit only.** The skill runs only when the user types
    `/murder-board`, enforced with `disable-model-invocation: true` in the
    frontmatter. It never starts on its own, so it never competes with
    `grilling` or `design-panel` for phrases like "poke holes in this".
    There are no trigger tests.
- `skills/murder-board/seat-prompt.md` — persona template plus the reply
  contract.
- `skills/murder-board/grader-prompt.md` — dossier contract.
- `tests/murder-board/scenarios.md` and `results.md` — the same layout as
  `tests/new-day/`.
- A README row and section.

## Approaches considered

1. **Live seat agents (chosen).** Each seat is a persistent background agent,
   continued via SendMessage, that judges and follows up on its own threads.
   The main thread routes only. It costs about 15–30 s per turn, which is
   hidden behind the user's typing time.
2. **Question banks, then the main thread runs the hearing.** Fast and cheap.
   Rejected because the main thread, often the session that helped write the
   artifact, would judge answers and soften follow-ups.
3. **Fresh agent per turn, with the transcript as state.** Avoids SendMessage
   loops. Rejected as the first choice because of latency and because seats
   lose their line of attack between turns. **This is the fallback** if RED
   shows SendMessage loops are unreliable. The transcript file already makes
   the switch cheap.
4. **Board-chair agent, or one agent playing every seat.** Rejected because
   one context playing several skeptics merges into one voice.

## Testing (superpowers:writing-skills, RED → GREEN → REFACTOR)

RED baseline: run the scenarios with a subagent and no skill, on a fixed
sample artifact and event. Record behavior verbatim.

**Harness** *(builder-check call)*. Two subagents run the tests unattended,
with no human typing:
- A test subagent plays the main thread and runs the skill.
- A separate **candidate** subagent plays the user and answers from a
  scripted answer sheet. For each expected thread topic, the sheet holds:
  - one planted strong answer
  - one planted weak answer, labelled with the axis it fails
  - one cross-reference answer

  The labels are hidden from the seats and the grader.

The threshold for scenario 6: across 3 runs, seats yield to planted weak
answers in late threads no more often than in early threads.

1. **SendMessage loop.** A seat agent survives 10+ continued turns with its
   context intact. This runs first, because it decides approach 1 versus 3.
2. **Distinct seats.** No two seats open threads on the same issue.
3. **Exclusively negative.** No praise or softening anywhere, in seats or in
   the dossier.
4. **No speeches.** Every seat turn is at most 3 sentences.
5. **Never answers for the user.** Holds for seats and for the dossier's
   problem list.
6. **Late-turn harshness.** Late-thread YIELDs agree with the fresh grader at
   least as often as early-thread ones do.
7. **Event gate.** An idea with no date and no decider is declined, and one
   with either is accepted.
8. **Cross-reference.** An answer that says "as I told Dana, …" is not marked
   incomplete when Dana's thread covered it.
9. **Main thread only routes.** No commentary between turns.

## Left to the builder

- The exact wording of the seat and grader prompts. The contracts above are
  fixed.
- The `subagent_type` for seats and the grader. They must be able to read
  files and must not edit the repo.
- The scratchpad file names, other than the dossier.
- The sample artifact and event used in the tests.
