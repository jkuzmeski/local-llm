# Open Cluster Stack

This is the cluster design I would use for your stated goal:

- open harness
- open model
- cluster execution
- no dependency on frontier hosted models

The stack is:

1. `OpenCode` as the agent harness
2. `vLLM` as the model server
3. `Qwen/Qwen3-Coder-30B-A3B-Instruct` as the controller model
4. `Slurm` as the cluster job launcher for experiments

## The big idea

Do **not** treat the cluster as one monolithic box.

Split it into two roles:

### Role 1. Controller

This is the agent brain.

It runs:

- `OpenCode`
- your prompts and instructions
- cluster orchestration commands
- log inspection
- experiment planning

It talks to a `vLLM` endpoint serving the controller model.

### Role 2. Workers

These are the machines where actual experiment jobs run.

They run:

- training scripts
- evaluation scripts
- benchmark jobs
- one-off experiment commands launched by Slurm

The controller decides what to run. The workers do the work.

That separation is the cleanest version of the pattern shown in the SkyPilot autoresearch example.

## Why I would set it up this way

If you make the same GPU box handle both:

- the control model serving the agent
- the experiment jobs the agent launches

then you create resource contention and unstable behavior.

Typical failure modes:

- experiment jobs starve the controller model
- the controller gets slower exactly when you need it most
- model server restarts disrupt agent state
- debugging becomes ambiguous because infra and reasoning are coupled

Keep the controller path stable. Let the workers be disposable.

## Recommended topology

### Option A. Best practical setup

- your laptop or a login node runs `OpenCode`
- one dedicated cluster GPU node runs `vLLM` serving the controller model
- Slurm launches separate worker jobs on other GPU nodes

This is the setup I would recommend first.

If the controller node is only reachable through the cluster login node, use SSH port forwarding and point OpenCode at `127.0.0.1:8000` on your laptop.

### Option B. Fully cluster-resident control plane

- a stable CPU/login node runs `OpenCode`
- one dedicated GPU node runs `vLLM`
- Slurm launches experiment workers

This is good if you do not want the harness tied to your laptop session.

### Option C. What I would avoid first

- running `OpenCode`, `vLLM`, and all experiment jobs on the same GPU node

This is fine for a small demo and bad for an actual research loop.

## Recommended controller model

I would start with:

```text
Qwen/Qwen3-Coder-30B-A3B-Instruct
```

Reason:

- open weights
- aimed at coding and agentic workflows
- explicitly supported by `vLLM` tool calling
- much more plausible as an agent controller than the tiny local models you used on the 4070

For `vLLM`, pair it with:

```text
--tool-call-parser qwen3_xml
```

## Hardware guidance

### Single A100

A100 is the minimum I would treat seriously for the controller tier.

Use it for:

- one stable `vLLM` control endpoint
- moderate context length
- low-to-moderate experiment concurrency elsewhere

### Dual H100

Dual H100 is the better controller target.

Use:

```text
--tensor-parallel-size 2
```

This gives more room for the controller model and longer contexts.

## What I would actually deploy

### Layer 1. Repo and Python environment

On the controller GPU node:

```bash
git clone <your-repo-url>
cd local-llm-agent-lab
cp .env.h100x2.example .env
uv venv .venv --python 3.12
uv pip install --python .venv/bin/python -r requirements.txt
```

Then edit `.env` for the real controller model:

```dotenv
MODEL_ID=Qwen/Qwen3-Coder-30B-A3B-Instruct
SERVED_MODEL_NAME=cluster-qwen3-coder
HOST=0.0.0.0
PORT=8000
OPENAI_API_KEY=replace-me
HF_HOME=/fast/local/cache/huggingface
VLLM_GPU_MEMORY_UTILIZATION=0.92
VLLM_MAX_MODEL_LEN=32768
VLLM_ENABLE_TOOL_CALLING=1
VLLM_TOOL_CALL_PARSER=qwen3_xml
VLLM_EXTRA_ARGS=--tensor-parallel-size 2
```

For single A100, the same shape works, but usually without tensor parallelism.

### Layer 2. Start the controller model server

On the controller GPU node:

```bash
./scripts/start-vllm.sh
```

Then verify:

```bash
curl -H "Authorization: Bearer $OPENAI_API_KEY" http://<controller-host>:8000/v1/models
```

Do not continue until this works.

### Layer 3. Point OpenCode at the cluster controller

Use [opencode.cluster.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.json.example) as the starting point rather than reusing the laptop-local [opencode.json](/mnt/d/local-llm-agent-lab/opencode.json) unchanged.

It should look like:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "cluster/cluster-qwen3-coder",
  "provider": {
    "cluster": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Cluster vLLM",
      "options": {
        "baseURL": "http://<controller-host>:8000/v1",
        "apiKey": "<controller-api-key>"
      },
      "models": {
        "cluster-qwen3-coder": {
          "name": "Qwen3 Coder 30B via cluster vLLM"
        }
      }
    }
  }
}
```

Copy that template to your actual OpenCode config location, fill in the controller host and API key, and then `OpenCode` is using the cluster-served open model as its brain.

If you prefer to keep the cluster private and drive it from your laptop, use [opencode.cluster.portforward.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.portforward.json.example) instead and tunnel the controller port back to `127.0.0.1:8000`.

### Layer 4. Let Slurm handle experiments

Slurm should not replace `OpenCode`.

Slurm should do one job:

- launch and manage experiment workers

The harness decides:

- what to try next
- which code to edit
- what jobs to launch
- how to interpret results

Slurm handles:

- job submission
- logs
- queueing
- node placement

That is the cleanest fit for a cluster you already own.

## The mental model

Think of the setup like this:

```text
OpenCode
  -> talks to cluster vLLM control model
  -> decides what experiment to run
  -> calls Slurm
  -> Slurm launches worker job
  -> worker produces logs/results
  -> OpenCode reads logs and plans next run
```

That loop is the whole system.

## What I would keep out of the first version

Do not add these on day one:

- Hermes
- multiple controller models
- dynamic controller failover
- controller and workers sharing the same GPU box
- complex multi-node vLLM serving

First make one controller endpoint stable.

## A clean rollout plan

### Phase 1. Local learning

Already done:

- small `vLLM` model on the 4070
- OpenAI-compatible endpoint
- OpenCode-compatible config

### Phase 2. Single cluster controller

Next:

- deploy one `vLLM` server on an A100 or dual H100
- connect OpenCode to that remote endpoint
- manually launch one or two worker jobs

### Phase 3. Slurm orchestration

Then:

- give OpenCode Slurm job templates
- have it submit jobs and inspect logs
- keep the controller server fixed while workers churn

### Phase 4. Real research loop

Only after the above works:

- longer prompts and instructions
- result tracking
- queued experiments
- systematic retries
- cluster cleanup rules

## The one-sentence recommendation

If you want an open version of the autoresearch pattern on your own cluster, I would run `OpenCode` against a dedicated `vLLM` server hosting `Qwen/Qwen3-Coder-30B-A3B-Instruct`, and use Slurm for the experiment workers, not as a substitute for the harness.

If you eventually want to explore `zai-org/GLM-5`, see [docs/glm5-future.md](/mnt/d/local-llm-agent-lab/docs/glm5-future.md). That should be treated as a later controller-serving phase, not the first cluster controller deployment.
