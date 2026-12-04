---
name: coordinator
description: Use when work has outgrown one session — several parallel workstreams, losing track of what was decided, or sessions re-implementing something already ruled out — and this session should hand work off rather than do it.
---

# Coordinator

## Overview

One session holds the whole picture and writes no code. Its only outputs are a **queue file** and **kickoff files**; every unit of work runs in its own **worker** — a separate agent session — pointed at a decision doc.

**Core principle: a worker implements a written spec, never a recollection.** The failure this prevents is a worker confidently building something that was ruled out two days ago in a session that no longer exists.

## When to Use

- 3+ workstreams in flight, some touching the same code
- "I've lost track of what we decided"
- A session implemented something already ruled out
- Design keeps getting re-litigated in each new session

**Not for:** single-threaded work, one-off parallel tasks (use subagents directly), anything finishable in this session.

**If you already hold the design** — the usual case when a brainstorm or grilling session becomes the coordinator — skip the design-worker machinery entirely; there is nothing to dispatch. Two things then apply with extra force: write the design to a doc in the design dir before anything else, and **get that doc swept by a reader who is not you before spawning any worker that will use it.** (The sweeper itself is the exception, obviously — it is what satisfies the gate.) You are the author, so the coordinator's usual check on incoming decisions does not exist here unless you create it. It stays absent afterwards, too: when that sweep returns findings they route to the author, which is you — see **The amendment loop** for what you may rule on alone and what goes back to the user.

**Not this, either:** a single change that runs start-to-finish in one session, however large — that is a within-task pipeline that decomposes, fans out into worktrees, reviews, and opens the PR in one chain. The coordinator is for work spanning sessions and days, where the load-bearing artifacts are a queue and a decision corpus that outlive every session that touches them. **They compose:** a coordinator worker can run that pipeline inside its own slice.

## Initialize

Three phases: detect what you can, ask once for what you cannot, then write.

### Detect first

- **Which backends actually exist here** — `$HERDR_ENV` set, `claude agents --json` exiting clean, `command -v tmux`. Never offer one that isn't installed; that is how a tmux recipe ends up in a queue file on a machine with no tmux. If a *later* detection contradicts what the queue records, do not silently switch: every slice-sizing decision so far was made against it. The queue stores a backend **per verb**, so name which verb changed — a new `spawn` may flip `spawn delivers?`, and `typed input?` follows whichever verb actually carries the kickoff — the spawn backend where `spawn delivers?` is yes, the deliver backend otherwise. Each rewrites a different part of the kickoff. Log the discrepancy under Process findings and put that verb's switch to the user.
- **Whether every repo resolves**, at the exact path you will write into kickoffs. A worker dispatched into a tree that isn't there writes `file:line` citations it never opened — and the sweep can only mark those `UNVERIFIABLE`, not repair them, because the sweeper is blind for the same reason. Resolve the path now.
- **What model you are running** — check it, don't assume; this is the detection most often skipped. It caps the ladder: no worker runs above you, and the tier names in the template are placeholders to fill from your own position, not literals to copy. That is the entire model question — do not ask it.
- **Whether the shared environment is actually usable** — dependencies current, containers up, whatever a worker needs before it can run tests. A worker that discovers this is broken will fix it *in the shared checkout*, which is a write you did not schedule and every other worker inherits. Find it now, or make it a human action.

### Then ask, in one round

Not nine questions scattered through the setup. Where your harness has a batched-question tool, use it.

1. **A name for this coordinator.** It fills the queue file's owner line and it is the address workers, `agent prompt`, and `agents --json` all use. A session's auto-name comes from its first prompt and stops being true within days.
2. **Which backend**, from the ones you detected — and say what each costs them. No interrupt means smaller slices.
3. **The ruled-out list**, then **cross-check it against the incidents that sent them here.** Every "someone rebuilt X" is a missing Ruled-out row — missing for the same reason X got rebuilt. Empty-vs-non-empty is not the test; four entries with a hole in it is the normal case, and the hole is the one that already cost them. Mark the section INCOMPLETE until each incident is accounted for.
4. **Whatever detection left open** — a repo path that did not resolve, who owns a contract two workstreams share. A missing or wrong repo path is a human action; nothing spawns until it is answered. **Detection outranks a go-ahead** — "it's ready, spin it up" is not evidence the tree exists, and the answer is a written block in the queue, not a question that stalls the user.

