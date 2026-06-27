---
name: loop-engineering
description: "Design loops that drive the agent autonomously — define goals, not prompts"
version: 2.0.0
platforms: [linux]
---

# Loop Engineering Skill

> "Stop writing prompts that drive the agent. Design loops that let the agent drive itself."

## When to Use

Load this skill when setting up or running autonomous agent workflows (cron loops).

## Core Primitives

### Maker/Checker Split

Every loop must use **two separate sub-agents**:
- **Maker** — implements, scans, writes, builds (task-focused)
- **Checker** — reviews output critically (quality-focused)
- Must use different provider families to avoid same-model bias

### Early-Exit Guard

Before spawning any sub-agents, check if work is needed:
- Compare current git HEAD with `last_scan_hash` in state
- If unchanged → write "no-op" and exit (~3k tokens vs 80k+)
- Enterprise: wrap in `--dry-run` flag for passive monitoring mode

## The 5-Step Loop

1. **Check state** — Read `~/.hermes/loops/state/<name>.json`
2. **Early-exit check** — Git change, file mtime, or API diff since last run
3. **Maker phase** — `delegate_task` with builder provider
4. **Checker phase** — `delegate_task` with verifier provider (different family)
5. **Resolution** — Score >= threshold → complete. Below → iterate or escalate.

## Available Patterns

| Pattern | Type | L-Level | Maker | Checker |
|---------|------|---------|-------|---------|
| daily-triage | report-only | L1 | deepseek-chat | (none at L1) |
| adversarial-audit | scan + verify | L2 | deepseek-chat | gemini-3.5-flash |
| post-merge-cleanup | merge sweep | L1→L2 | deepseek-chat | gemini-3.5-flash |
| dependency-sweeper | dep updates | L2 | deepseek-chat | gemini-3.5-flash |
| pr-babysitter | PR watch | L2 | deepseek-chat | gemini-3.5-flash |
| self-critique | single model | L1 | any | same model, phase 2 |

## State File Location

All loops store state at `~/.hermes/loops/state/<name>.json`

Required fields:
- `name`, `type`, `iteration`, `max_iterations`, `status`
- `maker`/`checker` objects with `provider`, `model`, and `threshold`
- `last_scan_hash` (for early-exit)
- `noop_count` (to detect stuck loops)

## Commands

- `/loop status <name>` — Read state file
- `/loop run <name>` — Trigger one iteration manually
- `/loop reset <name>` — Reset iteration count to 0
- `/loop list` — List all state files in `~/.hermes/loops/state/`

## Pitfalls

| Pitfall | Mitigation |
|---------|------------|
| No max_iterations guard | Default 5 in every state template |
| Same model for maker/checker | Enforce different providers in checker config |
| Token waste on no-op ticks | Early-exit guard — target <5k tokens per no-op |
| State file corruption | JSON schema: always validate on read |
| Loop stuck on same failure | Escalate after 2 consecutive same-failure iterations |
| Unbounded token cost | Set a per-loop daily token budget via `max_iterations * 24h/cadence` |

## Wiring a New Loop

```bash
# 1. Copy a state template
cp ~/.hermes/loops/state-templates/adversarial.json ~/.hermes/loops/state/my-loop.json

# 2. Edit target path and providers
vim ~/.hermes/loops/state/my-loop.json

# 3. Create cron job
hermes cron create "*/15 * * * *" \
  --name "my-loop" \
  --skills loop-engineering \
  --prompt "Run the adversarial loop 'my-loop'. State at ~/.hermes/loops/state/my-loop.json"
```
