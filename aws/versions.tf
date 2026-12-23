terraform {
  required_version = ">= 1.8"

  required_providers {
    aws        = ">= 6.59.0, < 7.0.0"
    helm       = ">= 3.0.0, < 4.0.0"
    kubernetes = "< 4.0.0"
  }
}
