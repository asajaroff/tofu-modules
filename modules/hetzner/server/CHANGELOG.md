# Changelog

All notable changes to the Hetzner server module will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial module: hardened Debian 13 `hcloud_server` configured with cloud-init, SSH-only `hcloud_firewall`, and a raw `hcloud_volume` (LUKS setup documented in `docs/volume-encryption.md`)
- `admin_user`, `ssh_authorized_keys` and `github_user` inputs for the cloud-init login user, replacing values previously hardcoded in the template
- `enable_firewall` and `existing_firewall_name` inputs: create the SSH firewall (default), attach an existing one by name, or use none; `allow_ssh_ips` is now only required when the module creates the firewall
- `name`, `server_id`, `volume_id` and `firewall_id` outputs
- Validation for `name`, `location`, `server_type`, `allow_ssh_ips` (valid, non-empty CIDRs), `admin_user` and `ssh_authorized_keys`
- `release` Makefile target (tags `hetzner/server/vX.Y.Z`) and `.opentofu-version`

### Changed
- The `ssh` output now uses `admin_user` instead of a hardcoded user
- Removed the private-repository path from the MOTD
