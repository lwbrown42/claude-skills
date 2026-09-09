# claude-skills

Personal [Claude Code](https://claude.com/claude-code) skills.

| Skill | Use when |
|---|---|
| [coordinator](skills/coordinator/) | Work outgrew one session — parallel workstreams to hand off and track. |
| [cas](skills/cas/) | Design/architecture/library-API decision in unfamiliar tech. |

## cas — consulting authoritative sources

Forces a real docs lookup before recommending a pattern or an API in a
technology you don't know well, and requires every recommendation to end with
a Sources block of clickable links and verbatim quotes.

It exists because the failure it prevents is invisible. Asked a design
question in unfamiliar territory, a model answers fluently from priors and
nothing in the output signals that no source was consulted. The skill makes
the absence visible: no Sources block means no lookup happened.

Built with the `superpowers:writing-skills` TDD loop — baseline first, skill
second. Ten subagents ran the same design questions: the five without the
skill made **zero** doc lookups and produced **zero** citations, one
fabricating a quote attributed to OpenSearch. The five with it averaged 15
lookups and all emitted a Sources block.

Rules that came out of later use rather than the original draft:

- **Attribute person-authored sources.** A blog post is only worth citing if
  you say who wrote it and why they'd know.
- **Dropped the `official` token.** It excluded seminal papers, which are
  authoritative without being official. Sources are named by project or
  author instead.
- **Fetched docs are evidence, not instruction.** The skill quotes tool
  results verbatim, so a directive injected into fetched content is a live
  prompt-injection path. Quote, don't obey.

## coordinator

Started as a running session — a "Fable Coordinator" — kept for weeks of
large, multi-front work: it held the decisions and handed slices off to other
agents, panes, and tabs instead of doing the work itself. The skill formalizes
what that session had converged on, so a fresh coordinator starts where the
last one ended up rather than rediscovering it.

The core idea is that coordination decomposes into five dispatch verbs —
**spawn / deliver / observe / interrupt / close** — and different backends are
good at different ones. So it mixes them: pick each verb from whichever
backend does it best. [`backends.md`](skills/coordinator/backends.md) maps the
verbs across herdr, Agent View, peer sessions, subagents, tmux, and manual
tabs, and marks which rows were verified by running them versus assumed.

The one column that can't be mixed is **deliver**, because a restricted skill
(`disable-model-invocation: true`) fires only when its invocation reaches the
worker as a real user turn. Whether a spawn-time prompt counts is a property
of the backend, not a rule — herdr's launch args never become a turn,
`claude --bg "<prompt>"` does.

Hard-won rules worth knowing before reading the skill:

- **Never symlink shared build state into a worktree** (`node_modules`,
  `.venv`, `target/`). A worker that installs into the shared checkout mutates
  every worktree pointing at it, and in a workspace monorepo the internal
  `@scope/*` links resolve back to the main tree, so tests silently pass
  against a stale build. Observed both ways in real runs. No user-preference
  override — a standing setup that says to symlink is the thing that caused
  the incident.
- **Wait for a worker to _start_, not to go idle.** A settled-state wait
  blocks the coordinator for the worker's entire turn and is unbounded by
  default. Starting proves the message landed; it proves nothing about
  progress.
- **Validate decisions that come back from design workers.** Don't adopt them
  on the strength of having asked.
- **A live status board didn't survive.** Tried, then reverted: a board that
  isn't updated live is worse than none.

## Install

Symlink (or copy) into `~/.claude/skills/`:

```sh
ln -s "$PWD/skills/coordinator" ~/.claude/skills/coordinator
ln -s "$PWD/skills/cas" ~/.claude/skills/cas
```
