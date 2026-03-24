# Cluster Bring-Up Checklist

Use this as the exact fill-in-the-blanks checklist for your cluster. Replace the
`<...>` values with your real site-specific settings.

## 1. Choose the controller profile

Pick one:

- [cluster/profiles/controller-qwen3-coder-30b-a100.env](/mnt/d/local-llm-agent-lab/cluster/profiles/controller-qwen3-coder-30b-a100.env)
- [cluster/profiles/controller-qwen3-coder-30b-h100x2.env](/mnt/d/local-llm-agent-lab/cluster/profiles/controller-qwen3-coder-30b-h100x2.env)
- [cluster/profiles/controller-qwen3.5-2b-debug.env](/mnt/d/local-llm-agent-lab/cluster/profiles/controller-qwen3.5-2b-debug.env)

Copy it into the repo root as `.env`:

```bash
cp cluster/profiles/<chosen-profile>.env .env
```

## 2. Fill in the private values in `.env`

Edit [/.env](/mnt/d/local-llm-agent-lab/.env) and replace:

- `OPENAI_API_KEY=replace-me`
- `HF_HOME=/fast/local/cache/local-llm-agent-lab/<model-role>/huggingface`

Optional tuning:

- `VLLM_MAX_MODEL_LEN=<your target context>`
- `VLLM_GPU_MEMORY_UTILIZATION=<your target memory fraction>`

Why:

- API key is private
- cache path is site-specific
- memory/context tuning depends on your actual GPUs and workload

## 3. Fill in the Slurm-specific values

Edit:

- [slurm/controller.sbatch](/mnt/d/local-llm-agent-lab/slurm/controller.sbatch)
- [slurm/worker.sbatch](/mnt/d/local-llm-agent-lab/slurm/worker.sbatch)

Replace placeholders for:

- `#SBATCH --partition=<partition>`
- `#SBATCH --gres=<gpu-resource-syntax>`
- time limits
- CPU counts
- any `module load ...` lines your site needs

Why:

- Slurm naming and bootstrap commands are cluster-specific

## 4. Put the repo on the cluster

Make sure the repo exists at a real cluster-visible path:

```text
<repo-dir-on-cluster>
```

This path is what `REPO_DIR` should point to.

## 5. Prepare `.venv` before `sbatch`

If the controller nodes are air-gapped, prepare the virtualenv on a login node
or any machine that can access package indexes:

```bash
uv venv .venv --python 3.12
uv pip install --python .venv/bin/python -r requirements.txt
```

Why:

- the controller Slurm job no longer installs dependencies on the compute node
- air-gapped nodes should only consume a ready-to-run environment

## 6. Pre-stage model weights into `HF_HOME`

If the controller nodes cannot reach Hugging Face, populate the selected cache
path before submission.

Examples:

- download on a login node into the same shared `HF_HOME`
- rsync a prepared cache into the cluster cache path

Why:

- the job should not depend on internet access from the compute node

## 7. Submit the controller job

Helper form:

```bash
./scripts/slurm-launch-controller.sh .env <partition> <gres>
```

Direct `sbatch` form:

```bash
sbatch \
  --partition=<partition> \
  --gres=<gres> \
  --export=ALL,REPO_DIR=<repo-dir-on-cluster>,ENV_FILE=.env \
  slurm/controller.sbatch
```

Record:

- `CONTROLLER_JOB_ID=<job-id>`

## 8. Find the controller node

```bash
squeue -j <controller-job-id> -h -o "%N"
```

Record:

- `CONTROLLER_NODE=<node-hostname>`

## 9. Verify the controller endpoint on-cluster

From a cluster login node:

```bash
curl -H "Authorization: Bearer <api-key>" http://<controller-node>:8000/v1/models
```

Do not move on until this works.

## 10. Create the laptop SSH tunnel

From your laptop:

```bash
ssh -N -L 8000:<controller-node>:8000 <login-node>
```

If needed, adapt for your site:

```bash
ssh -J <jump-host> -N -L 8000:<controller-node>:8000 <login-node>
```

## 11. Configure OpenCode for the tunnel

Use:

- [opencode.cluster.portforward.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.portforward.json.example)

Fill in:

- `"apiKey": "<api-key>"`

Leave the tunnel endpoint as:

```text
http://127.0.0.1:8000/v1
```

## 12. Start using the controller from your laptop

With the SSH tunnel active, run `OpenCode` using the port-forward config and
verify it sees:

- `cluster-qwen3-coder`

or the alias from the profile you chose.

## 13. Submit a worker job

Helper form:

```bash
./scripts/slurm-submit-worker.sh <job-name> "<command>" <partition> <gres>
```

Direct `sbatch` form:

```bash
sbatch \
  --job-name=<job-name> \
  --partition=<partition> \
  --gres=<gres> \
  --export=ALL,REPO_DIR=<repo-dir-on-cluster>,JOB_NAME=<job-name>,RUN_CMD='<command>' \
  slurm/worker.sbatch
```

## 14. Watch logs and queue state

```bash
squeue -j <job-id>
sacct -j <job-id>
```

Logs will be under:

```text
logs/slurm/
```

## Quick sanity list

Before you call it ready, confirm all of these are true:

- `.env` has a real API key
- `.env` has a real fast `HF_HOME`
- `.venv` was prepared before `sbatch`
- required model weights are already in `HF_HOME`
- controller `sbatch` file has real partition/GRES values
- worker `sbatch` file has real partition/GRES values
- controller job is running
- `/v1/models` works on the cluster node
- SSH tunnel is up from the laptop
- OpenCode is pointing at the tunneled endpoint
- one worker job has completed and produced logs
