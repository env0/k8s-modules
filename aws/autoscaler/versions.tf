terraform {
  required_version = ">= 1.8"

  required_providers {
    aws        = ">= 5.40.0"
    helm       = ">= 3.0.0"
    kubernetes = ">= 2.29.0"
  }
}
