# No `provider "aws" {}` block here on purpose: a module with its own local
# provider configuration cannot be called with count/for_each/depends_on by
# its caller (a hard Terraform restriction). Provider configuration is the
# calling module's responsibility — it already generates one via root.hcl.
terraform {
  required_version = ">= 1.12"

  # Provider sources are fully qualified against registry.opentofu.org rather
  # than the bare `hashicorp/<name>` shorthand, which resolves against whatever
  # the default registry happens to be. These addresses match what
  # .terraform.lock.hcl already records.
  required_providers {
    aws = {
      source  = "registry.opentofu.org/hashicorp/aws"
      version = "~> 5.0"
    }
    cloudinit = {
      source  = "registry.opentofu.org/hashicorp/cloudinit"
      version = "~> 2.3"
    }
  }
}
