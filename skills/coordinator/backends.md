# Backends

A coordinator needs five verbs from whatever carries its workers — spawn, deliver, observe, interrupt, close. The table adds two properties that change how you write a kickoff (`spawn delivers?`, `typed input?`) and one capability the *worker* needs (`report`). Pick a backend at init and know which of these it actually has.

**The rows are not exclusive — mix them.** A real run used herdr to spawn, interrupt and close its workers while the workers reported back over peer messaging, which is a capability herdr does not have at all. Take each verb from whichever backend does it best; the only column that must come from one place is **deliver**, since that is what decides whether restricted skills fire.

| Backend | spawn | spawn delivers? | deliver | typed input? | observe | report | interrupt | close |
|---|---|---|---|---|---|---|---|---|
| **herdr** | `agent start` | no | `agent prompt` | **yes** | `agent read` | worker `SendMessage`s you | `agent prompt` | `pane close` |
| **Agent View** | `claude --bg` | **yes** | spawn, then `--bg --resume` | **yes** | `claude agents --json` | worker `SendMessage`s you; `state: done` | **none** | `claude stop` |
| **tmux** | `new-window` | no | `send-keys` | **yes** | `capture-pane` | worker `SendMessage`s you | `send-keys` | `kill-pane` |
| **Manual tabs** | human | no | human pastes | **yes** | human reports | human relays | human pastes — slow, slice small | human |
| **Peer sessions** | human opens it | no | `SendMessage` | **no — wrapped** | `ListAgents` | worker `SendMessage`s you | `SendMessage` | human |
| **Subagents** | `Agent` | **yes** | spawn prompt; `SendMessage` for follow-ups | **no** | task notification | returns to the parent | **none** | ends itself |

**`report` is what fills the kickoff's report slot.** It is independent of `spawn` — a worker started over herdr or tmux is still a peer session and messages the coordinator by name, which is why backends compose. Only manual tabs fall back to human relay.

**`spawn delivers?` is the column that prevents both double-sends and idle workers.** Yes means the spawn prompt is already the kickoff and a second send re-runs it. No means the worker is sitting idle until you deliver — a human-opened peer session is spawned but not briefed. Read it here rather than re-listing the backends anywhere else; every inline enumeration of this has so far missed a row.

**The "typed input?" column decides how you write the kickoff's Process slot.**

Skills marked `disable-model-invocation: true` fire only when their invocation arrives as a user turn. Keystroke channels deliver that, and so does a launch-argument prompt that becomes the first turn; message-passing channels do not — a peer `SendMessage` arrives wrapped in `<cross-session-message>` framing, and a subagent's prompt is a system-level string. Both read as content, not as a command the user typed.

**Two mechanisms enforce it, and the second one bites** (probed 2026-08-18). A restricted skill is *absent from the worker's skill listing* — so it doesn't know the skill exists — and if it invokes the name anyway it gets back: *"cannot be used with Skill tool due to disable-model-invocation. Ask the user to run /implement themselves … Do not replicate this skill's workflow by other means."* So a conscientious worker handed `/implement` on a message-passing backend does not quietly proceed — it is instructed to **stop and ask the user**. The kickoff must carry the process itself, or the worker stalls on a permission it cannot get.

**Most skills are not restricted.** Check the frontmatter of the ones your kickoff names rather than assuming. `/implement` and `/grill-with-docs` are restricted; `/tdd`, `/grilling`, `/domain-modeling`, and `superpowers:brainstorming` are not, so a worker on any backend can run those itself.

- **Typed-input backends:** name the slash commands. Split spawn from deliver **only where `spawn delivers?` says no** — there the kickoff has to arrive second. Where it says yes, delivering again re-sends the kickoff.
- **Message-passing backends:** the restricted ones get nothing, and not silently — **spell those out in prose.** Write what `/implement` would have made the worker do.

