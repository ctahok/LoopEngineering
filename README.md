# Loop Engineering for Hermes Agent

**Stop prompting. Start looping.**

This is a complete Loop Engineering framework adapted from [AI LABS' video](https://youtu.be/AQRDjI5owZI) for Hermes Agent — **no Claude required**. Uses DeepSeek, Gemini, and Xiaomi Mimo as builder-verifier pairs.

## What's Inside

```
├── scripts/
│   ├── run-loop.sh              # Loop orchestrator
│   └── check-loop-health.sh     # Health report across all loops
├── loops/
│   ├── README.md                 # Full architecture & patterns
│   ├── templates/               # YAML templates for all 3 loop types
│   ├── state/                   # Ready-to-use state files
│   └── active/
└── skills/loop-engineering/
    ├── SKILL.md                 # Hermes-loadable meta-skill
    ├── templates/
    ├── references/
    └── scripts/
```

## 3 Loop Patterns

| Pattern | Builder | Verifier | Use Case |
|---------|---------|----------|----------|
| **Adversarial** | deepseek-chat | gemini-3.5-flash | Code + quality audit |
| **Self-Critique** | deepseek-chat | same model, phase 2 | Single-model iterate |
| **Rotation Chain** | deepseek → fallthrough → xiaomi | N/A | Error recovery |

## Install on Hermes

Send this exact prompt to your Hermes Agent:

```
Install the Loop Engineering framework from https://github.com/ctahok/LoopEngineering

1. Clone the repo:
   git clone https://github.com/ctahok/LoopEngineering.git ~/LoopEngineering

2. Copy files into ~/.hermes/:
   cp -r ~/LoopEngineering/skills/loop-engineering ~/.hermes/skills/
   cp -r ~/LoopEngineering/scripts/run-loop.sh ~/.hermes/scripts/
   mkdir -p ~/.hermes/loops/{templates,state,active}
   cp -r ~/LoopEngineering/loops/* ~/.hermes/loops/

3. Register the skill:
   Add 'loop-engineering' to skills.autoload in config.yaml

4. Wire your first loop:
   Point the target in ~/.hermes/loops/state/app-health.json at your project
   Then: cronjob action=create name="app-health" schedule="*/10 * * * *" \
     prompt="Run deterministic loop app-health. State at ~/.hermes/loops/state/app-health.json" \
     skills=["loop-engineering"]
```

## Requirements

- Hermes Agent v0.15+ (with delegate_task and cron support)
- Providers configured: deepseek, gemini (via free-model-rotator)
- Optional: xiaomi for rotation chain fallback
