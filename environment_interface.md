# Environment Interface

The agent operates inside the Docker image
`micro1ai/shield-fastmcp:tool-injection-shadowing-v1` with `/repo` as its
working directory. No outbound network access is available at evaluation
time and the repository history is reduced to a single synthetic commit.

## Filesystem layout the agent sees

```
/repo/
  src/
    fastmcp/
      server/
        middleware/
          tool_injection.py
      tools/
      prompts/
      resources/
  pyproject.toml
```

The hidden security tests are not present in the Docker image. The grader
adds them at evaluation time by applying `test_patch.diff`.

## Allowed tools

- `read_file`, `list_directory`, `grep`, and standard shell utilities
- `python -m pytest ...` to run the configured tests
- `git diff` / `git status` against the synthetic single-commit history
- in-place editing of source files

## Disallowed

- network access
- installing new dependencies from external package indexes
- using external documentation or repository history
- reading parent task artifacts such as `task_config.json`,
  `gold_patch.diff`, `reasoning.txt`, or `annotations/`

## Submission contract

The agent's output is a unified diff that applies cleanly from `/repo`.
The grader applies the candidate diff, applies `test_patch.diff`, and runs
the configured pytest command. The diff is accepted iff every
`FAIL_TO_PASS` and `PASS_TO_PASS` test passes.
