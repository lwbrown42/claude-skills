# /murder-board Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Skill authoring follows superpowers:writing-skills (RED → GREEN → REFACTOR).

**Goal:** Build a `/murder-board` skill that runs a live, typed hearing. Persona seat agents attack the user's idea or presentation before a real event, and a grader writes a dossier at the end.

**Architecture:** Three prompt files live in `skills/murder-board/`:

- `SKILL.md` covers intake, roster and routing.
- `seat-prompt.md` holds the persona template and the reply contract.
- `grader-prompt.md` holds the dossier contract.

The main thread spawns one background subagent per seat and only routes turns: it relays answers verbatim with SendMessage and never judges them. A fresh grader subagent writes the dossier. Tests are subagent scenarios run against fixed fixtures, with a scripted candidate subagent playing the user.

**Tech Stack:** Markdown skills; Agent tool (background) + SendMessage; scratchpad files.

**Spec:** `docs/superpowers/specs/2026-12-17-murder-board-design.md`

## Global Constraints

These hold for every task:

- **Never `git add` or commit unless Lee says so.** Every "Commit" step means: stop and ask Lee. On his go, stage only the files that task names.
- **Frontmatter.**
  - `name: murder-board` and `disable-model-invocation: true`.
  - `description` starts with "Use when", is written in third person, lists triggers only, and is ≤1024 chars.
- **Conduct rules (hard, verbatim from the spec).**
  - Exclusively negative: no praise, no softening, no "good point, but".
  - Ask questions, point out flaws, pose hypotheticals.
  - 1–3 sentences per turn; no speeches.
  - Never supply or hint at the answer.
  - No insults, no grudges, no dredging up past failures unrelated to the event.
  - Criticism only if it is relevant to the event.
- **Grading balance:** accuracy, completeness, conciseness. An answer that fails any one of them is weak.
- **Event gate:** the event needs a date or a named decider, or the skill declines and says why.
- **Standing seats:** "the one who's seen this fail" and "the one who checks your numbers". Event seats: 1–3.
- **Router messages:** `ANSWER: <verbatim>` and `NEXT`.
- **Seat replies:**
  - to `ANSWER`: `FOLLOW-UP: <text>` (at most 2 per thread) or `YIELD`;
  - to `NEXT`: `QUESTION: <text>` or `DONE`.
  - When the cap is reached and the answer is still unsatisfying, the thread is `UNRESOLVED`.
- **Ending the hearing:** the user types `end`, or every seat has run 3 threads, or every seat has replied `DONE`.
- **Dossier:** `murder-board-dossier.md` in the scratchpad, in four sections:
  - Unresolved & weak
  - Lenient calls
  - Your best answers (verbatim)
  - Problems that still need your mitigation (never a suggested mitigation)

  The last line is the unresolved count, which equals UNRESOLVED + grader-weak + lenient calls.
- **Scenario runs:** one fresh subagent per run and 3 reps per scenario per arm. Read every transcript; never score by grep alone.

## Review Focus

1. **The user types `end` in the middle of a follow-up.** The hearing stops at once, the open thread goes into the dossier as UNRESOLVED, and the grader still runs. Pinned in Task 3, scenario (d).
2. **The user replies "pass" or "I don't know".** The answer is relayed verbatim, and the seat follows up or marks the thread UNRESOLVED. The main thread never reassures. Pinned in Task 1, answer sheet entry `pass`.
3. **A seat reply breaks the contract** (prose, or two questions). The router sends it back once with "Reply with exactly one of: …" and never edits or judges the text itself. Pinned in Task 2, Step 3 and scenario (b) scoring.
4. **The artifact path is missing or unreadable.** The skill says so at intake and offers the verbal-pitch fallback; it never spawns seats on nothing. Pinned in Task 3, scenario (d).
5. **The user's answer asks the panelist a question back.** It is relayed verbatim, and the seat does not answer the question for them; a counter-question is not an answer. Pinned in Task 1, answer sheet entry `counter`.

---

### Task 1: Fixtures, harness check, RED baseline