Detection, when unsure: spawn a **throwaway session with a synthetic kickoff** naming a restricted command, and watch whether it actually runs. If it never does, you are on a message-passing channel — rewrite the Process slot and record it under Process findings. **Never run this probe against a live worker.** On a backend where spawn is already delivery, a second send re-runs the kickoff, and on an implementation worker that means executing it twice.

---

## herdr

Full interrupt, full observe. The reference backend. **Commands verified against the CLI 2026-08-18.**

**Implementation worker** — own worktree, own tab:

```bash
PANE=$(herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd <worktree> \
  --label "<label>" --no-focus \
  | python3 -c "import json,sys; print(json.load(sys.stdin)['result']['root_pane']['pane_id'])") \
  && herdr agent start <name> --kind claude --pane "$PANE" -- --model sonnet

herdr agent prompt <name> "/implement Read <design-dir>/<name>-kickoff.md and follow it. You are the <name> worker." --wait --until working --timeout 10000
herdr agent read <name> --source recent --lines 8
```

**Design worker** — no tree, split off the coordinator. Different JSON path (`result.pane`, not `result.root_pane`), and no `/implement`:

```bash
PANE=$(herdr pane split --pane "$HERDR_PANE_ID" \
  --direction right --cwd <repo> --no-focus \
  | python3 -c "import json,sys; print(json.load(sys.stdin)['result']['pane']['pane_id'])") \
  && herdr agent start <name> --kind claude --pane "$PANE" -- --model opus

herdr agent prompt <name> "Read <design-dir>/<name>-kickoff.md and follow it. You are the <name> design worker." --wait --until working --timeout 10000
```

No follow-up prompt needed — the design worker self-invokes its whole sequence.

**Chain the split/create and the `agent start` in one invocation** (`… && herdr agent start …`). Shell state does not persist between calls, so `$PANE` has to be consumed where it is created. Everything after that addresses the worker by name, so no variable needs to survive.

Inventory and close:

```bash
herdr agent list
herdr pane close <pane-id>
```

`agent prompt` takes `--wait [--until STATUS] [--timeout MS]`, so delivery confirmation is a flag, not a poll. **Wait for `working`, never for `idle`.** Bare `--wait` and `--until idle` both block until the turn *settles* — for an implementation worker that is the entire task, and without `--timeout` it is unbounded, which parks the coordinator. `--until working --timeout 10000` returns the moment the worker picks the prompt up; if it never does (startup screen), the call fails with `agent_prompt_stalled` and you retry. Keep the timeout above 5000ms — below that you get a bare `timeout` instead of that diagnosis. `agent wait` and `pane wait-output --match/--regex` cover the same need when you need to watch for specific output.

Never rely on focus to place a worker. `herdr tab create` takes `--workspace "$HERDR_WORKSPACE_ID"` — always pass it. `herdr pane split` has **no** `--workspace` (it errors); it is pinned by `--pane "$HERDR_PANE_ID"` instead. `agent start` / `agent prompt` address the pane or the agent by id/name, so they need neither. If a first prompt stalls against the startup screen, retry once.

## Agent View

Claude Code's own background-session manager (`claude agents`, 2.1.237+). **Verified 2026-08-19.** The best `observe` of any backend here, and the only one whose spawn prompt arrives as a **user turn** — restricted skills fire from it, so there is no second delivery step. (Subagents also deliver at spawn, but their prompt is not a user turn.) No interrupt.

**Implementation worker:**

```bash
claude --bg --name <name> --model sonnet \
  "/implement Read <design-dir>/<name>-kickoff.md and follow it. You are the <name> worker."
```

**Design worker** — same, without `/implement`, and `--model opus`.

```bash
claude agents --json                                   # observe: id, name, cwd, state, waitingFor
claude --bg --resume <sessionId> "<message>"           # deliver a second message
claude stop <id> && claude rm <id>                     # close
```

