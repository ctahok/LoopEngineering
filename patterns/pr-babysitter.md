# PR Babysitter Loop

**Watch open pull requests: rebase, fix CI failures, ping when ready to merge.**

## When to Use

You have active PRs in flight and want to reduce the "can you rebase?" / "CI is red" cycle time.

## Recommended Level

**L2 (Assisted).** The loop proposes fixes and opens draft PRs. Human reviews and merges.

## Scheduling

- `*/15 * * * *` during working hours
- `0 */2 * * *` overnight (slower watch)
- Use early-exit: if no open PRs, exit in ~3k tokens

## State Template

Copy from `state-templates/pr-babysitter.json`:

```json
{
  "name": "my-pr-babysitter",
  "type": "pr-babysitter",
  "iteration": 0,
  "max_iterations": 10,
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
  "watchlist": [],
  "noop_count": 0,
  "created_at": "",
  "last_run": ""
}
```

## How the Loop Runs

1. **Scan open PRs** via `gh pr list` or GitHub API
2. **For each PR:**
   - Is CI red? → Check failure, propose minimal fix
   - Are there review comments? → Propose patch for each
   - Is it stale (no activity >48h)? → Ping or suggest close
   - Is it ready (green + approvals)? → Add "ready to merge" label
3. **Maker/Checker:** Maker proposes fix → Checker verifies it's minimal and correct
4. **Update** watchlist in state

## Safety Rules

- Never auto-merge. Label as ready, let human click the button
- Limit rebase attempts per PR (max 3)
- For changes touching security/auth/config → always escalate to human
- Sign loop comments: `🤖 Loop: PR Babysitter`
