variable "runpod_api_key" {
  description = "RunPod API key"
  type        = string
  sensitive   = true
}

variable "name" {
  description = "Name of the pod"
  type        = string
}

variable "gpu_type" {
  description = "GPU type for the pod"
  type        = string
  default     = "NVIDIA GeForce RTX 3070"
}

variable "image" {
  description = "Docker image to use for the pod"
  type        = string
}

variable "network_volume_id" {
  description = "ID of the network volume to mount"
  type        = string
}

variable "datacenter" {
  description = "RunPod datacenter ID"
  type        = string
  default     = "EU-RO-1"
}

variable "ssh_public_key" {
  description = "SSH public key for access to the pod"
  type        = string
}

variable "container_disk_size" {
  description = "Container disk size in GB"
  type        = number
  default     = 20
}

variable "ports" {
  description = "Ports to expose"
  type        = list(string)
  default     = ["22/tcp"]
}

variable "env" {
  description = "Variables d'environnement supplémentaires"
  type        = map(string)
  default     = {}
}
