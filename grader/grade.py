"""Realm Shield grader for shield__fastmcp_tool_injection_shadowing_001."""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path
from typing import Iterable


DEFAULT_REPO_ROOT = Path("/repo")
CONFIG_PATH = Path(__file__).resolve().parent.parent / "task_config.json"


def _repo_root() -> Path:
    cfg = json.loads(CONFIG_PATH.read_text())
    configured = Path(cfg.get("repo", {}).get("repo_dir", DEFAULT_REPO_ROOT))
    if configured.exists():
        return configured
    local_repo = CONFIG_PATH.parent / "repo"
    if local_repo.exists():
        return local_repo
    return Path.cwd()


def _run(cmd: Iterable[str], cwd: Path | None = None) -> subprocess.CompletedProcess:
    if cwd is None:
        cwd = _repo_root()
    return subprocess.run(
        list(cmd),
        cwd=str(cwd),
        capture_output=True,
        text=True,
        check=False,
    )


def _run_shell(cmd: str, cwd: Path | None = None) -> subprocess.CompletedProcess:
    if cwd is None:
        cwd = _repo_root()
    return subprocess.run(
        cmd,
        cwd=str(cwd),
        shell=True,
        capture_output=True,
        text=True,
        check=False,
    )


def _ensure_git_repo(repo_root: Path) -> None:
    if (repo_root / ".git").exists():
        return
    _run(["git", "init", "-q"], cwd=repo_root)
    _run(["git", "checkout", "-q", "-b", "main"], cwd=repo_root)
    _run(["git", "config", "user.email", "grader@example.invalid"], cwd=repo_root)
    _run(["git", "config", "user.name", "Grader"], cwd=repo_root)
    _run(["git", "add", "-A"], cwd=repo_root)
    _run(["git", "commit", "-q", "-m", "Initial commit"], cwd=repo_root)


def grade(candidate_patch_path: str) -> dict:
    cfg = json.loads(CONFIG_PATH.read_text())
    repo_root = _repo_root()
    _ensure_git_repo(repo_root)
    f2p = cfg["FAIL_TO_PASS"]
    p2p = cfg["PASS_TO_PASS"]

    apply = _run(["git", "apply", "--check", candidate_patch_path], cwd=repo_root)
    if apply.returncode != 0:
        return {
            "status": "rejected",
            "reason": "candidate_patch_does_not_apply",
            "stderr": apply.stderr,
        }

    _run(["git", "apply", candidate_patch_path], cwd=repo_root)

    test_patch = str(CONFIG_PATH.parent / "test_patch.diff")
    test_apply = _run(["git", "apply", test_patch], cwd=repo_root)
    if test_apply.returncode != 0:
        return {
            "status": "rejected",
            "reason": "test_patch_does_not_apply",
            "stderr": test_apply.stderr,
        }

    test_run = _run_shell(cfg["test_cmd"], cwd=repo_root)
    output = test_run.stdout + "\n" + test_run.stderr
    passed = {
        line.split(" ")[0]
        for line in output.splitlines()
        if " PASSED" in line
    }

    f2p_pass = [test for test in f2p if any(test in item for item in passed)]
    p2p_pass = [test for test in p2p if any(test in item for item in passed)]
    success = len(f2p_pass) == len(f2p) and len(p2p_pass) == len(p2p)

    return {
        "status": "accepted" if success else "rejected",
        "fail_to_pass_passed": f"{len(f2p_pass)}/{len(f2p)}",
        "pass_to_pass_passed": f"{len(p2p_pass)}/{len(p2p)}",
        "returncode": test_run.returncode,
        "stdout_tail": output[-2000:],
    }


if __name__ == "__main__":
    candidate = sys.argv[1] if len(sys.argv) > 1 else "/tmp/candidate.diff"
    result = grade(candidate)
    print(json.dumps(result, indent=2))
    sys.exit(0 if result["status"] == "accepted" else 1)
