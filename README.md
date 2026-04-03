# vllm-router-image

Lightweight wrapper around the official [vllm/vllm-router](https://github.com/vllm-project/router) that adds YAML config file support.

## Why

The official vLLM router is a high-performance Rust binary (~226 MB) but only accepts CLI flags. In production environments (Docker Swarm, Kubernetes), externalizing configuration to a file is cleaner and more maintainable. This image adds a thin entrypoint that reads a YAML config and translates it to CLI flags.

If no config file is found, the entrypoint passes all arguments directly to `vllm-router`, so the image is fully backwards-compatible.

## Usage

Pull the image from ghcr.io:

```
docker pull ghcr.io/mazyod/vllm-router-image:latest
```

### docker-compose

```yaml
services:
  vllm-router:
    image: ghcr.io/mazyod/vllm-router-image:latest
    volumes:
      - ./router.yml:/etc/vllm/router.yml:ro
    ports:
      - "8080:8080"
```

The entrypoint looks for a config file at `/etc/vllm/router.yml` by default. Override the path with the `CONFIG_PATH` environment variable.

### Example config

```yaml
routing_logic: roundrobin
backend: vllm

static_models:
  Qwen/Qwen3-8B:
    static_model_type: chat
    static_backends:
      - http://vllm-chat-1:8000
      - http://vllm-chat-2:8000
  Qwen/Qwen2.5-VL-7B-Instruct:
    static_model_type: chat
    static_backends:
      - http://vllm-vision-1:8000

extra_args: --log-level debug
```

### Config-to-CLI mapping

| YAML key                              | CLI flag                       | Default    | Notes                                       |
|---------------------------------------|--------------------------------|------------|---------------------------------------------|
| `routing_logic`                       | `--policy`                     | roundrobin | `roundrobin` maps to `round_robin`          |
| `static_models.*.static_backends`     | `--worker-urls`                | --         | Collected from all models                   |
| `host`                                | `--host`                       | 0.0.0.0    |                                             |
| `port`                                | `--port`                       | 8080       |                                             |
| `backend`                             | `--backend`                    | vllm       |                                             |
| `health_check_interval_secs`          | `--health-check-interval-secs` | 30         |                                             |
| `request_timeout_secs`                | `--request-timeout-secs`       | 300        |                                             |
| `retry_max_retries`                   | `--retry-max-retries`          | 3          |                                             |
| `extra_args`                          | (passed through verbatim)      | --         |                                             |

## Building locally

```
docker build -t vllm-router-image .
```

To pin a specific upstream tag:

```
docker build --build-arg UPSTREAM_TAG=v0.1.0 -t vllm-router-image .
```

## Automated builds

GitHub Actions checks weekly for new upstream tags and publishes images to ghcr.io.

## License

[Apache 2.0](LICENSE)
