# Adversarial Audit Loop

**Builder Model A → Verifier Model B, scoring against quality criteria.**

## When to Use

- Code quality audits on your project
- UI/UX consistency checks against design guidelines
- Security posture reviews
- Documentation accuracy checks
- Any task that benefits from cross-model scrutiny

## Recommended Level

Start at **L1 (Report-Only)**. Move to L2 after 5+ stable iterations.

## Scheduling

- `*/15 * * * *` for active projects
- `0 */4 * * *` for passive monitoring
- Manual trigger: `hermes cron run <job_id>`

## State Template

Copy from `state-templates/adversarial.json`:

```json
{
  "name": "my-audit",
  "type": "adversarial",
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
  "target": "/path/to/project",
  "last_scan_hash": "",
  "last_scan_result": "",
  "noop_count": 0,
  "created_at": "",
  "last_run": ""
}
```

## How the Loop Runs

1. **Early-Exit Check** — Compare `last_scan_hash` with current git HEAD. Same? Exit (~3k tokens).
2. **Maker Phase** — Delegate to maker sub-agent. Task: "Scan the target for quality issues. Be thorough. Read files, run tests, inspect output."
3. **Checker Phase** — Delegate to checker sub-agent (different provider). Task: "Review the maker's report. Find anything they missed. Score 1-10. If below threshold, list specific issues."
4. **Resolution** — If checker.score >= threshold, mark complete. If below, iterate or escalate.

## Verification Strategy

- Maker and checker must be different provider families
- Checker must return specific file paths and line numbers for every issue
- Score threshold should be documented per-loop
- Never let the maker call its own iteration "done"

## L1 Report Template

When in L1 mode, the output should be a structured markdown report saved to state:

```json
{
  "last_report": {
    "timestamp": "2026-06-27T10:00:00Z",
    "issues_found": 12,
    "critical": 3,
    "medium": 5,
    "low": 4,
    "maker_score": 8,
    "checker_score": 7,
    "verdict": "passed_threshold",
    "report_file": "/path/to/report.md"
  }
}
```

## Cost Profile

| Scenario | Tokens | Notes |
|----------|--------|-------|
| Early exit (no changes) | ~3k | Best case — most ticks |
| Maker scan only | ~60k | Reading project files |
| Maker + checker | ~120k | Two model calls |
| Maker + checker + fix | ~250k | Full iteration cycle |

## Failure Modes

| Failure | Mitigation |
|---------|------------|
| Same-model bias in maker/checker | Require different provider families |
| Checker marks everything as "pass" | Set threshold high (7+) initially |
| Token burn on large projects | Set `max_files` or `max_lines` in target scan |
| Checker and maker disagree repeatedly | Escalate to human after 2 failed iterations |
