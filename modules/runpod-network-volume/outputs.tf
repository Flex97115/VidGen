output "network_volume_id" {
  description = "ID of the created network volume"
  value       = runpod_network_volume.this.id
}

output "network_volume_name" {
  description = "Name of the created network volume"
  value       = runpod_network_volume.this.name
}
