# Future Plans

Potential enhancements for vllm-router-image.

## Chat template support for embedding and rerank models

Models like Qwen3-Embedding and rerank models require chat templates that the upstream vLLM router does not currently handle. The router's `EmbeddingRequest` struct strips unknown fields during deserialization -- it only defines `model`, `input`, `encoding_format`, `user`, `dimensions`, and `rid`, so the `messages` field is dropped. See `vllm-project/router/src/protocols/spec.rs`.

A future enhancement could bake in chat template definitions (as config) and inject them into embedding/rerank requests before forwarding to the backend. This would bridge the gap until the upstream router adds native support.

## Upstream config file support

We have opened an issue ([vllm-project/router#132](https://github.com/vllm-project/router/issues/132)) requesting a native `--config` flag in the upstream router. If accepted, this wrapper image may become unnecessary -- which would be the ideal outcome. Track progress there.

## Model aliases

The production-stack router supported `static_aliases` to map short model names to full names (e.g., `chat` to `Qwen/Qwen3-8B`). The upstream router has no alias mechanism.

This could be handled at the entrypoint level by configuring `--served-model-name` on the vLLM runners, or by adding a lightweight alias proxy in the entrypoint.
