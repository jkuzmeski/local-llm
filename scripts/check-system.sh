#!/usr/bin/env bash
set -euo pipefail

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}

need_cmd git
need_cmd python3
need_cmd uv
need_cmd node
need_cmd npm
need_cmd nvidia-smi

echo "System checks"
echo "-------------"
printf "git: "
git --version
printf "python: "
python3 --version
printf "uv: "
uv --version
printf "node: "
node --version
printf "npm: "
npm --version
echo
echo "GPU"
echo "---"
nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader
