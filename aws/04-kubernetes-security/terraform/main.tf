terraform {
  required_version = ">= 1.17.0"

  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "0.13.0"
    }
  }
}

provider "kind" {}

resource "kind_cluster" "secureops" {
  name       = "secureops-lab"
  node_image = "kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5"

  lifecycle {
    ignore_changes = [node_image]
  }
}
