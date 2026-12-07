#!/usr/bin/env bash
# Commit + push snapshots/x.json to GitHub; the push triggers the refresh-trends workflow.
set -euo pipefail
cd "$(dirname "$0")/.."
# out/ is written by the GitHub Action. Restore it before pulling so a
# dirty or missing copy isn't autostashed and can't conflict with a refresh.
git checkout -q -- out/ 2>/dev/null || true
# The new snapshot is already on disk, so rebase needs autostash when a
# radar refresh landed since the last run.
git pull -q --rebase --autostash origin main
git add snapshots/
if git diff --cached --quiet; then echo "no snapshot change"; exit 0; fi
git -c user.name="Fillipe Pascalicchio" -c user.email="pascalicchio@users.noreply.github.com" commit -qm "snapshot: X $(date -u +%Y-%m-%dT%H:%MZ)"
git push -q origin main && echo "pushed; workflow will rebuild in ~1 min"
