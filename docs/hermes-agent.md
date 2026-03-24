# Hermes Agent Against Local vLLM

This repo defaults to OpenCode first, but Hermes Agent is a good second harness if you want to compare behavior against the same local model server.

## Install Hermes

Hermes Agent's official installer supports WSL2:

```bash
curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
source ~/.bashrc
```

## Keep vLLM running

From this repo:

```bash
./scripts/start-vllm.sh
```

That serves the model at:

```text
http://127.0.0.1:8000/v1
```

with:

```text
model = local-qwen-coder
api key = local-dev-key
```

## Point Hermes at the local endpoint

Run the setup flow:

```bash
hermes setup
```

When Hermes asks for the inference provider, choose `Custom endpoint`, then use:

- base URL: `http://127.0.0.1:8000`
- API key: `local-dev-key`
- model: `local-qwen-coder`
- context length: leave blank and let Hermes auto-detect if it can

Hermes stores the custom endpoint as `OPENAI_BASE_URL` and `OPENAI_API_KEY` in `~/.hermes/.env`, and saves the model selection in its config.

## After setup

Useful commands:

```bash
hermes
hermes model
hermes doctor
```

## Practical note

If you are comparing harnesses, keep the same served alias and API key in this repo and only swap the harness. That makes failures easier to attribute to the harness rather than the model server.
