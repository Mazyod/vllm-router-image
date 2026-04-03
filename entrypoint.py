#!/usr/bin/env python3
"""Thin entrypoint that reads a YAML config and exec's vllm-router."""

import os
import sys
from pathlib import Path

CONFIG_PATH = Path(os.environ.get("CONFIG_PATH", "/etc/vllm/router.yml"))

POLICY_MAP = {
    "roundrobin": "round_robin",
}

DEFAULTS = {
    "host": "0.0.0.0",
    "port": 8080,
    "backend": "vllm",
    "health_check_interval_secs": 30,
    "request_timeout_secs": 300,
    "retry_max_retries": 3,
}


def build_args(cfg: dict) -> list[str]:
    routing_logic = cfg.get("routing_logic", "roundrobin")
    policy = POLICY_MAP.get(routing_logic, routing_logic)

    worker_urls = []
    for model in (cfg.get("static_models") or {}).values():
        worker_urls.extend(model.get("static_backends") or [])

    if not worker_urls:
        print("[entrypoint] WARNING: no worker URLs found in config", file=sys.stderr)

    args = [
        "--host", str(cfg.get("host", DEFAULTS["host"])),
        "--port", str(cfg.get("port", DEFAULTS["port"])),
        "--backend", str(cfg.get("backend", DEFAULTS["backend"])),
        "--policy", policy,
        "--health-check-interval-secs", str(cfg.get("health_check_interval_secs", DEFAULTS["health_check_interval_secs"])),
        "--request-timeout-secs", str(cfg.get("request_timeout_secs", DEFAULTS["request_timeout_secs"])),
        "--retry-max-retries", str(cfg.get("retry_max_retries", DEFAULTS["retry_max_retries"])),
    ]

    if worker_urls:
        args.append("--worker-urls")
        args.extend(worker_urls)

    extra = cfg.get("extra_args", "")
    if extra:
        args.extend(extra.split())

    return args


def main():
    if not CONFIG_PATH.is_file():
        print(f"[entrypoint] No config at {CONFIG_PATH} -- forwarding raw args to vllm-router", flush=True)
        os.execvp("vllm-router", ["vllm-router", *sys.argv[1:]])

    import yaml

    print(f"[entrypoint] Loading config from {CONFIG_PATH}", flush=True)
    cfg = yaml.safe_load(CONFIG_PATH.read_text()) or {}

    args = build_args(cfg)
    print(f"[entrypoint] exec vllm-router {' '.join(args)}", flush=True)
    os.execvp("vllm-router", ["vllm-router", *args])


if __name__ == "__main__":
    main()
