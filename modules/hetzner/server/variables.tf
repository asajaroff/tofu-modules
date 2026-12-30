variable "HCLOUD_TOKEN" {
  type        = string
  sensitive   = true
  description = "API token for deployment of Hetzner Cloud resources"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Extra labels for the server, merged with managed_by = opentofu"
}

variable "name" {
  type        = string
  default     = "tests-iac"
  description = "Server name and hostname. Also prefixes the firewall and volume names"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.name))
    error_message = "name must be a valid hostname label: lowercase letters, digits and hyphens, 1-63 chars, not starting or ending with a hyphen."
  }
}

variable "location" {
  type        = string
  default     = "hel1"
  description = "Hetzner location of the server and its volume (fsn1, nbg1, hel1, ...)"

  validation {
    condition     = can(regex("^[a-z]{3}[0-9]{0,2}$", var.location))
    error_message = "location must be a Hetzner location name such as fsn1, nbg1, hel1, ash, hil or sin."
  }
}

variable "server_type" {
  type        = string
  default     = "cpx02"
  description = "Hetzner server type. Check availability per location before changing it"

  validation {
    condition     = can(regex("^[a-z]+[0-9]+[a-z]*$", var.server_type))
    error_message = "server_type must look like a Hetzner server type, e.g. cpx02, cx23 or cax11. Run `hcloud server-type list`."
  }
}

variable "volume_size" {
  type        = number
  default     = 200
  description = "Size of the data volume in GB. It can grow but never shrink"

  validation {
    condition     = var.volume_size >= 10 && var.volume_size <= 10240
    error_message = "volume_size must be between 10 and 10240 GB."
  }
}

variable "enable_firewall" {
  type        = bool
  default     = true
  description = "Attach a Hetzner firewall to the server. When true the module creates one, or uses existing_firewall_name. When false the server has no network firewall"
}

variable "existing_firewall_name" {
  type        = string
  default     = null
  description = "Name of an existing Hetzner firewall to attach instead of creating one. allow_ssh_ips is ignored when set. Ignored when enable_firewall is false"
}

variable "allow_ssh_ips" {
  type        = list(string)
  default     = []
  description = "CIDRs allowed to reach SSH (22/tcp), e.g. [\"203.0.113.10/32\"]. Required (at least one) when the module creates the firewall; unused otherwise"

  validation {
    condition     = alltrue([for cidr in var.allow_ssh_ips : can(cidrhost(cidr, 0))])
    error_message = "Every allow_ssh_ips entry must be a valid IPv4 or IPv6 CIDR, e.g. 203.0.113.10/32."
  }
}

variable "delete_protection" {
  type        = bool
  default     = true
  description = "Enable Hetzner delete and rebuild protection on the server and volume (the API requires both to match). Must be set back to false before a destroy or replacement."
}

variable "admin_user" {
  type        = string
  description = "Login user created by cloud-init (passwordless sudo, key-only SSH). Also the only user allowed by sshd (AllowUsers)"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.admin_user)) && var.admin_user != "root"
    error_message = "admin_user must be a valid, non-root Linux username (lowercase letters, digits, - and _)."
  }
}

variable "ssh_authorized_keys" {
  type        = list(string)
  description = "SSH public keys authorized for admin_user, e.g. [\"ssh-ed25519 AAAA... user@host\"]"

  validation {
    condition     = length(var.ssh_authorized_keys) > 0
    error_message = "ssh_authorized_keys must contain at least one public key, otherwise the server is unreachable."
  }
}

variable "github_user" {
  type        = string
  default     = null
  description = "Optional GitHub username whose public keys are also imported for admin_user (cloud-init ssh_import_id)"
}
