---
name: new-day
description: Use when the user starts their workday in a session that was resumed or left open overnight and wants to be reminded what the session was doing — "/new-day", "where were we", "what's in flight", "I'm back", "catch me up" — in a coordinator session or a single-purpose one (review, implementation, feature branch).
---

# New day

A read-only briefing for the session you are in. It exists because a resumed
session's memory is a compaction summary: lossy, sometimes wrong. The
session's own records are the spine; the conversation supplies only where
you stopped.

The output is a briefing, not a work plan. It ends at "Suggested first move".

## 1. Find this session's records

Look on disk, not in memory. Check each; report every one that matches.

| Record | How it matches this session | View it gives |
|---|---|---|
| `~/*-design/COORDINATION.md` | its owner line names this session's coordinator name (from this session's memory or conversation) | coordinator |
| `~/*-design/*-kickoff.md` | its Tree path equals the cwd or `git rev-parse --show-toplevel` | worker |
| a `*-PLAN.md` the kickoff cites, or a plan file on this branch | — | worker / narrow progress |
| the git tree at cwd | always | narrow |

A record that does not match this session is not this session's — another
coordinator's queue in a neighbouring directory, a worker tree you are not
sitting in. If this session is narrow, leave them out of the briefing.
If this session is the coordinator, its workers' trees are its own records.

No record matched and the conversation holds nothing from before the break:
say so in "Where we stopped" and brief from the git tree alone.

## 2. Primary goal

Read the `Project goal:` line from the queue (coordinator) or kickoff
(worker).
- Found: quote it.
- Not found: write `goal not recorded` then your best guess, marked
  `(inferred)`, with what you inferred it from.

A bare `Goal:` line in a kickoff is that slice's goal, never the project's:
it goes in "Current objective".

## 3. Since you left

"You left" = this session's last message before this invocation. You
usually cannot see that time. Use, in order:
1. the time of your last message, if it is in your context;
2. else the newest dated record entry this session itself wrote (a
   coordinator's own log line, a commit you made), named as such;
3. else `since: unknown` — list the newest dated entries as `latest
   entries`, without claiming they are new.

Write the header as `(since <time> — <which of 1–3 it is>)`. Changes are
things dated after it:
- coordinator: queue log entries after that time; worker status that differs
  from its queue row
- narrow / worker: PR comments, reviews and CI runs after that time; the
  branch falling behind its base

## 4. Live checks

Run them; report what each returned, or `unknown` with the reason.
- `git fetch` then ahead/behind against the base branch. No remote: say so.
- `gh pr view` and `gh pr checks` for this branch. No PR: say so.
- Coordinator: observe each worker the queue lists as live, using the
  observe command for the queue's backend (coordinator skill, `backends.md`).
  A worker id that does not resolve is `unreachable` — you cannot see it,
  which is not the same as dead or changed. Flag any row whose observed state
  disagrees with the queue.

These are the only commands with effects allowed: `git fetch` updates
remote-tracking refs. Everything else reads. Do not edit records, write log
entries, message workers, or touch code.

## 5. Output

Exactly these six sections, in this order, each line traceable to a file you
read or a command you ran just now. Where a record and the compaction summary
disagree, follow the record and say the summary was wrong.

```
**Primary goal:** <Project goal: line, or `goal not recorded` — <guess> (inferred from …)>
**Current objective:** <this session's slice / branch purpose, one line>

**Where we stopped**
- <2–4 bullets: last done thing, half-done thing, open question>

**In flight**
<coordinator: one row per workstream — # | workstream | status | worker | observed>
<narrow/worker: uncommitted work, plan progress, PR, running jobs>
<human actions pending, if the queue lists any>

**Changed since you left** (since <timestamp>)
- <each change with its source; or `nothing`>

**Suggested first move:** <one line>
```

Stop after "Suggested first move". No A/B/C items, no offers to start the
work — the user reads the briefing, then decides.
