# syntax=docker/dockerfile:1
# ============================================================================
# comfyui-h3-combat-lab: Dedicated RunPod lab image for MiniMax H3 + SelfLift
# Combat VFX (NPChocdungAI Ep4 workflow).
#
# Built FROM hearmeman/comfyui-base and upgraded to ComfyUI >= v0.46 so
# BlockSparseAttention and ModelAttentionBackend core nodes are available.
# ============================================================================
ARG BASE_IMAGE=hearmeman/comfyui-base:cu130-comfy0.45.0-989d93d0-torch2.11.0
FROM ${BASE_IMAGE}

# Upgrade ComfyUI core to >= 0.46 (required for BlockSparseAttention & ModelAttentionBackend)
RUN cd /ComfyUI && \
    git fetch --depth=1 origin master && \
    git reset --hard origin/master && \
    pip install --no-cache-dir -r requirements.txt

# Install only the 6 custom nodes required by the Ep4 MiniMax H3 SelfLift Combat workflow
RUN for repo in \
    https://github.com/T8mars/comfyui-minimax-h3-audio-T8.git \
    https://github.com/facok/comfyui-SelfLift.git \
    https://github.com/yichengup/ComfyUI-YCNodes-MiniMax-H3.git \
    https://github.com/kijai/ComfyUI-KJNodes.git \
    https://github.com/pixaroma/ComfyUI-Pixaroma.git \
    https://github.com/rgthree/rgthree-comfy.git; \
    do \
        cd /ComfyUI/custom_nodes; \
        repo_dir=$(basename "$repo" .git); \
        if [ ! -d "/ComfyUI/custom_nodes/$repo_dir" ]; then \
            git clone --depth=1 "$repo"; \
        fi; \
        if [ -f "/ComfyUI/custom_nodes/$repo_dir/requirements.txt" ]; then \
            pip install --no-cache-dir -r "/ComfyUI/custom_nodes/$repo_dir/requirements.txt"; \
        fi; \
        if [ -f "/ComfyUI/custom_nodes/$repo_dir/install.py" ]; then \
            python "/ComfyUI/custom_nodes/$repo_dir/install.py"; \
        fi; \
    done

# Reassert GPU onnxruntime after custom node installs
RUN --mount=type=cache,target=/root/.cache/pip \
    pip uninstall -y onnxruntime onnxruntime-gpu 2>/dev/null || true; \
    pip install onnxruntime-gpu $ORT_INDEX_ARGS

RUN python3 -c "import onnxruntime; p = onnxruntime.get_available_providers(); assert 'CUDAExecutionProvider' in p, p; print('onnxruntime providers OK:', p)"

COPY src/start_script.sh /start_script.sh
RUN chmod +x /start_script.sh

CMD ["/start_script.sh"]