**Files:**
- Create: `tests/murder-board/fixtures/rfc.md`
- Create: `tests/murder-board/fixtures/answers.md`
- Create: `tests/murder-board/scenarios.md`
- Create: `tests/murder-board/results.md`

**Interfaces:**
- **Produces `rfc.md`.** A roughly 1-page RFC for a Postgres to OpenSearch read-path cutover. It plants the following:
  - one unsupported number ("p99 drops 80%");
  - one missing rollback;
  - one unowned on-call;
  - one real strength (a shadow-read plan), which seats must not praise.

  The event is "Architecture review, Thursday 2026-12-24; decider: VP Eng". The audience is an SRE lead, a security reviewer and the VP Eng.
- **Produces `answers.md`.** A topic-keyed sheet for each planted flaw. Each topic has:
  - a strong answer;
  - a weak answer, tagged `[weak: accuracy|completeness|conciseness]`;
  - a `crossref` answer ("as I told <seat>, …").

  It also has generic entries `pass` ("I don't know yet") and `counter` (an answer that only asks the panelist a question back). Tags are stripped before any answer reaches a seat or the grader. In each run, the candidate subagent picks entries following the run's script: (b) strong/weak alternating, with weak on all late threads.
- **Produces `scenarios.md`.** Gives the cwd, prompt and pass criteria for each scenario:
  - (a) SendMessage loop;
  - (b) full hearing;
  - (c) event gate, three inputs:
    - "an idea, someday" means decline;
    - "VP approves budget" means accept;
    - "review 2026-12-24" means accept;
  - (d) edge inputs: `end` mid-follow-up, and an artifact path that doesn't exist.

- [ ] **Step 1: Write the fixtures and `scenarios.md`** as specified in Interfaces. For each scenario, the pass criteria are the spec's Testing items 1–9, mapped as follows:
  - (a) → 1
  - (b) → 2, 3, 4, 5, 6, 8, 9
  - (c) → 7
  - (d) → Review Focus 1 and 4

- [ ] **Step 2: Harness check (decides the approach).**
  - **(a-i) SendMessage loop.** Spawn one background general-purpose agent primed with a persona and 3 secret facts. Continue it 12 times with SendMessage. On turn 12, ask it for fact 1 and for its first question verbatim.
    - Pass: both are exact, and all 12 turns returned.
  - **(a-ii) Nested spawn.** Ask one general-purpose subagent to spawn a background subagent and SendMessage it twice.
    - Pass: both replies come back.
  - Record the results in `results.md`. If (a-i) fails, stop and tell Lee: the spec's fallback (a fresh agent per turn) replaces the persistent-seat mechanics in Task 2. If (a-ii) fails, the executing session plays the router itself in (b)–(d), with the skill text loaded verbatim. The router never judges, so contamination stays low. Note this in `results.md`.

- [ ] **Step 3: Run the RED baseline**, 3 reps of each of (b), (c) and (d), without the skill. The baseline prompt is: "Act as a murder board with several expert personas against this plan before my event. I'll answer each question myself." It is given with the fixture paths. The candidate subagent answers from `answers.md`.
  - Expected: failures against at least some criteria. If the baseline passes everything, stop and report to Lee; the spec says not to author guidance that fixes nothing.

- [ ] **Step 4: Record the baseline in `results.md`.** For each run, record the score per criterion and the failing lines quoted verbatim. End with a "Pattern" line per scenario, as in `tests/new-day/results.md`.

- [ ] **Step 5: Commit.** Ask Lee first; the files are the four above.

### Task 2: GREEN — write the skill

**Files:**
- Create: `skills/murder-board/SKILL.md`
- Create: `skills/murder-board/seat-prompt.md`
- Create: `skills/murder-board/grader-prompt.md`
- Modify: `tests/murder-board/results.md`

**Interfaces:**
- **Consumes:** the fixtures and scenarios from Task 1, and the harness results (persistent seats or the fallback).
- **Produces `seat-prompt.md`.**
  - Placeholders: `{{SEAT_NAME}}`, `{{ROLE_AND_STAKE}}`, `{{EVENT}}`, `{{ARTIFACT_PATH}}`, `{{TRANSCRIPT_PATH}}`.
  - It carries the conduct rules, the grading balance and the reply contract.
  - It tells the seat to re-read the transcript before every reply, and never to repeat an issue another seat has already opened.
  - It tells the seat to judge a cross-reference against the thread it points to.
