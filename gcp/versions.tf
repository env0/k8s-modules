terraform {
  required_version = ">= 1.0.0"

  required_providers {
    google     = "< 9.0.0"
    kubernetes = "< 4.0.0"
    helm       = ">= 3.0.0, < 4.0.0"
  }
}
