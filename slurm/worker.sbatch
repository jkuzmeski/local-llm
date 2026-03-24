#!/usr/bin/env bash
# Submit with:
#   sbatch \
#     --export=ALL,REPO_DIR=/path/to/repo,JOB_NAME=my-job,RUN_CMD='python train.py' \
#     slurm/worker.sbatch

#SBATCH --job-name=worker
#SBATCH --output=logs/slurm/%x-%j.out
#SBATCH --error=logs/slurm/%x-%j.err
#SBATCH --partition=gpu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --gres=gpu:1
#SBATCH --time=02:00:00

set -euo pipefail

REPO_DIR="${REPO_DIR:?set REPO_DIR=/abs/path/to/experiment/repo}"
JOB_NAME="${JOB_NAME:-worker}"
RUN_CMD="${RUN_CMD:?set RUN_CMD='your experiment command'}"

cd "$REPO_DIR"
mkdir -p logs/slurm

if command -v module >/dev/null 2>&1; then
  module purge || true
fi

echo "Worker node: $(hostname)"
echo "Slurm job id: ${SLURM_JOB_ID:-unknown}"
echo "Logical job name: $JOB_NAME"
echo "CUDA visible devices: ${CUDA_VISIBLE_DEVICES:-unset}"
echo "Running: $RUN_CMD"
echo

exec bash -lc "$RUN_CMD"
