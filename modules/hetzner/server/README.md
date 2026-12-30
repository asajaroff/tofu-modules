# Hetzner server

Creates one Debian 13 server on Hetzner Cloud, locked down for SSH, with an extra data disk.

## What it creates

| Resource | What it does |
|----------|--------------|
| Server | Debian 13. On first boot it creates your user and installs basic tools, fail2ban and automatic security updates. |
| Firewall | Optional. By default it allows SSH only from `allow_ssh_ips`, plus ping, and blocks everything else. You can attach one that already exists, or turn it off. |
| Data volume | An empty disk (default 200 GB). Encrypt it yourself, see [volume encryption](./docs/volume-encryption.md). |

## How it works

- **Login:** only `admin_user` can log in, with SSH keys only. No root, no passwords.
- **Setup:** the first-boot setup is a cloud-init file ([template](./templates/user_data.yaml.tpl)). It runs once. Changing it later does not touch a running server.
- **Firewall:** three modes.
  - Default: the module creates `<name>-ssh` from `allow_ssh_ips`.
  - `existing_firewall_name = "my-fw"`: attach that firewall instead (`allow_ssh_ips` is ignored).
  - `enable_firewall = false`: no Hetzner firewall at all. Only do this if the server is not reachable from the internet or you add a host firewall.
- **Protection:** `delete_protection` (default `true`) stops the server and volume from being deleted or rebuilt. Set it to `false` and apply before a destroy or rebuild.
- **Rebuild:** to start over with a fresh server, run `tofu apply -replace=hcloud_server.this`.

## Usage

```hcl
module "server" {
  source = "git::https://github.com/asajaroff/tofu-modules.git//modules/hetzner/server?ref=hetzner/server/v1.0.0"

  HCLOUD_TOKEN        = var.hcloud_token
  name                = "my-server"
  allow_ssh_ips       = ["203.0.113.10/32"]
  admin_user          = "admin"
  ssh_authorized_keys = ["ssh-ed25519 AAAA... user@example.com"]
}
```

Or run it directly from this folder:

```bash
cp terraform.tfvars.example terraform.tfvars   # then edit it
export TF_VAR_HCLOUD_TOKEN="..."               # your Hetzner API token

tofu init
tofu plan -out=tfplan
tofu apply tfplan
tofu output ssh                                # how to connect
```

`make help` lists the shortcuts. Releases are tagged `hetzner/server/vX.Y.Z` with `make release VERSION=X.Y.Z`.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.1 |
| <a name="requirement_hcloud"></a> [hcloud](#requirement\_hcloud) | ~> 1.49 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_hcloud"></a> [hcloud](#provider\_hcloud) | ~> 1.49 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [hcloud_firewall.ssh](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/firewall) | resource |
| [hcloud_server.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/server) | resource |
| [hcloud_volume.data](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/volume) | resource |
| [hcloud_volume_attachment.data](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/volume_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_HCLOUD_TOKEN"></a> [HCLOUD\_TOKEN](#input\_HCLOUD\_TOKEN) | API token for deployment of Hetzner Cloud resources | `string` | n/a | yes |
| <a name="input_admin_user"></a> [admin\_user](#input\_admin\_user) | Login user created by cloud-init (passwordless sudo, key-only SSH). Also the only user allowed by sshd (AllowUsers) | `string` | n/a | yes |
| <a name="input_allow_ssh_ips"></a> [allow\_ssh\_ips](#input\_allow\_ssh\_ips) | CIDRs allowed to reach SSH (22/tcp), e.g. ["203.0.113.10/32"]. Required (at least one) when the module creates the firewall; unused otherwise | `list(string)` | `[]` | no |
| <a name="input_delete_protection"></a> [delete\_protection](#input\_delete\_protection) | Enable Hetzner delete and rebuild protection on the server and volume (the API requires both to match). Must be set back to false before a destroy or replacement. | `bool` | `true` | no |
| <a name="input_enable_firewall"></a> [enable\_firewall](#input\_enable\_firewall) | Attach a Hetzner firewall to the server. When true the module creates one, or uses existing\_firewall\_name. When false the server has no network firewall | `bool` | `true` | no |
| <a name="input_existing_firewall_name"></a> [existing\_firewall\_name](#input\_existing\_firewall\_name) | Name of an existing Hetzner firewall to attach instead of creating one. allow\_ssh\_ips is ignored when set. Ignored when enable\_firewall is false | `string` | `null` | no |
| <a name="input_github_user"></a> [github\_user](#input\_github\_user) | Optional GitHub username whose public keys are also imported for admin\_user (cloud-init ssh\_import\_id) | `string` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | Hetzner location of the server and its volume (fsn1, nbg1, hel1, ...) | `string` | `"hel1"` | no |
| <a name="input_name"></a> [name](#input\_name) | Server name and hostname. Also prefixes the firewall and volume names | `string` | `"tests-iac"` | no |
| <a name="input_server_type"></a> [server\_type](#input\_server\_type) | Hetzner server type. Check availability per location before changing it | `string` | `"cpx02"` | no |
| <a name="input_ssh_authorized_keys"></a> [ssh\_authorized\_keys](#input\_ssh\_authorized\_keys) | SSH public keys authorized for admin\_user, e.g. ["ssh-ed25519 AAAA... user@host"] | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Extra labels for the server, merged with managed\_by = opentofu | `map(string)` | `{}` | no |
| <a name="input_volume_size"></a> [volume\_size](#input\_volume\_size) | Size of the data volume in GB. It can grow but never shrink | `number` | `200` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_data_volume_device"></a> [data\_volume\_device](#output\_data\_volume\_device) | Stable device path of the data volume on the server, used to set up LUKS (docs/volume-encryption.md) |
| <a name="output_firewall_id"></a> [firewall\_id](#output\_firewall\_id) | ID of the firewall attached to the server (created or existing), or null when enable\_firewall is false |
| <a name="output_ipv4"></a> [ipv4](#output\_ipv4) | Public IPv4 address of the server |
| <a name="output_ipv6"></a> [ipv6](#output\_ipv6) | Public IPv6 address of the server |
| <a name="output_name"></a> [name](#output\_name) | Name of the server |
| <a name="output_server_id"></a> [server\_id](#output\_server\_id) | ID of the Hetzner server |
| <a name="output_ssh"></a> [ssh](#output\_ssh) | SSH command to reach the server |
| <a name="output_volume_id"></a> [volume\_id](#output\_volume\_id) | ID of the data volume |
<!-- END_TF_DOCS -->
