#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -x .venv/bin/python ]]; then
  echo "Missing .venv. Run ./scripts/setup-python.sh first." >&2
  exit 1
fi

uv pip install --python .venv/bin/python vllm

echo
echo "vLLM installed in $ROOT/.venv"