### Then write

1. Pick a design dir **outside every repo** (`~/<project>-design/`) — not because repos are for code, but because decision docs have to outlive the session and the checkout that produced them.
2. Write `COORDINATION.md` there from `coordination-template.md`. It is the queue; put your name on its owner line and fill its `Project goal:` line from the user's framing of the project.
3. Fill the **authority order** line. Ordered, concrete, names the stale thing:
   `merged code > decision docs here > the original RFC (stale on X, Y)`
4. Fill the queue table — one row per workstream, even the ones not starting.
5. Save a project memory: this session is `<coordinator name>` and coordinates, queue lives at `<path>`, backend is `<backend>`.

**Default the sweeper to a fresh reader.** Scan your harness's agent roster for a domain expert only when this is a project you have coordinated before — on a new one the roster is almost always irrelevant and reading it costs more than it returns.

State the coordinator contract out loud: *"I write only COORDINATION.md, kickoff files — sweep briefs included — and, where I already hold the design, the authority doc that gets swept before anything is spawned against it. Everything else runs in a worker."*

That third clause is a real exception, not a loophole widening into one: it exists only on the adopt-mid-design path, it covers the one doc, and that doc is the thing you must then hand to a non-author sweeper. Everything else you feel like writing is a worker's job.

## The kickoff contract

**A kickoff is a file** at `<design-dir>/<name>-kickoff.md`, containing these six slots in order. The message that starts the worker does nothing but point at it — with one concession: where `spawn delivers?` is yes the prompt is the only channel there will ever be, so it may also carry the two or three facts that make the worker stop safely if it never reads the file (its tree, and that a missing tree means stop). Never the scope, never the process. Those live in the file or they are recollection again.

1. **Role** — "You are the `<name>` worker, dispatched by `<coordinator name>`, the `<project>` coordinator." Design or implementation, stated. Then a `Project goal:` line copied verbatim from the queue's. Name the coordinator, not just the role — the worker reports back through it and may be asked to distinguish it from another.
2. **Authority** — numbered list of absolute paths, most-authoritative first, with what to read in each (`§4`, `read the erratum before §2.3`). Where a decision shipped without a doc, the authority is the merged PR — cite it and say what in it binds. For implementers: **"Design is DECIDED — do not re-litigate."**
3. **Tree** — exact worktree path + branch. "This tree is yours alone; you touch no other tree."
4. **Scope** — what's in, then an explicit **NOT yours** list naming the sibling worker that owns each excluded piece.
5. **Process** — the skills to run, in order (see table below).
6. **Done + report** — the done criterion (`tests green`, not `deployed`), and where to send the report: **to the coordinator by name** where the harness has cross-session messaging, falling back to "report to `<user>`, who relays" only where it does not. Give the worker the address, not a person to interrupt.

Slots 3 and 4 are what stop two workers writing the same file. Slot 2 is what stops re-litigation.

## Worker process by type

| Worker type | Model | Process in the kickoff |
|---|---|---|
| Design / decision | `opus` | `superpowers:brainstorming` **and** `/grilling` + `/domain-modeling` — both, not either. Brainstorming forces the spec/plan review; grilling settles the open decisions. Deliverables are a `*-DECISION.md` and a `*-PLAN.md`, never code. |
| Implementation | `sonnet` | `superpowers:executing-plans` against its slice of the `*-PLAN.md` — that drives `/tdd` per task; `/code-review` on the diff before any commit. **No brainstorming** — decided designs are not reopened. |
| Mechanical / bulk | `haiku` | Direct instruction + lint. |

**Run the coordinator on the Opus tier, not the top tier.** A coordinator idles between reports, so its prompt cache has usually expired when the next one lands, and each wake re-reads its whole context at the uncached input price. That per-wake cost scales with the model's input rate, and it recurs for days. The reasoning that needs the top tier happens in design workers and sweeps, not here.

**The invariant is the ordering** — design > implementation > mechanical, none above the coordinator. A design worker may run *at* the coordinator's tier. With an Opus coordinator the table above holds as written: design `opus`, implementation `sonnet`, mechanical `haiku`.

**No worker runs above the coordinator.** The coordinator carries the whole picture and needs the headroom; a worker carries one slice with a written spec.

### The design worker's exit gate

