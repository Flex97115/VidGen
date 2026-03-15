variable "runpod_api_key" {
  description = "RunPod API key"
  type        = string
  sensitive   = true
}

variable "name" {
  description = "Name of the network volume"
  type        = string
}

variable "size" {
  description = "Size of the network volume in GB"
  type        = number
  default     = 40
}

variable "datacenter" {
  description = "RunPod datacenter ID"
  type        = string
  default     = "EU-RO-1"
}
