# Cluster Notes

Your target hardware changes the runtime profile, not the repo structure.

## What stays the same

- same [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt)
- same [scripts/start-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/start-vllm.sh)
- same OpenCode wiring against the `vLLM` OpenAI-compatible endpoint
- same native Slurm scheduling for worker jobs

## What changes on cluster

- bind to `0.0.0.0` instead of `127.0.0.1`
- increase context length if the model and workload justify it
- on dual H100, enable tensor parallelism
- move Hugging Face cache and model weights to fast shared or node-local storage if needed
- if you run OpenCode on your laptop, tunnel the controller port back to `127.0.0.1:8000`

## Presets in this repo

- [/.env.a100.example](/mnt/d/local-llm-agent-lab/.env.a100.example): single-A100 cluster controller preset for `Qwen/Qwen3-Coder-30B-A3B-Instruct`
- [/.env.h100x2.example](/mnt/d/local-llm-agent-lab/.env.h100x2.example): dual-H100 controller preset with `--tensor-parallel-size 2`

Use one of them like this:

```bash
cp .env.h100x2.example .env
./scripts/start-vllm.sh
```

For a cleaner multi-model setup, use the templates in [cluster/profiles/README.md](/mnt/d/local-llm-agent-lab/cluster/profiles/README.md) instead of editing one shared `.env` forever.

## Practical guidance

- A100: start single-GPU first. Only widen context or model size after the endpoint is stable.
- Dual H100: the first scaling move is usually `--tensor-parallel-size 2`, not a different codebase.
- Keep the served model alias stable within each role. For example:
- local learning box: `local-qwen3.5`
- cluster controller: `cluster-qwen3-coder`

That lets your laptop-local and cluster-remote OpenCode configs stay separate without mixing endpoints.

## Deployment reminder

`requirements.txt` reproduces Python packages. Cluster success still depends on:

- compatible NVIDIA driver stack
- CUDA support matching the wheel set that `vLLM` pulls in
- Slurm partition and GRES configuration
- model cache location and permissions
