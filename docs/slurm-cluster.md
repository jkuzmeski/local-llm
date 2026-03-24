# Slurm Cluster Setup

Your cluster is behind Slurm, so that should be the default orchestration layer.

Do not start with SkyPilot. Start with native Slurm.

## Recommended architecture

Use two roles:

1. controller
2. workers

### Controller

This runs the agent brain:

- `OpenCode`
- a `vLLM` server serving the controller model

Recommended controller model:

```text
Qwen/Qwen3-Coder-30B-A3B-Instruct
```

Recommended `vLLM` parser:

```text
qwen3_xml
```

### Workers

These run the actual experiment jobs:

- training
- eval
- benchmarks
- batch experiments

The controller decides what to run. Slurm schedules the worker jobs.

## Why Slurm should be the default

You already have:

- your own GPUs
- a scheduler
- node placement
- log files
- queueing

That means SkyPilot is optional, not required.

Adding SkyPilot before you have a stable Slurm-native loop just adds another layer to debug.

## What to deploy first

### Step 1. Put the controller repo on a stable node or shared filesystem

You need the repo accessible from the node that will host the `vLLM` controller server.

### Step 2. Pick the right env preset

- single A100: start from [/.env.a100.example](/mnt/d/local-llm-agent-lab/.env.a100.example)
- dual H100: start from [/.env.h100x2.example](/mnt/d/local-llm-agent-lab/.env.h100x2.example)

Then edit the copied `.env` for the real controller model:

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

Remove `--tensor-parallel-size 2` on single-GPU A100.

### Step 3. Prepare the Python environment before `sbatch`

If the controller nodes are air-gapped, do this on a login node or any machine
that can access Python packages:

```bash
uv venv .venv --python 3.12
uv pip install --python .venv/bin/python -r requirements.txt
```

The controller job no longer tries to install packages on the compute node.
It expects `.venv` to already exist.

### Step 4. Pre-stage model weights before `sbatch`

If the controller nodes cannot reach Hugging Face, populate `HF_HOME` before the
job starts.

That can mean:

- downloading the model on a login node into the same shared cache path
- syncing a prepared cache directory into the cluster cache location

The controller job assumes the cache path is already usable.

## Cluster-specific values you must fill in yourself

These values are intentionally left generic in the repo because they are
cluster-specific:

- Slurm partition names in [slurm/controller.sbatch](/mnt/d/local-llm-agent-lab/slurm/controller.sbatch) and [slurm/worker.sbatch](/mnt/d/local-llm-agent-lab/slurm/worker.sbatch)
- GPU resource syntax like `--gres=gpu:2`
- any site-specific `module load ...` bootstrap
- the real `OPENAI_API_KEY`
- the real `HF_HOME` fast-cache path
- whether `.venv` and model weights must be pre-staged because nodes are air-gapped
- the login node and SSH jump path used for port forwarding
- the actual cluster-visible repo path used in `REPO_DIR`

Why these are yours to fill in:

- Slurm resource names vary by site
- module/bootstrap commands vary by site
- cache/storage paths vary by site
- SSH access patterns vary by site
- credentials and hostnames are proprietary

Use [docs/cluster-checklist.md](/mnt/d/local-llm-agent-lab/docs/cluster-checklist.md) as the fill-in-the-blanks bring-up sheet.

## Launch script vs submit script

There are two kinds of Slurm scripts in this repo.

### 1. Launch script

This is for the long-lived controller service.

Use:

- [slurm/controller.sbatch](/mnt/d/local-llm-agent-lab/slurm/controller.sbatch)
- [scripts/slurm-launch-controller.sh](/mnt/d/local-llm-agent-lab/scripts/slurm-launch-controller.sh)

What it does:

- allocates the controller GPU resources
- requires a prebuilt `.venv`
- copies the chosen env preset into `.env`
- starts `vLLM`

Example:

```bash
./scripts/slurm-launch-controller.sh .env.h100x2.example gpu gpu:2
```

That helper expands to an `sbatch` call.

If you want to submit directly:

```bash
sbatch \
  --partition=gpu \
  --gres=gpu:2 \
  --export=ALL,REPO_DIR=/path/to/local-llm-agent-lab,ENV_FILE=.env.h100x2.example \
  slurm/controller.sbatch
```