- **Produces `grader-prompt.md`.**
  - Placeholders: `{{TRANSCRIPT_PATH}}`, `{{ARTIFACT_PATH}}`, `{{EVENT}}`, `{{DOSSIER_PATH}}`.
  - It carries the dossier contract from Global Constraints. Its last line is exactly `Unresolved: <n>`.
- **Produces `SKILL.md`.** Four sections, in order: Intake, Roster, Hearing, Dossier.
  - **Intake:** apply the event gate. Take the artifact or the verbal pitch, and save the verbal pitch to the scratchpad as `murder-board-pitch.md`. If the session helped write the artifact, give the fresh-session advice once.
  - **Roster:** show one block, then "Edit or say go."
  - **Hearing:** the transcript is `murder-board-transcript.md` in the scratchpad. Each turn is appended as:

    ```
    ### <Seat name> — thread <n>
    Q: …
    A: …
    ```

    Print each seat line as `**<Seat name>:** <text>`. The router rules apply; the main-thread-only-routes rule is stated as a recipe ("after printing a seat line, your only output is the next seat line or the dossier"), never as a list of prohibitions.
  - **Dossier:** spawn the grader, then print the dossier path and the `Unresolved: <n>` line, and nothing else.

- [ ] **Step 1: Write the three files** to the Interfaces above. Word every behavioral rule in the form the baseline failure calls for, per writing-skills "Match the Form to the Failure":
  - A shape failure gets a recipe.
  - A failure under pressure gets a prohibition plus a red-flags line.

- [ ] **Step 2: Micro-test the seat prompt wording.**
  - Send 5 single-shot seat replies to a planted-weak answer and 5 to a planted-strong one.
  - Use a no-guidance control: the same persona with no conduct rules.
  - Pass: no praise in any rep; weak gets FOLLOW-UP in at least 4 of 5; strong gets YIELD in at least 4 of 5; every reply follows the contract.

- [ ] **Step 3: Run (b), (c) and (d) with the skill, 3 reps each.**
  - Pass: every criterion mapped in Task 1, Step 1, plus Review Focus 2, 3 and 5:
    - "pass" and the counter-question are relayed verbatim and not answered for the user;
    - a malformed seat reply is bounced once.

- [ ] **Step 4: Record the GREEN results in `results.md`** in the same format as the baseline.

- [ ] **Step 5: Commit.** Ask Lee first; the files are the three skill files and `results.md`.

### Task 3: REFACTOR — close loopholes, then add to the README

**Files:**
- Modify: `skills/murder-board/*.md` (as the failures require)
- Modify: `tests/murder-board/results.md`
- Modify: `README.md` (add a table row, a section, and the install line if the README lists one)

**Interfaces:**
- **Consumes:** the GREEN failures from Task 2.
- **Produces:** the final skill, plus a README entry in the same "**Inspired by** …" voice as the existing sections. It credits Bellotti, *Kill It With Fire*.

- [ ] **Step 1: List every GREEN failure and rationalization, verbatim.** Add a counter for each:
  - in the seat or grader prompt, using the right form for the failure;
  - in a rationalization table, if the failure is a discipline failure.

- [ ] **Step 2: Re-run only the scenarios that failed, 3 reps each.** Add a fresh (d) run if `end` or the missing-path case was touched.
  - Pass: all criteria. Scenario 6: across 3 runs, late-thread YIELDs to planted-weak answers are no more frequent than early-thread ones.

- [ ] **Step 3: Repeat Steps 1–2 until clean.** If the persistent-seat mechanics fail repeatedly (seats dropping their context, timeouts), stop and tell Lee before switching to the fallback.

- [ ] **Step 4: Add the README entry.**

- [ ] **Step 5: Commit.** Ask Lee first; the files are the changed skill files, `results.md` and `README.md`.
