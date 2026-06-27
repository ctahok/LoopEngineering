# Dependency Sweeper Loop

**Discover outdated dependencies, apply safe patches, verify tests pass.**

## When to Use

- Weekly maintenance on any project with dependencies
- Before major release trains
- After high-severity CVEs are announced

## Recommended Level

**L2 (Assisted).** The loop opens PRs for safe patches. Human reviews majors and CVEs.

## Scheduling

- `0 2 * * 0` (weekly, Sunday 2am) for routine sweeps
- Manual trigger after CVE announcements
- Daily during sprint close

## State Template

Copy from `state-templates/dependency-sweep.json`:

```json
{
  "name": "my-dep-sweeper",
  "type": "dependency-sweep",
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
  "pending_updates": [],
  "applied_updates": [],
  "escalated": [],
  "noop_count": 0,
  "created_at": "",
  "last_run": ""
}
```

## How the Loop Runs

1. **Scan** manifests + lockfiles (requirements.txt, package.json, Cargo.toml, etc.)
2. **Triage** updates into:
   - **Safe** (patch + no CVE) — auto-apply and verify
   - **Cautious** (minor + no CVE) — propose as PR
   - **High-risk** (major or known CVE) — escalate to human with changelog and CVE link
3. **Safe:** spawn worktree, apply version bump + lockfile update, run tests
4. **Verifier:** confirm tests pass, no regressions
5. **PR:** open minimal PR per update (or batch safe ones)
6. **Record** in state

## Safety Rules

- Never auto-merge beyond `safe` category
- Verifier must run full test suite, not just lint
- If verifier fails → mark as human-escalated
- Max 3 update attempts per dependency per week