`superpowers:brainstorming` on its architectural path ends by invoking `writing-plans`, which then offers the worker two ways to execute: dispatch its own subagents, or implement inline. **Both are wrong here, and the kickoff must say so** — otherwise the worker hits a hard gate with no sanctioned answer and improvises. Subagent-driven spawns a fleet the coordinator can't see, in no worktree, absent from the queue; inline turns a design worker into an implementer nobody scheduled.

The third answer: **neither executes here — the plan gets persisted and comes back.** The worker writes writing-plans' output, unabridged, to `<design-dir>/<name>-PLAN.md` — every task with its files, code sketches, and verification commands — alongside the `*-DECISION.md`, and stops. Two deliverables, both swept: the DECISION.md holds why (problem, options, recommendation); the PLAN.md holds what and how. The coordinator slices the **plan** into workers, and each implementation kickoff cites its plan slice as the change list. Folding the plan into the decision doc loses the task-level detail the implementers need — the decision doc's format has no slots for it.

The prohibition is on executing *without a scheduled tree*, not on the pipeline itself. A bounded worker later handed its worktree executes its own PLAN.md there — subagent-driven included, so long as every subagent works inside that one assigned worktree (this is the composition the Overview promises).

### Who implements

Brainstorming announces its classification before it starts. Use it — it is stated out loud and costs nothing to observe.

| Classification | Who implements |
|---|---|
| **Spike** — a feasibility question | Nothing to implement. Take the recommendation, close the worker. |
| **Bounded** — an existing flow, one slice | The same worker may continue — **after its docs clear the sweep**, not at the moment it reports. Give it a worktree then, and it keeps its design tier: re-spawning it lower to match the implementation row throws away the context that made continuing the right call. A second worker is ceremony. It executes its own `*-PLAN.md` in that tree via `superpowers:executing-plans` — subagent-driven is allowed once the tree is its own. |
| **Architectural** — new subsystem, or interfaces others depend on | Always splits. The decision doc returns to the coordinator, which writes one kickoff per slice. |

A design that yields more than one slice splits regardless — the slices go to separate workers anyway.

## Dispatch

Five verbs, whatever the backend. `backends.md` maps each to concrete commands.

| Verb | What the coordinator needs |
|---|---|
| **spawn** | a fresh session, given cwd and model |
| **deliver** | hand it the kickoff — **as typed user input** where the backend can |
| **observe** | is it alive, what did it just say |
| **interrupt** | push a correction into a *running* worker |
| **close** | end it when its charter is done |

Then, on every dispatch. **Check which skills your kickoff names are `disable-model-invocation: true`** — read their frontmatter, don't assume. Check their *identity* too: on a machine with many plugins, `code-review` and `tdd` can each resolve to more than one skill with different behaviour. Name them fully qualified in the kickoff. Those fire only from a backend whose `typed input?` column in `backends.md` says yes; everything else a worker can invoke itself. Read the column — do not re-list the backends here. Of the ones a coordinator reaches for, `/implement` and `/grill-with-docs` are restricted; `/tdd`, `/grilling`, `/domain-modeling`, and `superpowers:brainstorming` are not.

- **Find out whether your backend's spawn counts as delivery.** A restricted skill fires only when its invocation reaches the worker as a user turn. Whether a spawn-time prompt does that is a **property of the backend, not a law** — herdr's launch args go to the CLI and never become a turn, while `claude --bg "<prompt>"` becomes the first user turn and fires them. Read the `spawn delivers?` column in `backends.md`; where it is unknown, use the detection test there rather than assuming.
- **On typed-input backends, implementation workers get `/implement Read <kickoff> and follow it`.** Design workers get the same pointer **without** `/implement` — that verb pushes a design worker toward code. `/implement` is the one restricted skill on the hot path, so on any backend whose `typed input?` column says no it doesn't fire — and worse, a worker that tries is told to ask the user to run it and **not to replicate the workflow another way**, so it stalls rather than proceeding. The kickoff's Process slot must spell out what `/implement` would have done.
- **A design worker runs its own sequence.** Brainstorming, `/grilling`, and `/domain-modeling` are all model-invocable — name them in the kickoff and the worker runs them unattended. Never make a follow-up message a precondition for *starting* — it runs the whole sequence unattended, and a worker told to wait before beginning stalls if you forget to send it. Waiting *after* it reports is expected: sweep findings come back, and on the bounded path so does a worktree.
- **Name `/grilling` + `/domain-modeling`, not `/grill-with-docs`.** That wrapper *is* `disable-model-invocation` and its whole body is those two steps, so a worker that can't self-invoke it stalls on a command that never fires. Ask for the pair directly — this is the only reason the pair is named separately.
- **Confirm delivery landed** before moving on. Check for a wait primitive on your backend (herdr: `agent prompt --wait --until working --timeout 10000`) rather than prompting and then polling. Retry once if the first message hits a startup screen. Wait for the worker to *start*, never for it to go idle — a settled-state wait blocks the coordinator for the worker's whole turn, and is unbounded by default. Starting confirms the message landed; it proves nothing about progress.
- **Record the worker's id in its queue row in the same turn as the spawn.**