### 2. Submit script

This is for short-lived experiment jobs.

Use:

- [slurm/worker.sbatch](/mnt/d/local-llm-agent-lab/slurm/worker.sbatch)
- [scripts/slurm-submit-worker.sh](/mnt/d/local-llm-agent-lab/scripts/slurm-submit-worker.sh)

What it does:

- submits one worker job
- runs one command
- writes Slurm logs

Example:

```bash
./scripts/slurm-submit-worker.sh test-train "python train.py --steps 1000" gpu gpu:1
```

Direct `sbatch` form:

```bash
sbatch \
  --job-name=test-train \
  --partition=gpu \
  --gres=gpu:1 \
  --export=ALL,REPO_DIR=/path/to/repo,JOB_NAME=test-train,RUN_CMD='python train.py --steps 1000' \
  slurm/worker.sbatch
```

## How to write a launch script

For a long-lived controller service, the script should:

1. request stable GPU resources
2. `cd` into the repo
3. use a Python environment that was prepared before `sbatch`
4. load the right `.env`
5. start `vLLM`

That is why [slurm/controller.sbatch](/mnt/d/local-llm-agent-lab/slurm/controller.sbatch) is shaped like this.

Minimal pattern:

```bash
#SBATCH --job-name=vllm-controller
#SBATCH --partition=gpu
#SBATCH --gres=gpu:2

cd /path/to/repo
cp .env.h100x2.example .env
./scripts/start-vllm.sh
```

## How to write a submit script

For a worker job, the script should:

1. request the right worker resources
2. `cd` into the experiment repo
3. run exactly one command
4. exit cleanly

That is why [slurm/worker.sbatch](/mnt/d/local-llm-agent-lab/slurm/worker.sbatch) takes `RUN_CMD`.

Minimal pattern:

```bash
#SBATCH --job-name=worker
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1

cd /path/to/repo
exec bash -lc "$RUN_CMD"
```

## What OpenCode should do in a Slurm setup

OpenCode should:

- talk to the controller `vLLM` endpoint
- edit code
- decide on experiments
- submit worker jobs with `sbatch`
- inspect results with `squeue`, `sacct`, and log files

OpenCode should **not** be the scheduler.

Slurm is already the scheduler.

Use [opencode.cluster.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.json.example) as the starting point for the remote controller config instead of reusing the laptop-local [opencode.json](/mnt/d/local-llm-agent-lab/opencode.json).

If you want to run `OpenCode` on your laptop while the controller stays on the cluster, use [opencode.cluster.portforward.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.portforward.json.example) together with an SSH tunnel.

Typical tunnel flow:

```bash
squeue -j <controller-job-id> -h -o "%N"
ssh -N -L 8000:<controller-node>:8000 <login-node>
```

That lets OpenCode talk to `http://127.0.0.1:8000/v1` on your laptop while the real `vLLM` process stays on the cluster.

## Practical control loop

The real loop should look like this:

```text
OpenCode
  -> calls sbatch for a worker job
  -> Slurm runs the job
  -> worker writes stdout/stderr logs
  -> OpenCode reads logs
  -> OpenCode decides next job
```

## Commands you will actually use

Launch controller:

```bash
./scripts/slurm-launch-controller.sh .env.h100x2.example gpu gpu:2
```

Submit worker:

```bash
./scripts/slurm-submit-worker.sh exp-001 "python train.py --steps 1000" gpu gpu:1
```

Watch queue:

```bash
squeue -u "$USER"
```

Inspect finished jobs:

```bash
sacct -u "$USER" --format=JobID,JobName,State,Elapsed,MaxRSS
```

Read controller logs:

```bash
tail -f logs/slurm/vllm-controller-<jobid>.out
```

Read worker logs:

```bash
tail -f logs/slurm/<job-name>-<jobid>.out
```

## First rollout I would do

1. launch a controller job with Slurm
2. verify `/v1/models`
3. point OpenCode at that endpoint
4. submit one toy worker job
5. inspect logs
6. only then build the real research loop

That is the right order for your environment.
