FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        git \
        patch \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /repo

RUN git config --global user.email "dev@test.local" && \
    git config --global user.name "dev"

# Bring in the vulnerable FastMCP source snapshot from the task context.
COPY repo/ /repo/

# Anti-cheating: remove hidden/eval/task artifacts before squashing history.
RUN find /repo -type f \( \
        -name "test_hidden_*.py" \
        -o -name "*hidden*.py" \
        -o -name "*eval*.py" \
        -o -name "*grader*.py" \
        -o -name "gold_patch.diff" \
        -o -name "test_patch.diff" \
        -o -name "task_config.json" \
        -o -name "reward_spec.md" \
        -o -name "prompt.txt" \
        -o -name "reasoning.txt" \
        -o -name "rubric.md" \
        -o -name "run_tests.sh" \
        -o -name "environment_interface.md" \
    \) -delete && \
    find /repo -type d \( \
        -name "__pycache__" \
        -o -name ".pytest_cache" \
        -o -name "*.egg-info" \
        -o -name "annotations" \
        -o -name "grader" \
        -o -name "reviews" \
        -o -name "ops_handoff" \
        -o -name ".github" \
        -o -name "docs" \
        -o -name "examples" \
        -o -name "tests" \
    \) -prune -exec rm -rf {} +

RUN find /repo -type f \( -name "*.py" -o -name "*.sh" -o -name "*.txt" -o -name "*.md" \) \
    -not -path "*/.git/*" \
    -exec sed -i 's/\r$//' {} +

# Anti-cheating: wipe inherited history and commit only the vulnerable state.
RUN rm -rf .git && \
    git init --initial-branch=main && \
    git config user.email "dev@test.local" && \
    git config user.name "dev" && \
    git config core.fileMode false && \
    git add -A && \
    git commit -m "vulnerable state" && \
    rm -rf .git/refs/remotes .git/refs/tags .git/logs .git/packed-refs 2>/dev/null || true && \
    git reflog expire --expire=now --all && \
    git gc --prune=now --aggressive --quiet

RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -e . pytest pytest-asyncio pytest-timeout inline-snapshot httpx jsonschema-path opentelemetry-sdk

RUN find /repo -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true && \
    find /repo -name "*.pyc" -delete && \
    find /repo -name "*.pyo" -delete && \
    find /repo -name ".pytest_cache" -type d -exec rm -rf {} + 2>/dev/null || true && \
    find /repo -name "*.egg-info" -type d -exec rm -rf {} + 2>/dev/null || true

RUN useradd -m -s /bin/bash appuser && \
    chown -R appuser:appuser /repo
USER appuser

WORKDIR /repo

CMD ["bash"]
