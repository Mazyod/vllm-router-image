ARG UPSTREAM_TAG=nightly
FROM vllm/vllm-router:${UPSTREAM_TAG}

# Install yq (mikefarah/yq) – multi-arch via TARGETARCH build arg
ARG TARGETARCH
ADD https://github.com/mikefarah/yq/releases/latest/download/yq_linux_${TARGETARCH} /usr/local/bin/yq
RUN chmod +x /usr/local/bin/yq

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
