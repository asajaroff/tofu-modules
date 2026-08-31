terraform {
  required_version = ">= 1.12"

  # Provider sources are fully qualified against registry.opentofu.org rather
  # than the bare `hashicorp/<name>` shorthand, which resolves against whatever
  # the default registry happens to be.
  required_providers {
    aws = {
      source  = "registry.opentofu.org/hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}
