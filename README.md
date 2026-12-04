# claude-skills

Personal [Claude Code](https://claude.com/claude-code) skills.

| Skill | Use when |
|---|---|
| [coordinator](skills/coordinator/) | Work outgrew one session — parallel workstreams to hand off and track. |
| [cas](skills/cas/) | Design/architecture/library-API decision in unfamiliar tech. |
| [new-day](skills/new-day/) | Start of the workday in a resumed session — recap goal, objective, in-flight work. |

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

## Install

Symlink (or copy) into `~/.claude/skills/`:

```sh
ln -s "$PWD/skills/coordinator" ~/.claude/skills/coordinator
ln -s "$PWD/skills/cas" ~/.claude/skills/cas
ln -s "$PWD/skills/new-day" ~/.claude/skills/new-day
```
