FROM lmsysorg/sglang:dev

ARG SM120_CACHE_URL="https://github.com/raulconq/exodia-sglang-5090/releases/download/v1/sm120_sglang_cache.tar.gz"

RUN apt-get update -qq \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
       openssh-server curl ca-certificates ffmpeg \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/sshd /root/.ssh /root/.cache /workspace/models /workspace/merged /workspace/logs /workspace/footage-models \
    && chmod 700 /root/.ssh \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config || true

RUN pip install --no-cache-dir -q "huggingface_hub[hf_xet]>=0.30.0" safetensors uv \
    && (uv venv /opt/footage-models --python 3.12 || uv venv /opt/footage-models) \
    && uv pip install --python /opt/footage-models/bin/python --no-cache -q \
       --index-strategy unsafe-best-match \
       --extra-index-url https://download.pytorch.org/whl/cu128 \
       "torch==2.8.0+cu128" "torchaudio==2.8.0+cu128" "torchvision==0.23.0+cu128" \
       "onnxruntime-gpu>=1.22.0" \
       "transformers==4.57.6" "huggingface_hub[hf_xet]>=0.30.0" "safetensors>=0.4.5" \
       "tokenizers>=0.20.0" "pillow>=10.0.0" "numpy>=2.1.0,<2.6" \
       "opencv-python-headless>=4.10.0" "whisperx==3.8.6" \
    && uv pip uninstall --python /opt/footage-models/bin/python onnxruntime \
    && uv pip install --python /opt/footage-models/bin/python --no-cache -q --reinstall-package onnxruntime-gpu "onnxruntime-gpu>=1.22.0" \
    && /opt/footage-models/bin/python -c "import torch, onnxruntime as ort, transformers, cv2, whisperx; assert '12.8' in (torch.version.cuda or ''), torch.version.cuda; assert 'CUDAExecutionProvider' in ort.get_available_providers(), ort.get_available_providers(); print('footage-models OK:', torch.__version__, ort.__version__, ort.get_available_providers())"

RUN if [ -n "$SM120_CACHE_URL" ]; then \
      curl -fsSL "$SM120_CACHE_URL" | tar -xz -C /root/.cache; \
    fi
