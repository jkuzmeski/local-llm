# Walkthrough

This is the plain-language explanation of what this repo is doing.

If you forget everything else, remember this:

1. `vLLM` serves a local model behind an OpenAI-compatible HTTP API.
2. OpenCode or Hermes talks to that API instead of talking directly to OpenAI.
3. This repo exists to make that setup repeatable on your laptop now and on a Slurm-backed GPU cluster later.

## The moving parts

### 1. The model server

`vLLM` is the actual inference engine. It loads model weights onto the GPU and exposes an HTTP server.

In this repo, that server is started by [scripts/start-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/start-vllm.sh).

When it is running, the main endpoint is:

```text
http://127.0.0.1:8000/v1
```

That is intentionally shaped like the OpenAI API, so other tools can treat your local model like a normal API provider.

### 2. The local model identity

The actual Hugging Face model can change. The client-facing alias should not.

In this repo:

- local upstream model is `Qwen/Qwen3.5-2B`
- local served alias is `local-qwen3.5`
- cluster controller upstream model is `Qwen/Qwen3-Coder-30B-A3B-Instruct`
- cluster controller alias is `cluster-qwen3-coder`

That means your laptop-local and cluster-remote clients can each keep one stable alias while you change the actual weights behind them.

### 3. The agent harness

OpenCode and Hermes are not model servers. They are agent frontends and orchestration layers.

They:

- send prompts
- request tool calls
- manage conversation state
- behave like coding agents

They do **not** run the model themselves. They talk to the `vLLM` server.

### 4. The Python environment

The Python packages live in a virtualenv exposed in the repo as [/.venv](/mnt/d/local-llm-agent-lab/.venv).

Important WSL detail:

- the repo itself is on `/mnt/d`
- the actual virtualenv lives on the Linux filesystem under `/home/jkuzm/.venvs/local-llm-agent-lab`
- [/.venv](/mnt/d/local-llm-agent-lab/.venv) is a symlink pointing there

This was done on purpose because `vLLM` and its CUDA/Torch dependency tree are very slow when imported from the Windows-mounted filesystem.

### 5. The model cache

The Hugging Face cache is also intentionally on the Linux filesystem, not under `/mnt/d`.

For local WSL use, your `.env` points `HF_HOME` to:

```text
/home/jkuzm/.cache/local-llm-agent-lab/huggingface
```

That keeps model downloads and reads off the Windows mount.

## What each important file does

- [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt): pinned Python dependencies
- [opencode.json](/mnt/d/local-llm-agent-lab/opencode.json): tells OpenCode how to talk to your local `vLLM` endpoint
- [scripts/check-system.sh](/mnt/d/local-llm-agent-lab/scripts/check-system.sh): verifies Python, `uv`, Node, and NVIDIA visibility
- [scripts/setup-python.sh](/mnt/d/local-llm-agent-lab/scripts/setup-python.sh): creates `.venv` and installs [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt)
- [scripts/install-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/install-vllm.sh): currently just installs [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt) again; it is a convenience wrapper
- [scripts/start-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/start-vllm.sh): launches the model server
- [scripts/smoke-test.sh](/mnt/d/local-llm-agent-lab/scripts/smoke-test.sh): verifies `vLLM` is serving a model and can answer a chat request
- [examples/test_client.py](/mnt/d/local-llm-agent-lab/examples/test_client.py): minimal OpenAI client pointed at local `vLLM`
- [docs/cluster-notes.md](/mnt/d/local-llm-agent-lab/docs/cluster-notes.md): short hardware-specific notes for A100 and dual H100
- [docs/slurm-cluster.md](/mnt/d/local-llm-agent-lab/docs/slurm-cluster.md): native Slurm launch and submit workflow
- [docs/hermes-agent.md](/mnt/d/local-llm-agent-lab/docs/hermes-agent.md): optional Hermes setup against the same endpoint

## What happens when you run this locally

### Step 1. Check the machine

Run:

```bash
./scripts/check-system.sh
```

This answers:

- does WSL see your NVIDIA GPU?
- do you have Python?
- do you have `uv`?
- do you have Node and npm?

If this fails, stop there. Nothing else will be reliable.

### Step 2. Choose runtime settings

Run:

```bash
cp .env.example .env
```

Then edit `.env` if needed.

This file controls:

- which upstream model to load
- which alias the model is served as
- which host and port the API listens on
- the local API key
- the max context length
- any extra `vLLM` flags

### Step 3. Build the Python environment

Run:

```bash
./scripts/setup-python.sh
```

This:

1. creates `.venv` if it does not exist
2. upgrades `pip`, `setuptools`, and `wheel`
3. installs every package from [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt)

### Step 4. Start the model server

Run:

```bash
./scripts/start-vllm.sh
```

This script:

1. loads variables from `.env`
2. sets `HF_HOME`
3. builds the `vLLM` command
4. starts `vllm serve ...`

