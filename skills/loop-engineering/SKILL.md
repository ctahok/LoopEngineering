---
name: loop-engineering
description: "Design loops that drive the agent autonomously — define goals, not prompts"
version: 1.0
platforms: [linux]
requires:
  skills:
    - free-model-rotator
---

# Loop Engineering Skill

> "Stop writing prompts that drive the agent. Design loops that let the agent drive itself."

## When to Use
Load when setting up autonomous agent workflows.

## The 5-Step Loop
1. **Check state** — Read ~/.hermes/loops/state/<name>.json
2. **Decide next action** — delegate_task with builder provider
3. **Act** — Call tools, write files, run commands
4. **Gather feedback** — Test output, verifier score, file changes
5. **Determine completion** — Check termination condition; not met → step 1

## Provider Pairs (No Claude Adaptation)

| Pattern | Builder | Verifier | Use Case |
|---------|---------|----------|----------|
| Adversarial | deepseek-chat | gemini-3.5-flash | Code + quality audit |
| Self-Critique | deepseek-chat | same model, phase 2 | Single-model iterate |
| Rotation Chain | deepseek → gemini → xiaomi | N/A | Error recovery |

## Commands
- `/loop status <name>` — Read state file
- `/loop run <name>` — Trigger one iteration manually
- `/loop reset <name>` — Reset iteration count to 0
- `/loop list` — List all state files

## Pitfalls
- No max_iterations guard = unlimited token burn overnight
- Self-critique loops miss own errors (same model bias)
- Adversarial loops cost 2x tokens per iteration
- State files must be written after every iteration
