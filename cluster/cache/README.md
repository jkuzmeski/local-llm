# Cluster Cache

This directory documents the recommended cache layout for cluster deployments.

The actual model weights should live on cluster storage, not inside the git
checkout on your laptop. Use a path like:

```text
/fast/local/cache/local-llm-agent-lab/
```

One practical convention is:

```text
/fast/local/cache/local-llm-agent-lab/
  controller-qwen3-coder-30b/huggingface
  controller-qwen3.5-2b-debug/huggingface
  embeddings-qwen3-0.6b/huggingface
```

Then set `HF_HOME` in the selected cluster profile to the matching directory.