On the first run, `vLLM` will:

1. download tokenizer files
2. download model weights
3. load weights onto the GPU
4. compile and warm up kernels
5. bind the HTTP server to the chosen port

The first run is the slow one. Later runs are faster because the weights are cached.

### Step 5. Verify the endpoint

Run:

```bash
./scripts/smoke-test.sh
```

This does two things:

1. calls `GET /v1/models`
2. runs [examples/test_client.py](/mnt/d/local-llm-agent-lab/examples/test_client.py), which sends a real chat completion request

If this passes, your model server is working.

### Step 6. Use an agent harness

Once `vLLM` is running, you can start OpenCode from the repo root:

```bash
opencode
```

OpenCode uses [opencode.json](/mnt/d/local-llm-agent-lab/opencode.json), which points it at your local endpoint.

Hermes can be set up later against the same endpoint using [docs/hermes-agent.md](/mnt/d/local-llm-agent-lab/docs/hermes-agent.md).

## The exact local workflow you should follow

From the repo root:

```bash
./scripts/check-system.sh
cp .env.example .env
./scripts/setup-python.sh
./scripts/start-vllm.sh
```

In a second terminal:

```bash
./scripts/smoke-test.sh
opencode
```

## How to stop things

If `vLLM` is running in the foreground terminal, press `Ctrl+C`.

If you lose the terminal and need to stop it manually:

```bash
pgrep -af 'vllm serve'
kill <pid>
```

## Why the current local setup works better than the first attempt

The first attempt used:

- repo on `/mnt/d`
- virtualenv on `/mnt/d`
- Hugging Face cache on `/mnt/d`

That is bad in WSL for a stack as heavy as `vLLM`.

The fixed setup keeps:

- repo on `/mnt/d`
- actual virtualenv on `/home/jkuzm/.venvs/...`
- Hugging Face cache on `/home/jkuzm/.cache/...`

That avoids the worst cross-filesystem penalties while keeping the repo where you want it.

## How this maps to a cluster later

The cluster flow is conceptually the same, but your cluster-specific control layer is Slurm.

### What stays the same

- the repo
- [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt)
- [scripts/start-vllm.sh](/mnt/d/local-llm-agent-lab/scripts/start-vllm.sh)
- the idea of serving a stable model alias like `local-qwen3.5` or `cluster-qwen3-coder`
- the OpenCode client configuration pattern

### What changes

On cluster, you usually change:

- host binding: `0.0.0.0` instead of `127.0.0.1`
- model size
- context length
- storage path for model cache
- multi-GPU flags
- whether OpenCode reaches the controller directly or through an SSH tunnel

For the cluster-specific path layout and profiles, see [cluster/README.md](/mnt/d/local-llm-agent-lab/cluster/README.md).

For your hardware:

- A100: start with [/.env.a100.example](/mnt/d/local-llm-agent-lab/.env.a100.example)
- dual H100: start with [/.env.h100x2.example](/mnt/d/local-llm-agent-lab/.env.h100x2.example)

The dual-H100 preset already adds:

```text
--tensor-parallel-size 2
```

### The cluster bring-up order

Do it in this order:

1. make sure the node can see the GPUs
2. create a Linux-side venv
3. install [requirements.txt](/mnt/d/local-llm-agent-lab/requirements.txt)
4. copy the appropriate `.env` preset
5. set a fast `HF_HOME`
6. start `vLLM`
7. hit `/v1/models`
8. only then point OpenCode or Hermes at it

That order matters. Do not start by debugging the harness before the model server is confirmed healthy.

## Idiot-proof cluster checklist

On the cluster node:

```bash
git clone <your-repo-url>
cd local-llm-agent-lab
cp .env.a100.example .env
uv venv .venv --python 3.12
uv pip install --python .venv/bin/python -r requirements.txt
./scripts/start-vllm.sh
```

In a second shell on the same node:

```bash
./scripts/smoke-test.sh
```

If that works, then and only then:

```bash
opencode
```

For your actual cluster workflow, read [docs/slurm-cluster.md](/mnt/d/local-llm-agent-lab/docs/slurm-cluster.md).

## Common failure pattern

The most common mistake is treating these as one problem:

- GPU runtime
- Python environment
- model download
- `vLLM` serving
- agent harness config

They are not one problem. They are five layers.

Debug them in this order:

1. GPU visible
2. Python env installs
3. `vLLM` starts
4. `/v1/models` responds
5. chat completion works
6. harness connects

## Current recommendation

For your 4070, keep using a small model first.

Once you are comfortable with the flow, move from:

- `Qwen/Qwen2.5-Coder-1.5B-Instruct`

to:

- `Qwen/Qwen2.5-Coder-3B-Instruct`

Do not scale model size, harness complexity, and deployment environment all at the same time.
