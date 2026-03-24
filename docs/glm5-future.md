# GLM-5 Future Phase

This note is for a later phase, not the current recommended setup.

Your current recommended path is still:

- `OpenCode`
- `vLLM`
- `Qwen/Qwen3-Coder-30B-A3B-Instruct`
- `Slurm`

This document exists because you said you eventually want to run:

```text
zai-org/GLM-5
```

## Why this is a future phase

GLM-5 is not just a larger swap of the current controller model.

Based on the current public model card and `vLLM` recipe, GLM-5 serving is a materially heavier deployment problem than the current Qwen plan.

What the current references show:

- the `vLLM` recipe is written around `zai-org/GLM-5-FP8`
- it uses `--tensor-parallel-size 8`
- it uses `--tool-call-parser glm47`
- it uses `--reasoning-parser glm45`
- it calls out additional setup details for FP8 serving

That means this should be treated as a separate serving project, not a day-one controller swap.

## What changes from the current stack

### Current controller path

Current recommended controller:

```text
Qwen/Qwen3-Coder-30B-A3B-Instruct
```

Current parser expectation:

```text
qwen3_xml
```

Current hardware assumption:

- single A100 or dual H100 is a reasonable first target

### Future GLM-5 path

Future controller:

```text
zai-org/GLM-5-FP8
```

Future parser expectation:

```text
--tool-call-parser glm47
--reasoning-parser glm45
```

Future hardware assumption:

- more than your current dual-H100 starting point may be needed for the intended serving path

## What I would not do

Do not try to:

- bring up your first Slurm controller endpoint
- switch to GLM-5
- debug new parsers
- change model family
- change context behavior

all in one step.

That is too many variables.

## Sensible rollout order

### Phase 1. Stable local learning

Already underway:

- local `vLLM`
- local OpenCode
- small Qwen coder models

### Phase 2. Stable cluster controller

Do this first:

- deploy one Slurm-backed controller endpoint
- use `Qwen/Qwen3-Coder-30B-A3B-Instruct`
- make OpenCode talk to that endpoint
- make Slurm worker submission reliable

### Phase 3. Separate GLM-5 serving experiment

Only after phase 2 works:

- create a dedicated GLM-5 serving branch or config
- pin a tested `vLLM` version for GLM-5
- pin the matching `transformers` version if required
- validate parser behavior
- validate reasoning mode behavior
- validate memory and throughput on your actual hardware

### Phase 4. Controller swap decision

Only after GLM-5 serves reliably:

- compare it against the Qwen controller stack
- decide whether it is actually better for your workload

Do not assume “bigger” means “better operational controller.”

## What to expect technically

Compared with the current Qwen controller path, a GLM-5 phase likely means:

- a newer or specially pinned `vLLM` build
- possible `transformers` upgrades beyond your current baseline
- FP8-specific setup
- parser changes
- more demanding hardware requirements
- more complex debugging when something breaks

## Recommended way to track it

Treat GLM-5 as a separate controller profile, not as an edit to the current one.

That means:

- separate env file
- separate OpenCode provider/model config
- separate Slurm launch script if needed
- separate validation checklist

## The one-sentence rule

Get the Slurm + OpenCode + Qwen controller stack stable first, then treat GLM-5 as a new serving project on top of that, not as a small upgrade.
