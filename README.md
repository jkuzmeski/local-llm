# Local LLM Agent Lab

Starter repo for learning a local LLM stack on this machine and moving the same pattern to a Slurm-backed cluster:

- `vLLM` for OpenAI-compatible model serving
- `OpenCode` as the default coding-agent harness
- `Hermes Agent` as the optional second harness to compare against the same local endpoint

This repo is scaffolded for your current environment: WSL2, Ubuntu 24.04, `uv`, Node.js, and an RTX 4070.

If you want the plain-language explanation first, start with [docs/walkthrough.md](/mnt/d/local-llm-agent-lab/docs/walkthrough.md).

## Quick start

1. Check the machine:

   ```bash
   ./scripts/check-system.sh
   ```

2. Create your local env file:

   ```bash
   cp .env.example .env
   ```

   For cluster bring-up later, use [/.env.a100.example](/mnt/d/local-llm-agent-lab/.env.a100.example) or [/.env.h100x2.example](/mnt/d/local-llm-agent-lab/.env.h100x2.example) instead.

3. Create the Python environment and basic client deps:
   This installs from [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt).

   ```bash
   ./scripts/setup-python.sh
   ```

4. Install `vLLM` into the repo venv:

   ```bash
   ./scripts/install-vllm.sh
   ```

5. Start the local model server:

   ```bash
   ./scripts/start-vllm.sh
   ```

6. In a second terminal, verify the endpoint:

   ```bash
   ./scripts/smoke-test.sh
   ```

7. Install OpenCode and launch it from this repo:

   ```bash
   curl -fsSL https://opencode.ai/install | bash
   opencode
   ```

   This repo already includes [opencode.json](/mnt/d/local-llm-agent-lab/opencode.json), so OpenCode should see the local `vLLM` server as the default model when you run it from the repo root.

8. If you want to compare a second harness, follow [docs/hermes-agent.md](/mnt/d/local-llm-agent-lab/docs/hermes-agent.md).

## Repo layout

- [opencode.json](/mnt/d/local-llm-agent-lab/opencode.json): project-level OpenCode config for the local `vLLM` endpoint
- [opencode.cluster.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.json.example): template OpenCode config for a remote cluster `vLLM` controller
- [opencode.cluster.portforward.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.portforward.json.example): template OpenCode config for a controller reached through an SSH tunnel to `127.0.0.1:8000`
- [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt): pinned Python dependencies for WSL and cluster rebuilds
- [/.env.a100.example](/mnt/d/local-llm-agent-lab/.env.a100.example): single-A100-oriented runtime preset
- [/.env.h100x2.example](/mnt/d/local-llm-agent-lab/.env.h100x2.example): dual-H100 runtime preset with tensor parallelism
- [scripts/check-system.sh](/mnt/d/local-llm-agent-lab/scripts/check-system.sh): validates GPU and core tools
- [scripts/setup-python.sh](/mnt/d/local-llm-agent-lab/scripts/setup-python.sh): creates `.venv` and installs [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt)
- [scripts/install-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/install-vllm.sh): compatibility wrapper that installs [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt)
- [scripts/start-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/start-vllm.sh): starts the OpenAI-compatible server
- [scripts/smoke-test.sh](/mnt/d/local-llm-agent-lab/scripts/smoke-test.sh): checks `/v1/models` and runs a sample chat request
- [examples/test_client.py](/mnt/d/local-llm-agent-lab/examples/test_client.py): minimal OpenAI-client example pointed at local `vLLM`
- [docs/walkthrough.md](/mnt/d/local-llm-agent-lab/docs/walkthrough.md): plain-language end-to-end explanation of the repo, WSL setup, and cluster path
- [docs/cluster-notes.md](/mnt/d/local-llm-agent-lab/docs/cluster-notes.md): A100 and dual-H100 deployment notes
- [docs/slurm-cluster.md](/mnt/d/local-llm-agent-lab/docs/slurm-cluster.md): native Slurm launch and submit workflow
- [docs/cluster-checklist.md](/mnt/d/local-llm-agent-lab/docs/cluster-checklist.md): copy-paste cluster bring-up checklist with placeholders for your site-specific values
- [docs/cluster-open-stack.md](/mnt/d/local-llm-agent-lab/docs/cluster-open-stack.md): recommended open harness + open model + Slurm cluster architecture
- [cluster/README.md](/mnt/d/local-llm-agent-lab/cluster/README.md): cluster-only templates, cache layout, and port-forward workflow
- [cluster/profiles/README.md](/mnt/d/local-llm-agent-lab/cluster/profiles/README.md): ready-made cluster model profiles
- [docs/embeddings.md](/mnt/d/local-llm-agent-lab/docs/embeddings.md): when to add a separate embedding model and why
- [docs/glm5-future.md](/mnt/d/local-llm-agent-lab/docs/glm5-future.md): future-phase note for a possible GLM-5 controller deployment
- [powershell/vllm.ps1](/mnt/d/local-llm-agent-lab/powershell/vllm.ps1): PowerShell wrapper that starts the local `vLLM` server through WSL
- [powershell/opencode-local.ps1](/mnt/d/local-llm-agent-lab/powershell/opencode-local.ps1): PowerShell wrapper that launches OpenCode in WSL from the repo root
- [powershell/install-vllm-command.ps1](/mnt/d/local-llm-agent-lab/powershell/install-vllm-command.ps1): installs a `vllm` function into your PowerShell profile
- [docs/hermes-agent.md](/mnt/d/local-llm-agent-lab/docs/hermes-agent.md): optional Hermes Agent setup against the same endpoint
- [docs/model-notes.md](/mnt/d/local-llm-agent-lab/docs/model-notes.md): practical model notes for this box

## Defaults

The default `.env.example` uses:

- upstream model: `Qwen/Qwen3.5-2B`
- served alias: `local-qwen3.5`
- local endpoint: `http://127.0.0.1:8000/v1`
- text-only serving for WSL
- tool calling flags for Qwen3.5 via the `qwen3_coder` parser

The cluster presets use `Qwen/Qwen3-Coder-30B-A3B-Instruct` with the `qwen3_xml` parser so the cluster controller path is already separated from the small local learning model.

## Notes

- For first bring-up, the default local Qwen3.5 2B path is the safest path in this repo.
- Agent harnesses are much more sensitive to tool-calling quality than plain chat apps.
- If the default local model is too slow or flaky, drop the context window before you change families again.

## Cluster rebuild

On a new machine or cluster node, the shortest rebuild path is:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

If `uv` is available, prefer:

```bash
uv venv .venv --python 3.12
uv pip install --python .venv/bin/python -r requirements.txt
```

This recreates the Python side of the lab quickly. The remaining cluster-specific work is usually GPU driver compatibility, shared storage for model weights, and scheduler/container wiring.

For the hardware split you mentioned, see [docs/cluster-notes.md](/mnt/d/local-llm-agent-lab/docs/cluster-notes.md).
