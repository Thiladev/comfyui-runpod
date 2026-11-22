# ComfyUI for RunPod (on top of `runpod/comfyui`)

A thin layer over RunPod's official ComfyUI image that makes ComfyUI read all models from `/models`.

## Build (pick your version = pick the base tag)

Tags look like `2.4.1-comfyuiv0.44.0-cuda13.2` (image version, ComfyUI version, CUDA): https://hub.docker.com/r/runpod/comfyui/tags

```bash
docker build \
  --build-arg RUNPOD_COMFYUI_TAG=2.4.1-comfyuiv0.44.0-cuda13.2 \
  -t youruser/comfyui:0.44.0-cuda13.2 .
docker push youruser/comfyui:0.44.0-cuda13.2
```

## Models

`extra_model_paths.yaml` maps every ComfyUI model type to `/models/<type>/`.
Mount your volume at `/models`:

- **RunPod**: Network Volume → set *Volume Mount Path* to `/models` in the template/pod.
- **Local test**: `docker run --gpus all -p 8188:8188 -v /path/to/models:/models youruser/comfyui:0.44.0-cuda13.2`

Missing sub-folders are created at startup. `/models` is the default location for downloads too (`is_default: true`).

RunPod's `/start.sh` keeps ComfyUI in `/workspace/runpod-slim/ComfyUI` (the volume) and re-syncs it from the image when the bundle changes. It never touches `extra_model_paths.yaml`, so the entrypoint rewrites it on each start.

## Extra flags

Use RunPod's own mechanism: put them in `/workspace/runpod-slim/comfyui_args.txt`.
