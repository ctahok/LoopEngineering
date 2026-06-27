# Maker/Checker Primitive

**The single most important safety primitive in loop engineering.**

## Problem

When a single sub-agent both implements and validates, it misses its own errors (same model bias). A code-fixing agent thinks the fix is correct. A scanning agent misses the vulnerabilities it just introduced.

## Solution

Split every loop into two roles:

```
MAKER: "Implement the change"
CHECKER: "Find everything wrong with what the maker did"

ALWAYS DIFFERENT PROVIDERS → different blind spots
```

## Implementation

### Phase 1: Maker

The maker sub-agent receives a task and does the work:
- Runs tools (scan, write, build, test)
- Outputs a summary of what was done
- Produces a result file or report

### Phase 2: Checker

The checker sub-agent is separate, uses a different provider if possible, and:
- Reviews the maker's output critically
- Scores it (1-10) against quality criteria
- Identifies specific issues with file paths and line numbers
- Returns a pass/fail verdict

### Phase 3: Resolution

```
if checker.score >= threshold:
    → Mark iteration as complete
    → Write final state
else:
    → Increment iteration
    → If max_iterations reached: escalate to human
    → Else: feed checker feedback to next maker iteration
```

## State Configuration

```json
{
  "maker": {
    "provider": "deepseek",
    "model": "deepseek-chat",
    "system_prompt": "You are an implementer. Do the work, write files, make changes."
  },
  "checker": {
    "provider": "gemini",
    "model": "gemini-3.5-flash",
    "threshold": 7,
    "system_prompt": "You are a quality auditor. Find issues, score honestly, be harsh."
  }
}
```

## When Maker/Checker Is Critical

| Loop Type | Without Maker/Checker | With Maker/Checker |
|-----------|----------------------|-------------------|
| Code audit | Self-reviewed, misses own bugs | Cross-model review, catches 2x more issues |
| Auto-fix PRs | Fixes break other things | Verifier catches regressions |
| Dependency updates | Breaking patch merged | Verifier catches test failures |
| Report generation | Hallucinated data | Checker flags suspicious claims |

## Cost

Two sub-agents per iteration = roughly 2x token cost per cycle. Trade-off:
- Without: Cheaper but noisier iterations, more human escalation
- With: More expensive per iteration but fewer iterations and higher quality output

Rule of thumb: enable maker/checker for any loop that writes files or produces output that could be acted on autonomously. Skip for passive report-only loops (L1).
