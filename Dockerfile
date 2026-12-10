FROM lmsysorg/sglang:dev

ARG SM120_CACHE_URL="https://github.com/raulconq/exodia-sglang-5090/releases/download/v1/sm120_sglang_cache.tar.gz"

RUN apt-get update -qq \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
       openssh-server curl ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/sshd /root/.ssh /root/.cache /workspace/models /workspace/merged /workspace/logs \
    && chmod 700 /root/.ssh \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config || true

RUN pip install --no-cache-dir -q "huggingface_hub[hf_xet]>=0.30.0" safetensors uv \
    && (uv venv /opt/search-vllm --python 3.12 || uv venv /opt/search-vllm) \
    && uv pip install --python /opt/search-vllm/bin/python --no-cache -q vllm

RUN if [ -n "$SM120_CACHE_URL" ]; then \
      curl -fsSL "$SM120_CACHE_URL" | tar -xz -C /root/.cache; \
    fi
