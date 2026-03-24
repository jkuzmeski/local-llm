#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -d .venv ]]; then
  uv venv .venv --python 3.12
fi

uv pip install --python .venv/bin/python --upgrade pip setuptools wheel

if [[ ! -f requirements.txt ]]; then
  echo "Missing requirements.txt in $ROOT" >&2
  exit 1
fi

uv pip install --python .venv/bin/python -r requirements.txt

echo
echo "Python environment ready at $ROOT/.venv"
