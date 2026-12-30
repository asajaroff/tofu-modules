# Encrypting the data volume (LUKS2, passphrase at each boot)

The module creates a raw, unformatted volume and attaches it with `automount = false`.
Encryption is done by hand on the server with LUKS2. The passphrase is typed after each
boot, so there is no key on disk and no `crypttab` or `fstab` entry (a `crypttab` entry
without a key would stop boot waiting for a passphrase on the Hetzner console).

`cryptsetup` is installed by cloud-init at first boot. On a server created before that
was added, install it once: `sudo apt install -y cryptsetup`.

## What this protects

- A volume that is detached, copied or decommissioned by Hetzner.
- A locked volume after a reboot, until someone types the passphrase.

It does **not** protect against someone on the server while it is unlocked, or against
Hetzner reading the VM's memory. Hetzner volumes have no snapshots or automatic backups,
so keep your own (encrypted) backups.

## One-time setup

Get the device path from the module output and open a shell on the server:

```bash
tofu output data_volume_device   # /dev/disk/by-id/scsi-0HC_Volume_<id>
ssh <admin_user>@"$(tofu output -raw ipv4)"
```

On the server:

```bash
DEV=/dev/disk/by-id/scsi-0HC_Volume_<id>

# Format (destroys the contents; the volume is empty at this point). Prompts for the
# passphrase twice.
sudo cryptsetup luksFormat --type luks2 --verify-passphrase "$DEV"

# Open, create the filesystem and mount it
sudo cryptsetup open "$DEV" data
sudo mkfs.ext4 -L data /dev/mapper/data
sudo mkdir -p /data
sudo mount -o nosuid,nodev /dev/mapper/data /data
df -h /data

# Back up the LUKS header, then copy it OFF the server and delete the local copy
sudo cryptsetup luksHeaderBackup "$DEV" --header-backup-file /tmp/data.luks-header
```

Store the passphrase and the header backup somewhere other than this server, for example
in Bitwarden. If both the passphrase and the header are lost, the data cannot be
recovered.

## After every reboot

The volume stays locked until you unlock it:

```bash
DEV=/dev/disk/by-id/scsi-0HC_Volume_<id>
sudo cryptsetup open "$DEV" data
sudo mount -o nosuid,nodev /dev/mapper/data /data
```

To lock it again:

```bash
sudo umount /data
sudo cryptsetup close data
```

## Checks

```bash
sudo cryptsetup status data
sudo cryptsetup luksDump "$DEV"
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
```

## Changing the passphrase

```bash
sudo cryptsetup luksChangeKey "$DEV"
```

## Growing the volume

1. Raise `volume_size` in `terraform.tfvars` and apply. A volume can grow but never
   shrink, and a smaller value forces a replacement (data loss).
2. On the server, with the volume unlocked:

```bash
sudo cryptsetup resize data
sudo resize2fs /dev/mapper/data
```

## Restoring the header

If the LUKS header is damaged:

```bash
sudo cryptsetup luksHeaderRestore "$DEV" --header-backup-file data.luks-header
```

## Notes

- The volume has `delete_protection` from the module variable of the same name and
  `ignore_changes = [format]`. Turn protection off and apply before destroying it.
- Do not add `format` to the `hcloud_volume` resource: Hetzner would format it as plain
  ext4 and a replacement would destroy the encrypted data.
- The device ID in `DEV` changes whenever the volume is recreated.