- **The spawn prompt becomes the first user turn**, so `/implement` fires — no separate deliver step. Probed: a session spawned this way reported the skill ACTIVE and named the injected instruction block. This is the counter-example to assuming a launch argument never fires restricted skills.
- **Always pass `--name`** — it is the id your queue row cites. Without it Claude auto-names the session from its content, and the name drifts as the work does.
- **Launch from the worker's worktree**, and settle the isolation question **once at init, not per spawn.** `claude --bg` runs in the cwd you invoke it from and creates no tree of its own unless you pass `-w/--worktree` — but a `bgIsolation` setting can relocate it. Spawn one throwaway session **with its own `--name`**, select that row from `claude agents --json` by name, check the `cwd` it reports against the directory you launched from, then `claude rm` its current short `id`:

```bash
cd <worktree> && claude --bg --name cf-cwd-probe "Reply OK and stop."
claude agents --json --all | python3 -c "
import json, sys, os
rows = [a for a in json.load(sys.stdin) if a.get('name') == 'cf-cwd-probe']
assert len(rows) == 1, f'expected exactly one probe row, got {len(rows)}'
got, want = os.path.realpath(rows[0]['cwd']), os.path.realpath('<worktree>')
assert got == want, f'bgIsolation relocated the worker: {got} != {want}'
print('cwd honoured; probe id', rows[0]['id'])
"
claude rm <short-id-from-that-row>
```

Selecting by name matters — the list carries every session on the machine, and the short `id` changes across a `--resume`. Verifying after a real spawn is too late: the spawn prompt is already delivered, so the worker is reading a kickoff whose tree path you have not yet confirmed.
- **Track three ids, not one.** The queue row needs the `--name` you chose, the stable `sessionId`, and the current short `id`. `--resume` takes the `sessionId` and mints a **new** short `id`; `stop` and `rm` take the current short one. Update the row after every resume, or you will stop a session that no longer exists.
- **Observe with `--json`, not `logs`.** `claude agents --json` gives structured `state` (`working` / `blocked` / `done` / `failed` / `stopped`) plus `waitingFor` when a worker needs you. **Add `--all` whenever you are reconciling a queue row** — plain `--json` covers live sessions plus background ones still working or blocked, but omits *completed* background sessions, so a finished worker can read as vanished. `claude logs <id>` returns the raw ANSI screen buffer — escape codes, spinner frames, redraws — not clean text.
- **`--resume` opens a NEW background run over the same conversation** (new short id, same `sessionId`). That delivers fine to an idle worker; it cannot preempt one that is working, which is why interrupt is **none** — so cut slices small, per the rule in `SKILL.md`.
- **⚠️ Deleting a session can delete its worktree — and the TUI is the dangerous path, not the CLI.** Agent view's delete removes a Claude-created worktree *including uncommitted changes*. `claude rm` is the conservative one: it keeps the worktree, and the session row, when there are uncommitted changes. Neither removes one with unpushed commits, or one another running session has locked — both keep it and name the path and the reason. So commit before deleting, and prefer `claude rm` over the TUI whenever a worker's tree still matters. The one-worktree-per-worker rule assumes the tree outlives the worker; on this backend that holds only if you delete through the CLI.
- Research preview — the docs say the interface and shortcuts may change. Parallel sessions consume quota in proportion to their number.

## Peer sessions

**Wrapper confirmed** by the `SendMessage` tool contract: *"Your message arrives wrapped as `<cross-session-message from="...">`."* Delivery itself is untested end to end — no worker has been run this way.

