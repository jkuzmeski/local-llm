# Embeddings

Yes, an embedding model is a separate thing.

It does not replace the controller model. It solves a different problem:

- semantic search
- retrieval
- code or document indexing
- reranking pipelines

## Do you need one now

Not for the first cluster bring-up.

Your first milestone is:

1. one stable controller model
2. one stable OpenCode connection
3. one stable Slurm worker loop

Add an embedding model later if you want retrieval over:

- your codebase
- experiment logs
- papers
- notes
- internal docs

## Recommended first embedding model

Start small:

```text
Qwen/Qwen3-Embedding-0.6B
```

Why:

- small enough to be cheap to run
- good enough to prove the retrieval path
- separate from the controller so failures are easier to isolate

## How to run it

Treat it as a separate service.

Do not replace the controller `vLLM` server with the embedding model.

Give it:

- a different port
- a different served model alias
- its own `HF_HOME`

Example role split:

```text
controller:
  model = Qwen/Qwen3-Coder-30B-A3B-Instruct
  port = 8000

embeddings:
  model = Qwen/Qwen3-Embedding-0.6B
  port = 8001
```

That keeps the agent-control plane separate from retrieval infrastructure.

One straightforward `vLLM` serving pattern is:

```bash
vllm serve Qwen/Qwen3-Embedding-0.6B \
  --task embed \
  --host 0.0.0.0 \
  --port 8001 \
  --served-model-name cluster-embed \
  --api-key replace-me
```

Then call the OpenAI-compatible embeddings endpoint on `/v1/embeddings`.
