# Model Notes

Practical starting points for this box:

- `Qwen/Qwen2.5-1.5B-Instruct`: safest bring-up model
- `Qwen/Qwen2.5-Coder-3B-Instruct`: better default for code-oriented experiments
- `Qwen/Qwen2.5-7B-Instruct`: try later if you want stronger responses and can tolerate more VRAM pressure

For cluster hardware like A100 or dual H100, keep the same initial model until the full serving and harness loop is stable. Hardware upgrades are the wrong time to also change model family, parser, and serving topology at once.

For agent harnesses, the important constraint is not just raw generation quality. Tool-calling behavior matters more than it does in a normal chat app.

This repo enables Qwen-style tool use through:

```text
--enable-auto-tool-choice --tool-call-parser hermes
```

If you switch away from Qwen2.5 models, revisit the parser and chat-template requirements in the `vLLM` tool-calling docs before assuming the harness is broken.
