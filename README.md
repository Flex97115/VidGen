# VidGen

Serverless video generation pipeline on RunPod (RTX 5090) using Wan2.2 I2V A14B with ComfyUI.

**Stack**: ComfyUI · Wan2.2 I2V A14B (FP8) · Lightning LoRA · RunPod Serverless · Terraform/Terragrunt · Ansible · Nix

This project is based on the work of [wlsdml1114/generate_video](https://github.com/wlsdml1114/generate_video) and [kijai/ComfyUI-WanVideoWrapper](https://github.com/kijai/ComfyUI-WanVideoWrapper). 
Unlike `generate_video`, models are not baked into the Docker image — cold start times were too long (~60min pull). Instead, models are stored on a RunPod network volume and mounted at runtime.

---

## Prerequisites

- [Nix](https://nixos.org/download) with `flake` and `nix-command` enabled
- [RunPod](https://runpod.io) account with an API key
- [GitHub Container Registry](https://ghcr.io) to host the worker image

---

## Setup

### 1. Clone and enter the dev environment

```bash
git clone <repo>
cd VidGen
nix develop
```

### 2. Configure environment variables

```bash
cp .env.example .env
```

| Variable | Description |
|----------|-------------|
| `RUNPOD_API_KEY` | RunPod API key (Settings → API Keys) |
| `SSH_PUBLIC_KEY` | Contents of `~/.ssh/id_ed25519.pub` |
| `GITHUB_USER` | Your GitHub username |
| `GITHUB_TOKEN` | GitHub token with `write:packages` scope |
| `WORKER_IMAGE` | Docker image (e.g. `ghcr.io/you/vidgen-worker:latest`) |

---

## Deployment

### Step 1 — Build and push the Docker image

```bash
just push
```

### Step 2 — Deploy infrastructure

```bash
just deploy
```

This runs in order:
1. Create an 80 GB network volume on RunPod (EU-RO-1)
2. Start a temporary setup pod (RTX 2000 Ada)
3. Download all models to the volume via Ansible (~1-2h)
4. Destroy the setup pod (models stay on the volume)

### Step 3 — Create the RunPod template (once)

> The Terraform RunPod provider does not support template creation.

1. Go to [RunPod → Serverless → My Templates → New Template](https://www.runpod.io/console/serverless/user/templates)
2. Fill in:
   - **Container image**: value of `WORKER_IMAGE`
   - **Container registry credentials**: Username = `GITHUB_USER`, Password = `GITHUB_TOKEN` (scope `read:packages`)
   - **Container disk**: `20 GB`
   - **Volume mount path**: `/runpod-volume`

### Step 4 — Create the serverless endpoint (once)

> The Terraform RunPod provider v1.0.1 has a blocking bug on `runpod_endpoint`.

1. Go to **RunPod → Serverless → New Endpoint**
2. Configure:
   - **Template**: select the template from step 3
   - **GPU**: `NVIDIA GeForce RTX 5090`
   - **Network Volume**: select `vidgen-models`
   - **Min workers**: `0`
   - **Max workers**: `2`
   - **FlashBoot**: enabled
   - **Data center**: `EU-RO-1`

---

## API Usage

```bash
curl -X POST https://api.runpod.ai/v2/<ENDPOINT_ID>/runsync \
  -H "Authorization: Bearer $RUNPOD_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "input": {
      "image_url": "https://...",
      "prompt": "A woman smiling at the camera",
      "width": 480,
      "height": 848,
      "length": 81,
      "steps": 8,
      "cfg": 2.0,
      "seed": 42
    }
  }'
```

### Input parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `image_url` / `image_base64` / `image_path` | string | white image | Start frame |
| `end_image_url` / `end_image_base64` | string | — | End frame (enables FLF2V workflow) |
| `prompt` | string | `""` | Positive prompt |
| `negative_prompt` | string | see handler.py | Negative prompt |
| `width` | int | `480` | Width (multiple of 16) |
| `height` | int | `848` | Height (multiple of 16) |
| `length` | int | `81` | Number of frames — use `4n+1` values: 81 (~5s), 113 (~7s), 161 (~10s) |
| `steps` | int | `8` | Denoising steps |
| `cfg` | float | `2.0` | CFG scale |
| `seed` | int | `0` | Generation seed |
| `lora_pairs` | array | `[]` | Custom LoRA pairs (max 4) |

### Decode the response to a video file

```bash
jq -r '.output.video' response.json | base64 -d > output.mp4
```

---

## Available commands

```bash
just --list
```

---

## Destruction

```bash
just destroy-all
```

> **Warning**: this deletes the network volume and all downloaded models (~60 GB).