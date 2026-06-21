# Loop Engineering — Hermes Implementation

Based on: "Loop Engineering Totally 10x Hermes agents" by AI LABS
Adapted for: Actual Hermes models (no Claude)

## Available Models

| Tier | Provider | Models |
|------|----------|--------|
| Free | Gemini | gemini-3.5-flash |
| Free | OpenRouter | nemotron-3, owl-alpha, qwen3-coder, grok-vision-beta |
| Free | DeepSeek | deepseek-chat |
| Free | Xiaomi | mimo-2.5-pro |
| Paid | Xiaomi | mimo-2.5-pro |
| Local | Ollama | gemma4, qwen3 |

## Adapted Architectures

### Pattern A: Multi-Provider Adversarial
Builder: DeepSeek → Verifier: Gemini (different model family = different bias)

### Pattern B: Self-Critique (Single Model)
Phase 1 build → Phase 2 critique → Phase 3 fix. Same model, different system prompts.

### Pattern C: Rotation Chain
DeepSeek → fallthrough Gemini → fallthrough Xiaomi Mimo. Each step = deterministic check.

## The 5-Step Loop
1. Check state (read state.json)
2. Decide next action
3. Act (call tools, write files)
4. Gather feedback (test output, verifier score)
5. Determine completion (termination condition met? if not → 1)

## 6 Critical Components
- Context Management — state files keep goals visible beyond context window
- Feedback Quality — exit codes, verifier scores, screenshots
- Verification Gates — clear pass/fail checkpoints
- Termination Condition — max_iterations + success condition
- Error Handling — retry | skip | terminate on tool failure
- State Across Turns — external JSON files survive /new

## Implementation Priority
1. loop-engineering skill (SKILL.md)
2. run-loop.sh orchestrator script
3. Deterministic loop cron (app health)
4. Adversarial loop cron (UI audit)
5. Automatic autoload in config.yaml
