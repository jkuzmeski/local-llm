#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <job-name> <command> [partition] [gres]" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JOB_NAME="$1"
RUN_CMD="$2"
PARTITION="${3:-gpu}"
GRES="${4:-gpu:1}"

mkdir -p "$ROOT/logs/slurm"

sbatch \
  --job-name="$JOB_NAME" \
  --partition="$PARTITION" \
  --gres="$GRES" \
  --export="ALL,REPO_DIR=$ROOT,JOB_NAME=$JOB_NAME,RUN_CMD=$RUN_CMD" \
  "$ROOT/slurm/worker.sbatch"
