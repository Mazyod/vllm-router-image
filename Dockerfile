ARG UPSTREAM_TAG=nightly
FROM vllm/vllm-router:${UPSTREAM_TAG}

RUN pip install --no-cache-dir pyyaml

COPY entrypoint.py /entrypoint.py

ENTRYPOINT ["python3", "/entrypoint.py"]
