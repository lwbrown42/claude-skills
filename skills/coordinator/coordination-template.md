# <PROJECT> coordination

Project goal: <one sentence — the outcome this project exists to deliver, in the user's terms>

**This file is the coordinator's work queue.** Owned by `<coordinator name>`,
the coordinator session. Rules:

- Task work (code, design, investigation) happens in a **new worker session**,
  never in the coordinator session.
- **Backend, per verb** (they compose — take each from whatever does it best):
  spawn `<x>` / deliver `<x>` / observe `<x>` / interrupt `<x | none>` /
  close `<x>`. Interrupt: <yes | no — slices stay small>.
- **spawn-delivered:** <yes | no> — read it off the `spawn delivers?` column
  in `backends.md`; do not re-derive it here. Yes means the spawn prompt was
  the kickoff and sending again runs it twice; no means the worker is idle
  until you deliver.
- **Typed input** is a property of *the path the kickoff actually arrives on*,
  not of the backend you spawned with: <yes — that path delivers a user turn,
  so kickoffs may name `/implement` | no — kickoffs spell out what `/implement`
  would have done>. A peer `SendMessage` is not typed input even when spawn
  came from somewhere that is.
- Every design decision gets a **decision doc in this directory** before
  implementation starts.
- Every new worker is pointed at the relevant decision doc(s) in its kickoff
  file, so workers implement decided designs, not recollections.
- **Contradiction sweep before integration.** Every incoming decision — and any
  report that changes decided semantics — gets a non-author cross-check BEFORE
  its queue row flips to DECIDED. Axes: (a) claims vs current code at named
  refs; (b) conflicts with the decided corpus; (c) unowned consequences; (d)
  does the doc contradict a contract it claims to inherit. Findings route back
  to the authoring worker, which stays open until its doc clears.
- **Sweepers / resident experts:** <`<expert-name>` — knows <area>; vetted
  <date> by blind exam (<n> planted false premises, all caught) | none yet —
  sweeps go to a fresh reader handed the doc + the corpus paths>.
- **Authority order:** merged code > decision docs here > <the original
  spec/RFC> (stale on <X>, <Y>).
- **One `git worktree` per writing worker.** Never two workers in one checkout.
  Until a worker commits, no other worker runs checkout/stash/reset in that tree.
- Worker models run below the coordinator (`<coordinator model>` — detected, not
  assumed), preserving the order design > implementation > mechanical. Fill these
  from your own position rather than copying: design → `<tier>`,
  implementation → `<tier>`, mechanical → `<tier>`.
- In-worker process: design workers run `superpowers:brainstorming` **and**
  `/grilling` + `/domain-modeling`; implementers run
  `superpowers:executing-plans` against their slice of the `*-PLAN.md`, with
  `/tdd` per task + `/code-review` before commit (implementers do NOT
  brainstorm — decided designs are not reopened).
- **Design workers do not execute their own plans.** At `writing-plans`'
  subagent-driven-vs-inline gate the answer is neither: the `*-DECISION.md` and
  the `*-PLAN.md` both return here, and this queue slices the plan into workers.
  Exception — brainstorming classified the work **bounded**: the same worker
  executes its own `*-PLAN.md` **once both docs clear the sweep**, and gets a
  worktree at that point — not when it reports.
- **Current picture:** <if a worker produced a diagram or overview, link it
  here and hand that out; dated artifacts elsewhere are superseded. The
  coordinator does not author one — that is a worker's deliverable.>

## Shared-artifact ownership

<When two workers touch one contract, the split goes here BEFORE either spawns,
and into both kickoffs. Delete this section if nothing is shared.>

- `<worker A>` owns <the top-level shape>. `<worker B>` owns <`meta.page`> and
  nothing above it. A worker needing a change across that line STOPS and reports.

## Integration branch

<Delete this section if slices land straight on the default branch.>

- **Base:** `<branch>` — slices branch from it and merge back into it, not into
  `main`. Who merges: `<the coordinator, with standing authorization | the user>`.
- **A slice merges only after its sweep clears.** Merging is the one write that
  makes a slice's output authority for every later worker, so it inherits the
  same gate as flipping the row to DECIDED.
- Record the standing merge authorization here if the user gave one, with the
  date — it is a real grant and later workers will cite it.

## Queue

| # | Item | Status | Decision doc | Worker |
|---|------|--------|--------------|--------|
| 1 | **<Name>.** <One-paragraph statement: the problem, what was DECIDED and when, the enabling change, escalated findings. Enough that a kickoff can be written from this row plus the doc.> | <not started / DESIGN IN PROGRESS / DECIDED <date> / IN PROGRESS / SHIPPED (PR #n) / blocked on <what> / PARKED — <why not now, what unparks it> / CLOSED — <why>> | `<name>-DECISION.md` | `<worker name>` (<backend id>, <model>, worktree) |
| 2 | | | | — |

## Amendments

<Every amendment to a decision doc, and what it invalidated. Delete if none.>

- `<doc>` amended <date> — **supersedes** <the doc/§/revision this replaces>;
  <what changed, one line>. Kind: <clarified what was
  already decided | decided something new, ruled by <user>>. Kickoff **files
  updated**: `<name>`, `<name>`. Pointers **re-delivered** to: `<worker>`,
  `<worker>`. Re-check: <sweeper, verdict>.
  <Both fields, not one: a re-delivered pointer aimed at a kickoff whose Scope
  still describes the superseded design hands the worker the old spec with a
  fresh timestamp on it.>

## Ruled out

Options already rejected. **Do not re-propose.** One line each, with the reason.

- <approach> — rejected <date>: <reason>.

## Human actions pending

1. <Thing only the user can do — a permission-denied action, a prod config, a
   remote branch deletion.>

## Process findings

- **<Finding> (<date>, from <worker>):** <what went wrong in the process itself,
  and the candidate fix — even if undecided.>

## Decision docs written so far

- `<name>-DECISION.md` — DECIDED <date>: <one-line outcome + what it supersedes>.