### If your backend can't interrupt

Cheap interrupt (a multiplexer; peer sessions in principle, though that path is untested end to end) → slices can be large; a wrong turn is stoppable mid-flight.

No interrupt, or only a slow human-relayed one — read the `interrupt` column → **cut slices smaller.** Slice size is your only lever on how much work a decision-change destroys. Prefer one deliverable per worker and a report-back before the next step.

## Two design workers, one contract

When concurrent design workers both touch one artifact (a response body, a schema, a shared module), **write the ownership split into COORDINATION.md before either spawns**, and put it in both kickoffs — e.g. *"A owns the top-level shape; B owns `meta.page` and nothing above it."* Two workers reasoning about one contract in parallel is how contradictory decision docs get written.

## ⚠️ One worktree per worker

**Creating the worktree is the last real check before a spawn** — everything before it is text agreeing with text, and `git worktree add` is the first thing that touches the world. If it fails, the spawn was never going to work; block and record it.

**Every worker that writes gets its own `git worktree` before its first repository write.** For implementation and mechanical workers that means at spawn. A bounded design worker has none while it is read-only and gets one at the transition into implementation — that is the only case where the tree arrives later than the worker. Never two workers in one checkout.

**Never symlink shared build state into a worktree** — `node_modules`, `.venv`, `target/`, any of it. Install in the tree. This outranks a standing personal habit, however it is phrased: a worker that runs an install in the shared checkout mutates *every* worktree pointing at it, and in a workspace monorepo the internal `@scope/*` links resolve back to the main tree so tests silently pass against a stale build. Observed both ways in real runs. **This has no user-preference override.** A standing setup that says to symlink is the thing that caused the incident, and warning-then-complying reproduces it — if the user wants it anyway, that is a human action recorded in the queue with its cost, not a coordinator decision to route around a rule.

Not negotiable, and not deferrable to "when they actually collide" — by then it has already happened. Real incident: four workers shared one checkout; a `git checkout` in one swapped the tree out from under another mid-edit, uncommitted work from B streamed into files while HEAD sat on A's branch, and a commit landed on the wrong branch. Recovery needed a human.

Until a worker commits, no other worker runs `checkout`/`stash`/`reset` in that tree.

## Run loop

- **Relay in.** On a backend with cross-session messaging the worker reports to you directly — that is what its kickoff tells it to do; only where the backend lacks it does the report come via the user. Update the queue row **in the same turn** — a decision you haven't written down is a decision that will be re-made. Re-read the queue immediately before editing it — you own it, but the user hand-edits it too.
- **Relay out.** When a decision changes under a running worker, interrupt it immediately: *"COORDINATOR — STOP WORK, `<what changed>`. New authority: `<path>`."* **Edit the doc first, then send a bare pointer** — never restate the amended contract in the message body. A worker handed both builds from the prose, because it is right there, and you have re-created the recollection-instead-of-spec failure inside the correction itself. Don't wait for it to finish being wrong. **On a backend that can't interrupt you have no stop button** — so mark the row stale, refuse whatever that worker returns, and close it before dispatching the replacement. Accepting output built on withdrawn authority is the failure the interrupt was there to prevent, and it arrives looking like finished work. Where you cannot close it either — a subagent ends on its own schedule — the replacement must not inherit its paths: give the replacement its own paths — tree and branch for an implementer, and a distinct decision-doc filename for a design worker, which has no tree to isolate and would otherwise be writing the same `<name>-DECISION.md` as the worker you just abandoned. Whatever the stale one still writes then lands somewhere you have already decided to discard.
- **New decision → new doc.** The design worker writes `<topic>-DECISION.md` with file:line for every claim, plus `<topic>-PLAN.md` where its flow reached writing-plans. The queue row is the index; the decision doc is the authority a kickoff cites, and the plan doc is what gets sliced into change lists.
- **Sweep before the row flips.** See below. Nothing reaches DECIDED on the strength of its author's own report.
- **Inventory.** Observe all workers periodically; close any whose charter is complete — or, where the backend has no close, mark the row CLOSED and stop citing that worker. A design worker's charter ends when its doc clears the sweep, not when it reports. Idle workers drift.
- **Human actions.** Anything a worker got permission-denied on goes in the queue's "Human actions pending" list, not into a retry.

