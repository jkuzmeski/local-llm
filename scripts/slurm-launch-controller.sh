#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${1:-.env.h100x2.example}"
PARTITION="${2:-gpu}"
GRES="${3:-gpu:2}"

mkdir -p "$ROOT/logs/slurm"

sbatch \
  --partition="$PARTITION" \
  --gres="$GRES" \
  --export="ALL,REPO_DIR=$ROOT,ENV_FILE=$ENV_FILE" \
  "$ROOT/slurm/controller.sbatch"
