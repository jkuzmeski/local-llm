#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  echo "Missing .env. Copy .env.example to .env first." >&2
  exit 1
fi

if [[ ! -x .venv/bin/python ]]; then
  echo "Missing .venv. Run ./scripts/setup-python.sh first." >&2
  exit 1
fi

set -a
source .env
set +a

base_url="http://${HOST:-127.0.0.1}:${PORT:-8000}/v1"

echo "Checking $base_url/models"
curl -sf \
  -H "Authorization: Bearer ${OPENAI_API_KEY:-local-dev-key}" \
  "$base_url/models"

echo
echo
echo "Running example client"
.venv/bin/python examples/test_client.py
