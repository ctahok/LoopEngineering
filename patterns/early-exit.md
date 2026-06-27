# Early-Exit Primitive

**Token waste is the #1 operational cost of running loops. Fix it first.**

## Problem

Every cron tick, a loop loads its state, connects to the LLM, and starts reasoning — even when nothing has changed since the last run. A passive scan costs 80k+ tokens per run, and at a 15-minute cadence that's 7,680k tokens/day for a single no-op loop.

## Solution

Before spawning any sub-agents, check whether there's actually work to do:

```
READ STATE
│
├─ Does target directory exist?          → No → EXIT
├─ Has git HEAD changed since last run?  → No → EXIT
├─ Has any file been modified?           → No → EXIT
└─ Yes → proceed to maker/checker cycle
```

Target early-exit cost: **<5,000 tokens per no-op run** (just reading state, comparing hashes, writing "no changes")

## Implementation Strategies

### Strategy A: Git SHA Comparison (repos)

```json
{
  "last_scan_hash": "a1b2c3d4e5f6...",
  "last_scan_result": "no_changes"
}
```

On each tick:
1. Run `git rev-parse HEAD` in target directory
2. Compare to `last_scan_hash`
3. If same → write "no-op", exit
4. If different → update hash, proceed to work

### Strategy B: File Timestamp Check (non-git targets)

```json
{
  "last_scan_mtime": 1719500000,
  "last_scan": "2026-06-27T10:00:00Z"
}
```

On each tick:
1. Get max mtime of target directory (recursive)
2. Compare to `last_scan_mtime`
3. If newer → proceed; if not → early exit

### Strategy C: API Response Hash (external targets)

For loops that check SaaS APIs or websites:
1. Make a HEAD request or minimal API call
2. Hash the response (or compare ETag/Last-Modified header)
3. If same as last run → early exit

## State File Pattern

All of these work into the same state schema:

```json
{
  "name": "my-loop",
  "type": "deterministic",
  "iteration": 0,
  "max_iterations": 5,
  "status": "active",
  "maker": { "provider": "deepseek", "model": "deepseek-chat" },
  "checker": { "provider": "gemini", "model": "gemini-3.5-flash", "threshold": 7 },
  "target": "/path/to/project",
  "last_scan_hash": "",
  "last_scan_result": "",
  "last_run": "",
  "noop_count": 0,
  "created_at": ""
}
```

When early-exit fires:
- Increment `noop_count`
- Update `last_run` timestamp
- Set status="noop" (still "active" for next run)
- **Do not** accumulate tokens if noop_count exceeds some threshold (e.g. 100 consecutive no-ops = pause loop)

## Cost Comparison

| Cadence | Without Early-Exit | With Early-Exit | Savings |
|---------|-------------------|-----------------|---------|
| Every 15min | ~7.7M tokens/day | ~0.5M tokens/day | **93%** |
| Every hour | ~1.9M tokens/day | ~0.1M tokens/day | **94%** |
| Every 4 hours | ~0.5M tokens/day | ~0.03M tokens/day | **94%** |

## When to Skip Early-Exit

- **Timing-sensitive watchers** (CI sweeper, PR babysitter): these need to tick frequently even if nothing changed, because they watch for external events
- **Heartbeat loops**: notifications that the agent is alive and running
- **Daily/weekly loops**: cadence is low enough that token waste is negligible
