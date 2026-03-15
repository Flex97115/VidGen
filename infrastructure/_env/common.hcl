locals {
  # RunPod configuration
  runpod_api_key   = get_env("RUNPOD_API_KEY", "")
  runpod_datacenter = "EU-RO-1"
}