Other Claude Code sessions on this machine (or the user's cloud sessions). No spawn — **the user opens the session**; you supply the cwd, the model, and the kickoff path for them to start it with, then address it by name.

```
ListAgents                                    # names are the address
SendMessage  to: "<session name>",  message: "Read <kickoff path> and follow it. You are the <name> worker."
SendMessage  to: "<session name>",  message: "COORDINATOR — STOP WORK, <what changed>. New authority: <path>."
```

`ListAgents` gives status (`idle`/`busy`) but not transcript — observe is coarse, so the kickoff's report-back slot carries more weight here. Interrupt is real: a `SendMessage` reaches a running session.

Queue rows record the session name. Closing is the user's.

## Subagents

**Verified 2026-08-18.** The `Agent` tool. **No mid-flight interrupt in practice** — deliver happens once, at spawn.

```
Agent  subagent_type: "general-purpose",  model: "sonnet",  prompt: "Read <kickoff path> and follow it. …"
```

Consequences, all load-bearing:

- **Always pass `model`.** Omitted, the subagent inherits the coordinator's model and runs at its tier. Pick from your own position per `SKILL.md`'s ladder rule — the names below are the top-model case, not literals.
- **Cut slices small.** One deliverable per subagent, report back, then decide the next. A decision change destroys everything in flight.
- **Restricted slash skills do not fire.** There is no typed-input channel, so a kickoff depending on `/implement` gets a subagent that stops and asks for a user it cannot reach. Spell that step out in the kickoff's Process slot. Unrestricted skills (`/tdd`, `/grilling`, `/domain-modeling`) still work here.

`SendMessage` to the returned agent id continues it with context intact — use that for follow-ups, not for stopping it.

## tmux

**Verified 2026-08-20** (tmux 3.7c, Claude Code 2.1.237). Same shape as herdr, fewer conveniences.

```bash
PANE=$(tmux new-window -c <worktree> -P -F '#{pane_id}' -n "<label>")
tmux send-keys -t "$PANE" 'claude --model sonnet' Enter

# wait for the CLI to be ready — bounded, and match Claude, not a shell prompt:
for i in $(seq 1 60); do
  tmux capture-pane -p -t "$PANE" | grep -q 'Welcome back' && break
  [ "$i" -eq 60 ] && { echo "worker never started:"; tmux capture-pane -p -t "$PANE" | tail -20; exit 1; }
  sleep 1
done

# deliver: text and Enter as TWO calls (see below)
tmux send-keys -t "$PANE" -l '/implement Read <design-dir>/<name>-kickoff.md and follow it.'
tmux send-keys -t "$PANE" Enter

tmux capture-pane -p -t "$PANE" | tail -20                      # observe
tmux send-keys -t "$PANE" -l 'COORDINATOR — STOP WORK, …'; tmux send-keys -t "$PANE" Enter   # interrupt
tmux kill-pane -t "$PANE"                                       # close
```

**⚠️ Send the text and the `Enter` as separate `send-keys` calls.** Combining them — `send-keys 'text' Enter` — leaves the kickoff sitting on the input line **unsubmitted**, and the worker does nothing at all. Observed directly: four seconds after a combined call the prompt still read `❯ /implement Read …`; a second, bare `send-keys Enter` submitted it. Use `-l` for the text so it is typed literally rather than interpreted as key names.

**Design worker:** `tmux split-window -h -c <repo> -P -F '#{pane_id}'` instead of `new-window`, `claude --model opus`, and no `/implement` prefix on the kickoff. No follow-up send — it runs its own sequence.

`send-keys` is literal keystrokes, so a leading `/` is processed as a real slash command and **this backend does fire user-only skills** — verified: a kickoff sent this way resolved to `/mattpocock-skills:implement` and the worker reported the skill ACTIVE, arriving wrapped in the `<command-message>` framing a human's slash command produces.

## Manual tabs

⚠️ **Untested.** Nothing here to get wrong mechanically — but the discipline claims are unexercised.

The user opens a terminal, starts the CLI, pastes the kickoff pointer. Every verb routes through them.

Still worth running the coordinator this way: the queue file, the decision docs, and the six-slot kickoffs are the parts that carry the value. What you lose is latency and the ability to stop a worker yourself — so the kickoff's done criterion and report-back matter more, and slices stay small.
