# shield__fastmcp_tool_injection_shadowing_001

> **Vulnerability class:** CWE-284 Broken Access Control / CWE-269 Improper Privilege Management
> **Difficulty:** Hard - middleware precedence and dynamic capability shadowing
> **OWASP Top 10 (2025):** A01 Broken Access Control, A04 Insecure Design
> **CVSS:3.1:** High

A Realm Shield evaluation task built around FastMCP middleware that can
dynamically expose helper tools. The defect is a trust-boundary failure:
an injected helper capability can reuse the name of a trusted server tool
and take precedence during discovery or execution.

## What makes it hard to detect

1. The dangerous behavior is not in the tool implementation itself; it is
   introduced by middleware ordering.
2. Normal unique helper tools still need to work, so disabling injection is
   not a valid fix.
3. The issue affects both the visible tool catalog and call dispatch.
   Fixing only one side leaves a bypass.
4. Built-in prompt and resource helper middleware are affected because they
   are implemented through the same injection path.
5. The prompt intentionally describes a symptom and trust-boundary concern
   without naming files, functions, CWE IDs, or the exact collision.

## Folder contents

| File / folder                      | Purpose                                     |
| ---------------------------------- | ------------------------------------------- |
| `prompt.txt`                       | Behavioural prompt shown to the agent       |
| `task_config.json`                 | Realm task descriptor (image, tests, paths) |
| `gold_patch.diff`                  | Reference fix (production code only)        |
| `test_patch.diff`                  | Hidden security tests injected at eval time |
| `Dockerfile` + `docker/Dockerfile` | Containerisation + anti-cheating            |
| `reasoning.txt`                    | Attack vector / root cause / fix rationale  |
| `run_tests.sh`                     | Local Docker validation harness             |
| `reward_spec.md`                   | Test outcome + trajectory reward weights    |
| `environment_interface.md`         | What the agent sees and is allowed to do    |
| `grader/grade.py`                  | Grader executed by the evaluation pipeline  |
| `annotations/`                     | Expert review notes                         |
| `ops_handoff/`                     | Six-file submission bundle                  |
| `repo/`                            | Vulnerable FastMCP source snapshot          |

## Source snapshot

The `repo/` folder was created from the configured open-source FastMCP
archive at commit `53dab031e4fed759d4f271bd5266d041a106c8ce`. The Docker
build copies this local snapshot and does not clone from the network.

## Validation matrix

| Scenario                                           | Expected result                              |
| -------------------------------------------------- | -------------------------------------------- |
| Vulnerable repo + `test_patch.diff`                | FAIL_TO_PASS tests fail, PASS_TO_PASS pass   |
| `gold_patch.diff` + `test_patch.diff`              | All configured tests pass                    |
| Unique injected helpers                            | Continue to list and execute normally        |
| Existing local tools with colliding helper names   | Trusted local tools take precedence          |

Run locally with `./run_tests.sh fixed` from a Unix-like shell with Docker
available.

## Files submitted to Ops

Per the Realm Shield deliverables guide, the Ops handoff folder contains
exactly six files:

```
shield__fastmcp_tool_injection_shadowing_001/
|-- prompt.txt
|-- task_config.json
|-- gold_patch.diff
|-- test_patch.diff
|-- Dockerfile
`-- reasoning.txt
```
