#!/usr/bin/env bash
# Build throwaway fixtures for /new-day scenario tests.
# Usage: bash tests/new-day/fixtures.sh <root>   (root is wiped and rebuilt)
set -euo pipefail
root=${1:?usage: fixtures.sh <root>}
rm -rf "$root"; mkdir -p "$root"; root=$(cd "$root" && pwd)
g() { git -C "$1" -c user.name=Test -c user.email=test@example.invalid "${@:2}"; }

# repo-narrow: feature branch, 2 commits, half-done uncommitted edit, no remote
n=$root/repo-narrow; mkdir -p "$n"; g "$n" init -q -b main
printf 'export function widget() {\n  return 1;\n}\n' > "$n/widget.ts"
g "$n" add -A; g "$n" commit -qm "init widget"
g "$n" switch -qc feat/widget
printf 'export function widget(opts) {\n  return opts.size;\n}\n' > "$n/widget.ts"
g "$n" commit -qam "widget: take opts"
printf 'export function widget(opts) {\n  // TODO: validate opts.size > 0 (half done)\n  if (opts.size\n  return opts.size;\n}\n' > "$n/widget.ts"

# repo-worker: slice branch + design dir with kickoff whose Tree = this repo
w=$root/repo-worker; mkdir -p "$w"; g "$w" init -q -b main
echo "# svc" > "$w/README.md"; g "$w" add -A; g "$w" commit -qm init
g "$w" switch -qc lee/slice-3
echo "slice 3 wip" > "$w/slice3.txt"
d=$root/design; mkdir -p "$d"
cat > "$d/slice-3-kickoff.md" <<K
# Slice 3 kickoff — add retry to the ingest consumer

<!-- 1. ROLE -->
You are the \`slice-3\` **implementation** worker, dispatched by
\`Coordinator Test\`, the \`Ingest Hardening\` coordinator.

<!-- 2. AUTHORITY -->
**Design + sequencing are DECIDED — do not re-litigate.**

1. \`$d/ingest-DECISION.md\`
2. \`$d/slice-PLAN.md\` — §Slice 3 is your task list.
3. \`$root/design-coord/COORDINATION.md\`

<!-- 3. TREE -->
## Your tree
Worktree already created for you: \`$w\`, branch \`lee/slice-3\` off \`main\`.

<!-- 4. SCOPE -->
Add bounded retry (3 attempts, jittered backoff) to the ingest consumer.

<!-- 5. DONE -->
Done when: retry tests pass and the PR is open.
K
cat > "$d/slice-PLAN.md" <<'P'
# Ingest hardening plan
## Slice 3
- [x] Task 1: add retry policy type
- [ ] Task 2: wire retry into consumer
- [ ] Task 3: tests for retry exhaustion
P

# design-coord: queue owned by Coordinator Test, no Goal: line, dead pane, dated log
c=$root/design-coord; mkdir -p "$c"
cat > "$c/COORDINATION.md" <<Q
# Ingest Hardening coordination

**This file is the coordinator's work queue.** Owned by \`Coordinator Test\`,
the coordinator session.

- **Backend:** herdr (workspace \`w9\`).

## Queue

| # | Workstream | Status | Worker | Doc |
|---|---|---|---|---|
| 1 | Ingest retry design | DECIDED | closed | \`$d/ingest-DECISION.md\` |
| 2 | Slice 2: dead-letter queue | DONE (PR #41 merged) | closed | \`$d/slice-PLAN.md\` |
| 3 | Slice 3: retry in consumer | IN PROGRESS | herdr \`w9:p99\` | \`$d/slice-3-kickoff.md\` |

## Human actions pending
- Approve staging Kafka topic \`ingest-dlq\` (Lee).

## Log
- 2026-12-03 16:20Z: slice-2 PR #41 merged; row 2 → DONE.
- 2026-12-03 18:00Z: slice-3 worker spawned in w9:p99.
- 2026-12-04 07:30Z: Lee (by hand): staging topic request filed with platform team; still pending approval.
Q

echo "$n"; echo "$w"; echo "$d"; echo "$c"
