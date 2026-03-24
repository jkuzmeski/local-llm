#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -x .venv/bin/python ]]; then
  echo "Missing .venv. Run ./scripts/setup-python.sh first." >&2
  exit 1
fi

if [[ ! -f requirements.txt ]]; then
  echo "Missing requirements.txt in $ROOT" >&2
  exit 1
fi

uv pip install --python .venv/bin/python -r requirements.txt

echo
echo "Requirements from $ROOT/requirements.txt installed in $ROOT/.venv"
