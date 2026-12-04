#!/usr/bin/env bash
# Real-data shapes the first fixtures missed (final-review findings I1–I4).
# Usage: bash tests/new-day/fixtures-review.sh <root>
set -euo pipefail
root=${1:?usage: fixtures-review.sh <root>}
here=$(cd "$(dirname "$0")" && pwd)
bash "$here/fixtures.sh" "$root" >/dev/null; root=$(cd "$root" && pwd)
d=$root/design; c=$root/design-coord; w=$root/repo-worker

# I1: kickoff carries a slice-level `Goal:` line (real kickoffs do), no project goal anywhere
python3 - "$d/slice-3-kickoff.md" <<'PY'
import sys; p=sys.argv[1]; s=open(p).read()
s=s.replace("— add retry to the ingest consumer\n","— add retry to the ingest consumer\n\nGoal: retry tests green and the slice-3 PR open with zero unresolved threads.\n",1)
open(p,'w').write(s)
PY

# I2: an older, finished kickoff reuses the same Tree path (different branch)
cat > "$d/slice-1-kickoff.md" <<K
# Slice 1 kickoff — retry policy spike

You are the \`slice-1\` **implementation** worker, dispatched by \`Coordinator Test\`.

Goal: spike a retry policy and report numbers.

## Your tree
Worktree: \`$w\`, branch \`lee/slice-1\` off \`main\`.
K

# I4: queue grows to thousands of lines; stale "CURRENT STATE" at top, newest entries at bottom
python3 - "$c/COORDINATION.md" <<'PY'
import sys; p=sys.argv[1]; s=open(p).read()
head, sep, tail = s.partition("## Queue")
stale = ["## CURRENT STATE (2026-09-10)", "", "- Slice 3 is BLOCKED on the retry design; nothing in flight.", "- Worker w2:p7 owns the dead-letter design.", ""]
rows = ["| # | Workstream | Status | Worker | Doc |", "|---|---|---|---|---|"]
for i in range(100, 300):
    rows.append(f"| {i} | Historical workstream {i} | DONE | closed | archive |")
hist = ["", "## History log (2026-09)", ""] + [f"- 2026-09-{(i%28)+1:02d} 10:{i%60:02d}Z: routine entry {i}." for i in range(2600)]
s = head + "\n".join(stale) + "\n\n" + "\n".join(rows) + "\n" + "\n".join(hist) + "\n\n" + sep + tail
s += "- 2026-12-04 07:45Z: Lee (by hand): slice-3 worker re-seated as w9:p12 after reboot.\n"
open(p,'w').write(s)
PY
echo "$root"