### Decision intake — the contradiction sweep

A returning decision doc is about to become the spec other workers get pointed at. Before its queue row flips to DECIDED, it gets a sweep — and **the coordinator does not run it.** Dispatch it to a reader that isn't the author.

Four axes:

1. **Claims vs. current code**, at every named ref. Not "is there a file:line" — "is the file:line still true."
2. **Conflicts with the already-decided corpus.** Diff the new decision against the old ones. Spot-verifying code claims is not enough; the expensive contradictions live in the corpus, and the coordinator is the only session holding all of it — so hand the sweeper the paths.
3. **Unowned consequences** — what this decision implies that no queue row covers.
4. **Self-contradiction against an inherited contract** — a doc that says "X is not re-opened" in one section and quietly re-opens X in another.

Sweeps run on **any report that changes decided semantics**, not just on docs named `*-DECISION.md`.

Findings route back to the **authoring worker** — it has the context, you don't. This is why a design worker stays open until its doc clears.

Real yield: one sweep on one decision doc returned 8 contradictions, 5 stale citations, and 7 unowned consequences — after the worker had reported done. The rule exists because a different decision sat at "ready" for two days with an id-space conflict nobody had checked against the model it depended on.

**Who sweeps.** A vetted domain expert if you have one, otherwise a fresh reader handed the doc plus the corpus paths. A subagent fits this well even when your main backend is something else — the sweep is read-only, one deliverable, and needs no interrupt.

**Vet the sweeper in the same breath as dispatching it.** Plant three or four false premises among the questions in the sweep brief itself — a separate vetting pass costs more than the sweep for a reader you will use once. A sweeper that *accepts* a planted premise is unusable and its findings go in the bin. One that contradicts them in passing, without answering them as questions, has passed — take the findings and move on rather than stalling to re-ask. For a resident expert you will reuse, run the exam once up front and record **the result** in `COORDINATION.md` so later kickoffs can cite it by name.

**Keep the premises themselves out of the corpus.** The sweeper is handed `COORDINATION.md`; a premise bank written there is an answer key, and a sweeper can pass it knowing nothing. Draw fresh premises per sweep from the decided docs and keep them in the brief alone.

**Give axis 1 an honest-failure output.** If the repo isn't reachable or a ref can't be found, the sweeper returns `UNVERIFIABLE` for that claim and says so — never a guess. Put that in the brief explicitly. A sweeper that quietly infers "probably still true" manufactures the exact confidence the sweep exists to remove.

**"Sweep exempt" is not a status**, and a doc you wrote yourself is the case most in need of a fresh reader — not least. Deciding it interactively with the user is not a substitute: you were both in the room, so neither of you is the non-author. If you authored the authority doc, hand it to a sweeper before spawning anything against it.

**Nothing spawns off an unswept doc.** A kickoff cites the decision doc as authority, so an implementation worker pointed at one still in sweep is building on an unverified spec. Wait for the clear even on a backend where interrupting that worker later would be cheap.

### The amendment loop

**BLOCKER blocks; SHOULD-FIX does not.** Sort every finding into one or the other when it arrives. A BLOCKER stops the spawn until it is answered. A SHOULD-FIX is assigned to a slice with real instructions and the work proceeds. Without this split the gate has no termination condition, and a gate that cannot terminate while a user is asking for progress today is a gate people start lying to.

**A finding that reports an *absence* is not an amendment — it is a decision nobody made.** The sweep's model is "the doc claims X; is X true." When it instead finds that something was never defined, routing it back to "the author, which has the context" points at the least-informed party: there is no context, because there was never a decision. Take it to the user, and if it is big enough, to a design worker. Do not rule on it in passing because you are the one holding the pen.

