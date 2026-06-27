# Post-Merge Cleanup Loop

**After merges, sweep for TODOs, deprecations, stale feature flags, and tech debt.**

## When to Use

- Any repo with active development and multiple contributors
- After each sprint or release

## Recommended Level

**L1 (Report-Only)** or **L2 (Assisted)** — low risk, but verify behavior changes.

## Scheduling

- `0 3 * * *` (daily at 3am, after working hours)
- Weekly for low-traffic repos

## State Template

Copy from `state-templates/post-merge.json`:

```json
{
  "name": "my-post-merge",
  "type": "post-merge",
  "iteration": 0,
  "max_iterations": 5,
  "status": "active",
  "maker": {
    "provider": "deepseek",
    "model": "deepseek-chat"
  },
  "checker": {
    "provider": "gemini",
    "model": "gemini-3.5-flash",
    "threshold": 7
  },
  "target": "/path/to/repo",
  "last_scan_hash": "",
  "pending_items": [],
  "completed_items": [],
  "deferred_items": [],
  "noop_count": 0,
  "created_at": "",
  "last_run": ""
}
```

## How the Loop Runs

1. **Scan commits since last run** (git log, merge commits to main)
2. **For each merge:** scan diff for:
   - `TODO` / `FIXME` / `HACK` comments
   - Deprecation decorators
   - Feature flag changes
   - Dead code paths (commented-out blocks, unused imports)
   - Broken doc links
3. **Prioritize:** small + low-risk → propose fix; large → ticket + human flag
4. **Maker/Checker:** Maker applies cleanup → Checker confirms no behavior change
5. **Open PR** or batch into daily cleanup PR

## Safety Rules

- Cleanup must not alter behavior (verified by checker)
- No auto-merge for PRs touching >10 files
- Feature flag removal that affects production = always escalate
