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

# Existing ComfyUI install on the volume: keep it as is.
# RunPod's /start.sh re-syncs /opt/comfyui-baked over the volume whenever the bundle
# manifest differs, which takes minutes on a network volume and overwrites the volume's
# ComfyUI. Marking the manifest as current makes it log "bundle is current" and skip it.
# A brand-new volume (no ComfyUI yet) still gets the normal first-time copy.
# Set COMFYUI_SYNC_BAKED=1 to get RunPod's default behaviour back for this boot.
BAKED_MANIFEST=/opt/comfyui-baked/.runpod-bundle-version
if [ "${COMFYUI_SYNC_BAKED:-0}" != "1" ] \
   && [ -f "$COMFYUI_DIR/main.py" ] && [ -d "$COMFYUI_DIR/comfy" ] && [ -d "$COMFYUI_DIR/comfy_extras" ]; then
  cp "$BAKED_MANIFEST" "$COMFYUI_DIR/.runpod-bundle-version"
  echo "[entrypoint] Existing ComfyUI found in $COMFYUI_DIR: not syncing the image's bundle (COMFYUI_SYNC_BAKED=1 to force)."
fi

exec /start.sh "$@"
