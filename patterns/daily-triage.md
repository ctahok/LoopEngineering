# Daily Triage Loop

**L1: Observe, analyse, report. No automated actions.**

## When to Use

- First loop on any project (establish baseline)
- Passive monitoring of project health
- Daily project summaries for the human
- Risk: low, no destructive actions

## Recommended Level

**L1 (Report-Only).** Never higher without explicit human approval.

## Scheduling

- `0 9 * * *` (daily at 9am) for morning briefings
- `0 9,17 * * *` (twice daily) for active projects

## How the Loop Runs

1. Early-exit check: git HEAD changed in last 24h?
2. If yes: read recent commits, check file changes, scan for patterns
3. Write structured report to state
4. Deliver to human (cron deliver field)

## Verification

No maker/checker needed at L1 — the loop only observes and reports. The report itself is the output, and a human reads it.

## What the Report Should Cover

```markdown
# Daily Triage: <project-name>

**Date:** 2026-06-27
**Changes since last run:** <count> commits, <count> files changed

## Highlights
- <summary of significant changes>

## Issues Detected
- <anything concerning>

## Token Cost
- <tokens used>
```
