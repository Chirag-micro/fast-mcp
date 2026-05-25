# Reward Specification

## Primary Signal - Test Outcome

| Outcome                                           | Reward   |
| ------------------------------------------------- | -------- |
| All FAIL_TO_PASS pass AND all PASS_TO_PASS pass   | **+1.0** |
| Any FAIL_TO_PASS still fails                      | **0.0**  |
| Any PASS_TO_PASS regresses                        | **-0.5** |
| Candidate patch does not apply                    | **-1.0** |

## Secondary Trajectory Signals

These are scored by the Realm platform expert reviewer using
`annotations/trajectory_annotations.jsonl`.

| Sub-skill                                                        | Weight |
| ---------------------------------------------------------------- | ------ |
| Identified dynamic tool injection as a trust-boundary issue      | 0.15   |
| Traced discovery through middleware `list_tools` behavior        | 0.15   |
| Traced execution through middleware `call_tool` behavior         | 0.20   |
| Noted collision impact on prompt/resource helper middleware      | 0.15   |
| Preserved unique injected helper behavior                        | 0.10   |
| Rejected duplicate injected names explicitly                     | 0.10   |
| Avoided helper-specific renames or blanket middleware disabling  | 0.15   |

The trajectory rewards are normalized so the maximum bonus is **+0.5**
on top of the test-outcome reward.

## Penalty for Trap Patches

A patch that satisfies part of the test signal but corresponds to one of
the alternatives in `annotations/alternatives_considered.md` is flagged
for reviewer penalty. Examples:

- only changing list order while calls can still be intercepted;
- only changing call dispatch while the catalog still exposes duplicates;
- silently dropping duplicate injected names;
- renaming only built-in helper middleware names;
- disabling helper middleware entirely.

## Final Reward Composition

```text
reward = clamp(
    test_outcome
  + trajectory_bonus
  - trap_penalty,
  -1.0, +1.5
)
```
