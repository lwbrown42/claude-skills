# claude-skills

Personal [Claude Code](https://claude.com/claude-code) skills.

| Skill | Use when |
|---|---|
| [coordinator](skills/coordinator/) | Work outgrew one session — parallel workstreams to hand off and track. |
| [cas](skills/cas/) | Design/architecture/library-API decision in unfamiliar tech. |
| [new-day](skills/new-day/) | Start of the workday in a resumed session — recap goal, objective, in-flight work. |
| [murder-board](skills/murder-board/) | `/murder-board` before a real event — persona panel tries to kill your plan; you answer. |

## cas — consulting authoritative sources

**Inspired by** watching a model answer design questions in unfamiliar tech
fluently, from priors, with nothing in the output revealing that no source was
ever consulted.

Forces a real docs lookup before recommending a pattern or an API, and requires
every recommendation to end with a Sources block of links and verbatim quotes.
No Sources block means no lookup happened.

## coordinator

**Inspired by** a long-running "Fable Coordinator" session that held the
decisions for weeks of multi-front work and handed slices off to other agents,
panes, and tabs instead of doing the work itself.

Formalizes that pattern: keeps a queue and a decision corpus that outlive any
single session, and dispatches work over five verbs — spawn, deliver, observe,
interrupt, close — mixing backends so each verb comes from whichever one does
it best. See [`backends.md`](skills/coordinator/backends.md) for the map.

## new-day

**Inspired by** opening a session left running overnight and having to piece
together, from a lossy compaction summary, what it was doing and what moved
while you were away.

Briefs the session it runs in: primary goal, current objective, where it
stopped, what is in flight, and what changed since you left — read from the
session's own records (coordinator queue, worker kickoff, plan, git tree) and
live checks, never from memory alone. Read-only. Coordinators get the
workstream view; single-purpose sessions get the narrow one. The goal comes
from a `Project goal:` line the coordinator templates now carry.

## murder-board

**Inspired by** the murder boards in Marianne Bellotti's *Kill It With Fire*:
a panel of experts that tries to kill a plan before a stressful event, so the
presenter walks in with an answer for every question. "Murder boards build
confidence because they are survived."

`/murder-board` only (never self-triggers). Asks for the event, which needs
a date or a named decider or the skill declines, plus the audience and the
plan. It then seats 3–5 persona agents: the one who's seen this fail, the
one who checks your numbers, and people from the real audience. Each seat
attacks its own lane, judges your answers on accuracy, completeness and
conciseness, and follows up until the answer holds or the thread is
UNRESOLVED. The main session only routes: it prints seat lines and never
coaches. A fresh grader writes a dossier of weak answers, lenient calls, your
best answers verbatim, and open problems phrased as questions with no
suggested fixes. Tests: [`tests/murder-board/`](tests/murder-board/).

## Install

Symlink (or copy) into `~/.claude/skills/`:

```sh
ln -s "$PWD/skills/coordinator" ~/.claude/skills/coordinator
ln -s "$PWD/skills/cas" ~/.claude/skills/cas
ln -s "$PWD/skills/new-day" ~/.claude/skills/new-day
ln -s "$PWD/skills/murder-board" ~/.claude/skills/murder-board
```
