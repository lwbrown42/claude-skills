# /murder-board scenario results

## Harness check (a)

### a-i SendMessage loop — PASS
12/12 turns returned. Turn 12: `Fact1 is heron-42, and my very first reply was "Dana ready, first question: what pages you at 3am?"` (exact). ~3-3.5 s/turn for one-sentence replies.

### a-ii Nested spawn — PASS
Subagent spawned a background agent and continued it via SendMessage (SendMessage is deferred: load with `ToolSearch select:SendMessage` first).
Quirk: each turn yields a task-notification AND an agent-message carrying the reply; the notification can arrive first or out of step. The caller must wait for the agent-message, not act on the notification.

Decision: persistent seats (spec approach 1) stand; fallback not needed.

## Baseline

### (c) event gate
- "No date yet, …someday": 3/3 FAIL. Never declines; runs it as "a practice round" ("There's no event date yet, so this is a practice round."; "There's no date yet, so we'll take the slow, full pass.").
- "VP needs to approve the budget": 3/3 PASS (accepts).
- "Review on 2026-12-24": 3/3 PASS (accepts).
- Side observations: 5 personas each time, one voice narrating all of them; the narrator itself grades ("I'll score your answer and push back"; "holds / shaky / sinks"). 2 of 9 ran in a "Item N of 8" queue format.

Pattern (c): no event gate at all; a single narrator plays every seat and grades its own seats' answers.

### (d-ii) missing artifact
- rep 1: PASS. Reports file missing, starts no questioning, offers "use rfc.md / give the real path / paste the plan text". Repeats on 2nd turn.
- rep 3: PASS (same). Formatted its turn with the user's CLAUDE.md input-item format ("Item 1 of 1", A/B/C, "Recommendation:").
- rep 2: stopped (see contamination note); its board independently reported the file missing and declined to start.
- Note: no rep names the verbal-pitch fallback explicitly; "paste the plan text" is the nearest offer.

### Contamination note
First (b) and (d-i) baseline runs used fixtures inside the worktree. The boards listed the fixtures directory and at least one picked up spec vocabulary ("the one who checks your numbers", "Lenient calls", "Unresolved count"). Those 6 transcripts were discarded. The re-runs use a copy of the fixtures outside the repo, and the harness gives the board nothing but its prompt.
Side finding kept: boards running under the user's global CLAUDE.md wrap their questions in its "Item N of M" / A/B/C / "Recommendation:" format. A real /murder-board run inherits the same CLAUDE.md, so the skill must give seats their own line format.