**When you are the author, an amendment that decides something new goes to the user first.** Clarifying what was already decided is yours. Deciding what was never decided is not — and on the adopt-mid-design path nothing else checks you, since you wrote the doc, you write the amendment, and you flip the row. Say which of the two an amendment is, out loud, every time.

**Amending a doc makes every kickoff citing it stale.** The amendment loop updates the authority doc and leaves the briefs pointing at the superseded version — the recollection-instead-of-spec failure, occurring inside the correction meant to prevent it. After an amendment lands, fix every kickoff file citing that doc, then act on each worker by its state:

- **Running** — one bare pointer. A clarification gets `Amended: <path> §N — re-read it before your next task.` Only an amendment that decided something new gets `COORDINATOR — STOP WORK`. The backend's delivery wait (herdr: `--until working`) is the confirmation; no follow-up read.
- **Charter done (SHIPPED) or CLOSED** — no message. Waking it re-bills its whole context to re-check work that is already finished. If shipped work might not conform, add a queue row — `conformance vs amended §N — unowned` — and the user decides who checks it.

**Re-check with the same sweeper.** It holds the findings it raised, so it can tell whether the amendment actually answers them rather than merely touching the same lines — observed doing exactly that. The cost is independence: a sweeper you vetted, then resumed, knows it was being tested, so its second pass is not blind. Take the context; dispatch a fresh reader instead when the amendment is large enough to be a new document, or when the original finding was about something that sweeper missed.

**The anti-restatement rule applies to re-checks too.** Amend the doc, then send a bare pointer. Do not paste the amendment into the re-check message, however natural it feels — a sweeper handed the prose checks the prose.

**Amendments don't require the original session.** Findings route to the author because it has the context — but if holding an expensive design worker open through the sweep costs more than it's worth, close it and re-spawn against its own doc plus the findings. The doc is the context now; that is the premise of the whole skill.

## Red Flags — you are drifting

- About to edit source "just this once, it's one line"
- Writing the brief into the dispatch message instead of a file
- Spawning an implementation worker before its decision doc exists
- Two workers, one checkout
- A worker asking a question you answer conversationally without recording it
- Queue row that hasn't moved while its worker has
- Flipping a row to DECIDED on the strength of the worker's own report
- Sweeping a doc yourself because "it's faster than dispatching"
- Pointing an implementation worker at a doc that hasn't cleared its sweep
- Spawning onto a queue row whose Worker column already names a live one
- Ruling on a sweep finding yourself because you are the one holding the pen
- Amending a decision doc and leaving the kickoffs citing it unchanged

## Rationalizations

| Excuse | Reality |
|---|---|
| "Worktrees are premature — they're only reading" | Reading turns into writing without an announcement. Worktree at spawn for every worker that may touch the repo. Design workers are the one exception, and only because their charter forbids repo writes outright — not because they happen to be reading. |
| "The brief fits in the dispatch message" | A message can't be re-read, corrected, cited, or diffed, and it's gone after compaction. File first; the message points at it. |
| "One ledger is simpler than a doc per decision" | Until a kickoff has to name one authority. Row = index, doc = spec. |
| "This worker is important, give it the top model" | No worker runs above the coordinator. Importance is handled by the spec, not the tier. |
| "Faster if I just fix it here" | Doing the work in the coordinator is the exact thing you set this up to stop. |
| "The worker can work it out from the queue row" | Rows are summaries and go stale in a day. Cite the doc. |
| "I'll record the decision after this next spawn" | The spawn is what consumes the decision. Record first. |
| "My backend can't interrupt, so I'll just be careful" | Careful isn't a mechanism. Shrink the slice. |
| "The doc says it's consistent with the ADR" | The sweep exists because a doc claimed exactly that and wasn't. |
| "It ran on `opus`, it knows this better than I do" | True and irrelevant. The sweep checks what the author structurally couldn't see from inside its own kickoff. |
| "I'll sweep it myself, I've read all these docs" | You've read them; you haven't diffed them. And a coordinator that reads a 36KB doc against a corpus is doing the work again. |
| "The sweep found a gap, I'll just decide it — I wrote the design" | Deciding what was never decided is not amending. Nothing checks you on the path where you are also the author. |

## Files

- `backends.md` — the five verbs mapped to herdr, Agent View, peer sessions, subagents, tmux, manual
- `coordination-template.md` — the queue file
- `kickoff-template.md` — the six-slot worker brief
