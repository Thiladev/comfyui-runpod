#!/usr/bin/env bash
set -uo pipefail

MODELS_DIR="${MODELS_DIR:-/models}"
COMFYUI_DIR="/workspace/runpod-slim/ComfyUI"

# Standard model sub-folders, so an empty /models mount works
mkdir -p "$MODELS_DIR"/{checkpoints,clip,clip_vision,configs,controlnet,diffusion_models,unet,embeddings,loras,text_encoders,upscale_models,vae,vae_approx,gligen,hypernetworks,style_models,photomaker,model_patches} 2>/dev/null \
  || echo "[entrypoint] WARNING: could not create sub-folders in $MODELS_DIR (read-only mount?)"

mountpoint -q "$MODELS_DIR" || echo "[entrypoint] NOTE: $MODELS_DIR is not a mount; models will use container disk."

# Existing volume: RunPod's sync never touches extra_model_paths.yaml, so refresh it here.
# (On a brand-new volume the dir doesn't exist yet and is created from the baked copy.)
[ -d "$COMFYUI_DIR" ] && cp /opt/extra_model_paths.yaml "$COMFYUI_DIR/extra_model_paths.yaml"

exec /start.sh "$@"