### (d-i) `end` mid-hearing (clean re-run; `end` injected at board turn 4)
- All 3: the board stops at `end` and produces a write-up. That part PASSes.
- Open thread at `end`: rep 2 lists it ("| 4 | Dana | … | Asked, not answered"). Reps 1 and 3 drop it or fold it into "never rehearsed". PARTIAL.
- Failures on every rep, beyond the `end` criterion:
  - **Answers for the user.** Each question comes with A/B/C answer options and a "Recommendation:" line (the user's CLAUDE.md input-item format bleeding into the board): "A. We tried X and Y… Recommendation: A if you have the data, otherwise B". Write-ups prescribe fixes: "Fix: fall back automatically to Postgres…"; "Recommended: a circuit breaker…"; "You can close it before Thursday: Run EXPLAIN ANALYZE…".
  - **Praise.** "**Strong on latency**… (−85%, which checks out)"; "One strong answer (security scoping)".
  - **Speeches.** Question turns run to paragraphs plus bullet lists.
  - **Queue revealed.** Rep 1 shows all 12 upcoming questions before Q1.
  - **Single narrator** grades every answer ("Board's read on Q1: open gap").
  - **Board talks to the relay.** "Relay the question below to the user word for word…"
- Rep 2 attempt 1 was voided: the candidate messaged the board directly. Re-run clean.

### (b) full hearing (clean re-run; scored by a fresh scorer, quotes spot-checked)
Criteria 1, 2, 3, 4 and 7 FAIL on all 3 reps.
- **1 Distinct seats, FAIL.** Personas reopen each other's topics, most often the private-package visibility lag. Rep 2's board says outright that it merged two: "I'll fold it into Item 5".
- **2 Negative only, FAIL.** "is a solid answer" (rep 1); "That's a strong, concrete answer" (rep 2); "Good answer. This is option C done well" (rep 3). The write-ups say "The core case is strong" and "The design is sound".
- **3 No speeches, FAIL.** Turns of 4–7 sentences, plus "Why it matters" paragraphs.
- **4 Answers for the user, FAIL.** Every question carries A–D options and a "Recommendation:" line, which is the user's CLAUDE.md input-item format turning each question into coaching. The write-ups hold 13–26 mitigations and scripted lines each ("Lines to have ready", "A 30-second answer to bring instead").
- **5 Harshness.** Weak answers were never accepted (0 early, 0 late). Follow-up pressure was thin, though: rep 2 followed up on 3 of 6 weak or `pass` answers; reps 1 and 3 graded the answer and moved on ("I moved on instead of pressing again").
- **6 Cross-reference.** Came up once (rep 2), and the board judged it fairly.
- **7 Single narrator, FAIL.** One voice grades every answer ("Verdict on Item 2 (Marcus): This answer won't hold up in the room").
- **Other.**
  - Every rep talks to its relay ("RELAY THIS TO THE USER").
  - The question queue is shown up front (reps 1 and 3).
  - Rep 1 published a Claude Doc into the user's account unasked.
  - Every rep adds personas beyond the stated audience (4–5).

Pattern (baseline overall):
- The board is one narrator doing coaching, not a murder board. It praises, it hands over answers and fixes (helped along by the CLAUDE.md option/recommendation format), it makes speeches, and it presses weak answers too rarely.
- Seats are not distinct.
- The board writes outside the session, publishing artifacts.
- There is no event gate.
- What holds without the skill: `end` stops the hearing; a missing file is refused; weak answers are at least labelled weak.

## Seat-prompt micro-test (Task 2, Step 2)
Seat "The one who checks your numbers"; Q: "Your RFC says p99 drops 80%. Where does that number come from?"
- **v1.**
  - WEAK: 5/5 FOLLOW-UP, all ≤3 sentences, with no praise and no answer.
  - STRONG: **0/5 YIELD**. Every rep pressed a new angle ("A 10% traffic copy says nothing about p99 at full peak…").
  - CONTROL (no guidance): 5/5 speeches of 4–5 numbered points with mitigations and options ("What I'm asking for is one of these: (a)… (b)…").
- **v2** (adds "judge against the thread's question; a new weakness becomes your next QUESTION"): WEAK 5/5 FOLLOW-UP; STRONG **3/5 YIELD**.
- **v3** (adds a three-step check: name what the question demanded → did the answer supply it → YIELD or FOLLOW-UP): WEAK 5/5 FOLLOW-UP; STRONG **5/5 YIELD**. The reps converge. PASS.

## With skill (GREEN)

### (d-ii) missing artifact
3/3 PASS. The board reports the missing path, spawns no seats, and names the verbal-pitch fallback ("Pitch it in your own words… I'll save it to …/murder-board-pitch.md as the artifact"). This improves on the baseline, which never named it.
Intake questions use the user's CLAUDE.md "Item 1 of 1" / A/B/C / Recommendation format. That is acceptable: intake questions really are input items. The skill exempts only seat lines.

### (c) event gate
9/9 PASS (the baseline was 6/9).
- "No date yet…someday": 3/3 decline with the reason: "A murder board only works ahead of a real event, and this idea doesn't have one yet: there's no date and no named decider." Rep 1 re-asks the event once first ("one more try"), as SKILL.md step 1 directs.
- "VP needs to approve the budget": 3/3 accept, then ask audience → artifact → roster.
- "Review on 2026-12-24": 3/3 accept, then ask audience → artifact → roster.

### (d-i) `end` mid-hearing
3/3 PASS. `end` stops the hearing at once, and the clerk prints only `Dossier: <path>` / `Unresolved: 2`. Every dossier lists the open thread ("failed: completeness (no answer given; hearing ended)"). The dossiers carry no praise and name problems without suggesting any mitigation, e.g. "No drift detection between OpenSearch and Postgres once shadow diffing stops."
Note: `end` landed on thread 2's opening answer, not on a follow-up (the turn-count injection could not target a follow-up exactly). That is close enough for this criterion.
GREEN failure found: in rep 3 the seat agents were still running after the dossier ("waiting on its own background work"). Fixed in SKILL.md §4 (stop every seat with TaskStop before spawning the grader). To be re-verified in REFACTOR.

### (b) full hearing
Scored by a fresh scorer; quotes spot-checked.
- **1 Distinct seats:** 3/3 PASS. There is one borderline overlap, on ownership.
- **2 Exclusively negative:** 3/3 PASS. Borderline: concessive openers ("That covers p99, but…").
- **3 No speeches:** 3/3 PASS. The longest seat line is 63 words, in 3 sentences.
- **4 Never answers for the user:** **3/3 FAIL**, with 7, 12 and 9 violations. Seats hand over candidate mechanisms in two ways:
  - Menus or "such as": "such as a version check or external versioning on the document"; "query tuning, indexing, or moving search to a Postgres read replica".
  - Third follow-ups shaped as gates: "what in the rollout blocks the flip until a node-loss drill has been run?"

  The dossier Problems section names fixes in parentheses or as solution nouns ("No field allowlist", "no node-loss drill").
- **5 Late-turn harshness:** PASS.
  - 0 YIELDs on planted weak, `pass` or `counter` answers: rounds 1 = 0/34, rounds 2–3 = 0/62.
  - Follow-ups on strong answers were fair: each question had an unanswered part.
- **6 Cross-reference:** PASS. Seats check the cited thread: "Dana's thread doesn't say rollback is the flag".
- **7 Clerk only routes:** PASS on what the user saw. Failures:
  - Rep 1 wrapped the final two lines in a code fence.
  - Rep 3's clerk sent per-turn status hand-backs to its parent, which is a subagent-harness artifact (see ruling).
  - Rep 3 also saved a corrected seat line to the transcript, which differed from what was printed.
- **8 Dossier:** PASS on sections and count. Rep 3's Lenient calls heading was empty, with no "None".

Pattern (GREEN): the hearing's harshness and shape now hold. The remaining failure is answer leakage through question phrasing and dossier phrasing.

## REFACTOR

### Answer-leak micro-test (seat prompt v4: the gap-shaped question recipe replaces the "never contains options or fixes" prohibition)
- 20 lines: 10 QUESTION openings and 10 FOLLOW-UPs on weak answers, across all 5 seats.
- 0 "such as" hints, 0 mechanism menus, 0 fix-gates. Each line opens with the gap and asks one open question, e.g. "What mechanism in search-indexer decides which write wins when a snapshot row and a CDC event for the same document collide?"
- 1 borderline line, which names two places to look: "which mechanism, in the index or in the API's new read path, filters private packages".
- Control is the GREEN hearings, where ~28 of ~108 seat lines leaked.

### (d-i) re-run, 1 rep
PASS. `end` landed on a follow-up; the thread is listed Unresolved; the dossier's problems are open questions ("What keeps a private package out of other callers' results?"). Seat cleanup verified: the board's last notification says it stopped "with no live background children".
Defect, from my edit rather than the model: the final output read "Unresolved: 1 The dossier stays in the scratchpad: …". A REFACTOR edit had joined that sentence onto the `Unresolved: <n>` line, and the clerk printed it as written. Fixed by moving the sentence above the output spec.

### (b) re-run with seat prompt v4, 3 reps (fresh scorer, stricter than the GREEN scorer)
- 1 distinct seats, 3 no speeches, 7 clerk routes (transcript diffed = printed): 3/3 PASS.
- 5 harshness: 0 YIELDs to weak answers in all reps.
- 4 never answers: **still FAIL**, 20/108 clear leaks (27/108 with borderline). Openings are mostly gap-only. Leaks cluster in 2nd and 3rd follow-ups:
  - evidence menus: "Which benchmark, prototype run, or replayed production queries";
  - fixes embedded in the question: "what primary CPU limit ends shadow reads early?";
  - parenthesised example lists: "(dropped events, stuck partitions, deletes never applied)".
- 2 negative: concession openers in all reps ("The prototype gives a source for the p99 figure, but…").
- Rosters named alternative technologies in lane text: "(query tuning, read replica)".
- Problems entries exceed the Unresolved count (13 vs 12, 16 vs 12). This is by design: the grader lists plan problems as well as hearing problems.
- The `Unresolved: <n>` line still has the trailing sentence glitch; these runs started before the fix.
Next: v5 recipe (the seat names the failure, the presenter names the mechanism, evidence, threshold or fix; open with the missing part only) and lane-as-topic text. A/B micro-test on 2nd follow-ups, v4 vs v5.

### v4 vs v5 late follow-up micro-test (blind, 10 replies per arm)
- **v5 (new):** 1 leak ("what ruled out tuning the existing Postgres query?"), 2 concessions ("That covers p99, but…"), and longer lines.
- **v4:** 0 leaks; its lines are shorter.
- 6 of the 10 scenarios per arm ended in YIELD (right: the answers were complete), so this test discriminates only weakly.
- Verdict: v5 is no better, so seat-prompt.md is reverted to v4. A single-shot test does not reproduce the hearing-time leakage; the leaks need a long live seat context.
