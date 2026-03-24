# Cluster Profiles

These are ready-made `.env` templates for common cluster model choices.

## How to use them

Copy one profile into the repo root as `.env` before launching the controller:

```bash
cp cluster/profiles/controller-qwen3-coder-30b-h100x2.env .env
```

Then edit:

- `OPENAI_API_KEY`
- `HF_HOME`
- any context or GPU-memory settings your site needs

## Current profiles

- `controller-qwen3-coder-30b-a100.env`: main single-A100 controller profile
- `controller-qwen3-coder-30b-h100x2.env`: main dual-H100 controller profile
- `controller-qwen3.5-2b-debug.env`: tiny debug profile for bring-up and fast smoke tests

Keep the served model alias stable inside each profile. That lets you swap
underlying weights while keeping the harness config predictable.
