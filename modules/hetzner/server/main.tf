resource "hcloud_firewall" "ssh" {
  name = "${var.name}-ssh"

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = var.allow_ssh_ips
  }

  rule {
    direction  = "in"
    protocol   = "icmp"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
}

resource "hcloud_server" "this" {
  name  = var.name
  image = "debian-13"
  # Server types and per-location availability (the cx line can be out of stock):
  #   https://docs.hetzner.com/cloud/servers/overview/
  #   https://docs.hetzner.cloud/reference/cloud#server-types  (API: GET /v1/server_types)
  #   CLI: hcloud server-type list
  server_type = var.server_type
  location    = var.location
  backups     = false

  # Hetzner requires both protections to have the same value
  delete_protection  = var.delete_protection
  rebuild_protection = var.delete_protection

  firewall_ids = [hcloud_firewall.ssh.id]
  user_data = templatefile("${path.module}/templates/user_data.yaml.tpl", {
    name                = var.name
    location            = var.location
    protection          = var.delete_protection ? "on" : "off"
    admin_user          = var.admin_user
    github_user         = var.github_user
    ssh_authorized_keys = var.ssh_authorized_keys
  })

  labels = merge(var.tags, {
    managed_by = "opentofu"
  })

  lifecycle {
    # cloud-init only runs at first boot and user_data forces replacement.
    # Rebuild deliberately with: tofu apply -replace=hcloud_server.this
    ignore_changes = [user_data]
  }
}

# Raw (unformatted) data volume. Encrypt it with LUKS on the server before use,
# see docs/volume-encryption.md. Sizes are in GB; a volume can grow but never shrink.
resource "hcloud_volume" "data" {
  name              = "${var.name}-data"
  size              = var.volume_size
  location          = hcloud_server.this.location
  delete_protection = var.delete_protection

  lifecycle {
    # Once LUKS-formatted, never let a later `format` edit force a replacement.
    ignore_changes = [format]
  }
}

resource "hcloud_volume_attachment" "data" {
  volume_id = hcloud_volume.data.id
  server_id = hcloud_server.this.id
  automount = false
}
