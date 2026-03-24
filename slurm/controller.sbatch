#!/usr/bin/env bash
# Submit with:
#   sbatch \
#     --export=ALL,REPO_DIR=/path/to/local-llm-agent-lab,ENV_FILE=.env.h100x2.example \
#     slurm/controller.sbatch
#
# For air-gapped compute nodes:
# - prepare .venv before submitting
# - pre-stage any required Hugging Face weights into HF_HOME before submitting

#SBATCH --job-name=vllm-controller
#SBATCH --output=logs/slurm/%x-%j.out
#SBATCH --error=logs/slurm/%x-%j.err
#SBATCH --partition=gpu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --gres=gpu:2
#SBATCH --time=24:00:00

set -euo pipefail

REPO_DIR="${REPO_DIR:?set REPO_DIR=/abs/path/to/local-llm-agent-lab}"
ENV_FILE="${ENV_FILE:-.env.h100x2.example}"

cd "$REPO_DIR"
mkdir -p logs/slurm

# Replace this block with your site's environment bootstrap if needed.
if command -v module >/dev/null 2>&1; then
  module purge || true
fi

cp "$ENV_FILE" .env

if [[ ! -x .venv/bin/python ]]; then
  echo "Missing .venv at $REPO_DIR/.venv" >&2
  echo "Prepare the virtualenv before sbatch on air-gapped nodes." >&2
  exit 1
fi

if [[ ! -x .venv/bin/vllm ]]; then
  echo "Missing vLLM in $REPO_DIR/.venv" >&2
  echo "Install requirements before sbatch on air-gapped nodes." >&2
  exit 1
fi

echo "Controller node: $(hostname)"
echo "Slurm job id: ${SLURM_JOB_ID:-unknown}"
echo "CUDA visible devices: ${CUDA_VISIBLE_DEVICES:-unset}"
echo

exec ./scripts/start-vllm.sh
