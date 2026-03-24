# Model Notes

Practical starting points for this box:

- `Qwen/Qwen3.5-2B`: current best local learning model in this repo
- `Qwen/Qwen2.5-Coder-3B-Instruct`: fallback if you want a simpler text-only coder model family
- `Qwen/Qwen2.5-7B-Instruct` or quantized 7B variants: try later if you want stronger responses and can tolerate more VRAM pressure

For cluster hardware like A100 or dual H100, this repo assumes a separate controller tier:

- `Qwen/Qwen3-Coder-30B-A3B-Instruct`
- `qwen3_xml` parser

For agent harnesses, the important constraint is not just raw generation quality. Tool-calling behavior matters more than it does in a normal chat app.

Local Qwen3.5 tool use in this repo is enabled through:

```text
--enable-auto-tool-choice --tool-call-parser qwen3_coder
```

The cluster controller path uses:

```text
--enable-auto-tool-choice --tool-call-parser qwen3_xml
```

If you switch models again, revisit the parser and chat-template requirements in the `vLLM` tool-calling docs before assuming the harness is broken.
