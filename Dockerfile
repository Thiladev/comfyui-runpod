# syntax=docker/dockerfile:1
# Thin layer on RunPod's official ComfyUI image. The ComfyUI version is the tag:
#   <image-version>-comfyuiv<COMFYUI_VERSION>-cuda<CUDA>   e.g. 2.4.1-comfyuiv0.44.0-cuda13.2
# Tags: https://hub.docker.com/r/runpod/comfyui/tags
ARG RUNPOD_COMFYUI_TAG=2.4.1-comfyuiv0.44.0-cuda13.2
FROM runpod/comfyui:${RUNPOD_COMFYUI_TAG}

ENV MODELS_DIR=/models

# Default login for ComfyUI (RunPod's /start.sh refuses to start it without one, 12+ chars).
# Placeholder only, so a first start doesn't hang: it is public (image layers and repo).
# Override per pod by setting COMFYUI_PASSWORD in the RunPod template / docker run -e.
ENV COMFYUI_PASSWORD=tdWW7ER7W45etsy6VXQkdocl

# Make ComfyUI read every model type from /models.
# Baked copy: first-time setup copies /opt/comfyui-baked to the volume.
COPY extra_model_paths.yaml /opt/comfyui-baked/extra_model_paths.yaml
# Master copy used by the entrypoint for volumes that already exist.
COPY extra_model_paths.yaml /opt/extra_model_paths.yaml
COPY entrypoint.sh /comfyui-entrypoint.sh
RUN chmod +x /comfyui-entrypoint.sh

ENTRYPOINT ["/comfyui-entrypoint.sh"]
