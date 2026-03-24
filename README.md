# Local LLM Agent Lab

Starter repo for learning a local LLM stack on this machine:

- `vLLM` for OpenAI-compatible local serving
- `OpenCode` as the default coding-agent harness
- `Hermes Agent` as the optional second harness to compare against the same local endpoint

This repo is scaffolded for your current environment: WSL2, Ubuntu 24.04, `uv`, Node.js, and an RTX 4070.

## Quick start

1. Check the machine:

   ```bash
   ./scripts/check-system.sh
   ```

2. Create your local env file:

   ```bash
   cp .env.example .env
   ```

3. Create the Python environment and basic client deps:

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
- [scripts/check-system.sh](/mnt/d/local-llm-agent-lab/scripts/check-system.sh): validates GPU and core tools
- [scripts/setup-python.sh](/mnt/d/local-llm-agent-lab/scripts/setup-python.sh): creates `.venv` and installs lightweight client packages
- [scripts/install-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/install-vllm.sh): installs `vLLM`
- [scripts/start-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/start-vllm.sh): starts the OpenAI-compatible server
- [scripts/smoke-test.sh](/mnt/d/local-llm-agent-lab/scripts/smoke-test.sh): checks `/v1/models` and runs a sample chat request
- [examples/test_client.py](/mnt/d/local-llm-agent-lab/examples/test_client.py): minimal OpenAI-client example pointed at local `vLLM`
- [docs/hermes-agent.md](/mnt/d/local-llm-agent-lab/docs/hermes-agent.md): optional Hermes Agent setup against the same endpoint
- [docs/model-notes.md](/mnt/d/local-llm-agent-lab/docs/model-notes.md): practical model notes for this box

## Defaults

The default `.env.example` uses:

- upstream model: `Qwen/Qwen2.5-Coder-3B-Instruct`
- served alias: `local-qwen-coder`
- local endpoint: `http://127.0.0.1:8000/v1`
- tool calling flags for Qwen2.5 via the `hermes` parser

That gives you one stable local endpoint while still letting you swap the underlying Hugging Face model later.

## Notes

- For first bring-up, smaller Qwen2.5 models are the safest path.
- Agent harnesses are much more sensitive to tool-calling quality than plain chat apps.
- If the default coder model is too slow or flaky, start with `Qwen/Qwen2.5-1.5B-Instruct`, confirm the full loop works, then move back up.
