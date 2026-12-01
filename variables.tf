variable "project_id" {
  description = "Your Google Cloud project ID"
  type        = string
}

variable "region" {
  description = "Region (us-central1, us-east1 and us-west1 are Always Free eligible for e2-micro)"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  type    = string
  default = "us-central1-a"
}

variable "vm_name" {
  type    = string
  default = "learn-vm"
}

variable "machine_type" {
  description = "e2-micro is the smallest and cheapest option"
  type        = string
  default     = "e2-micro"
}
