output "ipv4" {
  description = "Public IPv4 address of the server"
  value       = hcloud_server.this.ipv4_address
}

output "ipv6" {
  description = "Public IPv6 address of the server"
  value       = hcloud_server.this.ipv6_address
}

output "ssh" {
  description = "SSH command to reach the server"
  value       = "ssh ${var.admin_user}@${hcloud_server.this.ipv4_address}"
}

output "data_volume_device" {
  description = "Stable device path of the data volume on the server, used to set up LUKS (docs/volume-encryption.md)"
  value       = "/dev/disk/by-id/scsi-0HC_Volume_${hcloud_volume.data.id}"
}

output "name" {
  description = "Name of the server"
  value       = hcloud_server.this.name
}

output "server_id" {
  description = "ID of the Hetzner server"
  value       = hcloud_server.this.id
}

output "volume_id" {
  description = "ID of the data volume"
  value       = hcloud_volume.data.id
}

output "firewall_id" {
  description = "ID of the firewall attached to the server (created or existing), or null when enable_firewall is false"
  value       = local.firewall_id
}
