output "pod_id" {
  description = "ID of the created pod"
  value       = runpod_pod.this.id
}

output "pod_public_ip" {
  description = "Public IP of the pod"
  value       = runpod_pod.this.public_ip
}