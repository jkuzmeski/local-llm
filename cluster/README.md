# Cluster Folder

This folder holds cluster-specific templates and notes that should stay separate
from the laptop-local setup.

## Port-forwarded controller workflow

If you want to run `OpenCode` on your laptop while the controller model runs on
the cluster:

1. submit the controller Slurm job
2. find the controller node hostname
3. create an SSH tunnel from your laptop to the controller port
4. point `OpenCode` at `http://127.0.0.1:8000/v1`

Typical flow:

```bash
JOB_ID=<controller-job-id>
squeue -j "$JOB_ID" -h -o "%N"
```

Then from your laptop:

```bash
ssh -N -L 8000:<controller-node>:8000 <login-node>
```

If your cluster requires a jump host or `ProxyJump`, adapt the SSH command to
your site.

Use [opencode.cluster.portforward.json.example](/mnt/d/local-llm-agent-lab/opencode.cluster.portforward.json.example)
for this mode.

## Model cache layout

Do not download large model weights into:

- the git checkout
- a small home-directory quota
- a slow network path unless you have to

Prefer a fast SSD-backed path such as:

```text
/fast/local/cache/local-llm-agent-lab/
```

Suggested layout:

```text
/fast/local/cache/local-llm-agent-lab/
  controller-qwen3-coder-30b/
    huggingface/
  controller-qwen3.5-2b-debug/
    huggingface/
  embeddings-qwen3-0.6b/
    huggingface/
```

Keeping one cache directory per model family makes it easier to switch models
without mixing partial downloads or scratch experiments.

## Profiles

Use the files in [cluster/profiles](/mnt/d/local-llm-agent-lab/cluster/profiles)
as ready-made `.env` starting points for common cluster roles.
