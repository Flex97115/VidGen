set dotenv-load := true

# List available recipes
default:
    @just --list

# ============================================================
#  MAIN COMMANDS
# ============================================================

# [1/2] Build and push the worker Docker image to GHCR
push: build
    echo $GITHUB_TOKEN | docker login ghcr.io -u $GITHUB_USER --password-stdin
    docker push $WORKER_IMAGE

# [2/2] Deploy all infrastructure: network volume → setup pod → download models → destroy pod
deploy: deploy-volume deploy-pod _download-and-cleanup

# ============================================================
#  INFRASTRUCTURE (step by step)
# ============================================================

# Create the network volume on RunPod
deploy-volume:
    cd infrastructure/runpod/network-volume && terragrunt apply -auto-approve

# Start a temporary setup pod and generate the Ansible inventory
deploy-pod:
    cd infrastructure/runpod/setup-pod && terragrunt apply -auto-approve
    bash ansible/scripts/generate-inventory.sh

# Download all models to the network volume via Ansible (~1-2h)
download-models:
    ansible-playbook -i ansible/inventory.yml ansible/playbooks/download-models.yml

# Destroy the setup pod (models stay on the volume)
destroy-pod:
    cd infrastructure/runpod/setup-pod && terragrunt destroy -auto-approve

# ============================================================
#  UTILS
# ============================================================

# Build the worker image for linux/amd64 (required by RunPod)
build:
    docker build --platform linux/amd64 -t $WORKER_IMAGE docker/worker/

# Run terraform plan on all modules
plan: plan-volume plan-pod

# Run terraform plan on the network volume module
plan-volume:
    cd infrastructure/runpod/network-volume && terragrunt plan

# Run terraform plan on the setup pod module
plan-pod:
    cd infrastructure/runpod/setup-pod && terragrunt plan

# Validate all terraform modules
validate:
    cd infrastructure/runpod/network-volume && terragrunt validate
    cd infrastructure/runpod/setup-pod && terragrunt validate

# ============================================================
#  DESTRUCTION
# ============================================================

# Destroy all infrastructure — WARNING: deletes the network volume and all models!
destroy-all:
    cd infrastructure/runpod/setup-pod && terragrunt destroy -auto-approve || true
    cd infrastructure/runpod/network-volume && terragrunt destroy -auto-approve

# ============================================================
#  INTERNAL
# ============================================================

_download-and-cleanup:
    #!/usr/bin/env bash
    set -euo pipefail
    trap 'echo "Destroying setup pod..." && just destroy-pod' EXIT
    just download-models