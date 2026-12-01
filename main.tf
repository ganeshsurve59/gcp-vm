terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }

  # State is stored in a Cloud Storage bucket so GitHub Actions remembers
  # what it created. The bucket name is passed in during `terraform init`.
  backend "gcs" {
    prefix = "vm-demo"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_instance" "vm" {
  name         = var.vm_name
  machine_type = var.machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"

    # Gives the VM a temporary public IP so you can SSH into it.
    access_config {}
  }

  labels = {
    purpose = "learning"
  }
}
