#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  echo "Missing .env. Copy .env.example to .env first." >&2
  exit 1
fi

if [[ ! -x .venv/bin/vllm ]]; then
  echo "Missing vLLM in .venv. Run ./scripts/install-vllm.sh first." >&2
  exit 1
fi

set -a
source .env
set +a

export HF_HOME="${HF_HOME:-$ROOT/.cache/huggingface}"
mkdir -p "$HF_HOME"

args=(
  serve
  "$MODEL_ID"
  --host "${HOST:-127.0.0.1}"
  --port "${PORT:-8000}"
  --served-model-name "${SERVED_MODEL_NAME:-local-model}"
  --gpu-memory-utilization "${VLLM_GPU_MEMORY_UTILIZATION:-0.90}"
  --max-model-len "${VLLM_MAX_MODEL_LEN:-8192}"
  --generation-config vllm
  --api-key "${OPENAI_API_KEY:-local-dev-key}"
)

if [[ "${VLLM_ENABLE_TOOL_CALLING:-1}" == "1" ]]; then
  args+=(--enable-auto-tool-choice --tool-call-parser "${VLLM_TOOL_CALL_PARSER:-hermes}")
fi

if [[ -n "${VLLM_EXTRA_ARGS:-}" ]]; then
  read -r -a extra_args <<<"${VLLM_EXTRA_ARGS}"
  args+=("${extra_args[@]}")
fi

echo "Starting vLLM"
echo "--------------"
echo "Upstream model: $MODEL_ID"
echo "Served model:   ${SERVED_MODEL_NAME:-local-model}"
echo "Endpoint:       http://${HOST:-127.0.0.1}:${PORT:-8000}/v1"
echo "HF cache:       $HF_HOME"
echo

exec .venv/bin/vllm "${args[@]}"
