#cloud-config
package_update: true
package_upgrade: true

users:
  - name: ${admin_user}
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    groups: users, admin
    shell: /bin/bash
    lock_passwd: true
%{ if github_user != null ~}
    ssh_import_id:
      - gh:${github_user}
%{ endif ~}
    ssh_authorized_keys:
%{ for key in ssh_authorized_keys ~}
      - ${key}
%{ endfor ~}

packages:
  # editor
  - vim
  - neovim
  - tmux
  - jq
  # network utilities
  - iproute2
  - iputils-ping
  - traceroute
  - mtr-tiny
  - tcpdump
  - nmap
  - netcat-openbsd
  - curl
  - wget
  - iperf3
  - ethtool
  - net-tools
  # dns utilities
  - bind9-dnsutils
  - bind9-host
  - ldnsutils
  - whois
  # security
  - cryptsetup
  - fail2ban
  - python3-systemd
  - unattended-upgrades

write_files:
  # Named 00- so it wins over 50-cloud-init.conf (sshd uses the first value it reads)
  - path: /etc/ssh/sshd_config.d/00-hardening.conf
    permissions: "0644"
    content: |
      PermitRootLogin no
      PasswordAuthentication no
      KbdInteractiveAuthentication no
      PubkeyAuthentication yes
      AllowUsers ${admin_user}
      MaxAuthTries 3
      LoginGraceTime 30
      X11Forwarding no
      AllowAgentForwarding yes
      AllowTcpForwarding yes
  - path: /etc/fail2ban/jail.d/sshd.local
    permissions: "0644"
    content: |
      [DEFAULT]
      backend = systemd
      bantime = 1h
      findtime = 10m
      maxretry = 3

      [sshd]
      enabled = true
  - path: /etc/motd
    permissions: "0644"
    content: |
       ${name} | Debian 13 | ${location} (Hetzner, managed by OpenTofu)
       Changes made by hand here will drift from the OpenTofu configuration.

       Data volume: /data (LUKS, passphrase unlock after each boot, see docs/volume-encryption.md)
       Delete and rebuild protection: ${protection}.
       Authorized use only. Activity may be logged.

  - path: /etc/apt/apt.conf.d/20auto-upgrades
    permissions: "0644"
    content: |
      APT::Periodic::Update-Package-Lists "1";
      APT::Periodic::Unattended-Upgrade "1";

runcmd:
  - sshd -t && systemctl restart ssh
  - systemctl enable --now fail2ban
  - systemctl enable --now unattended-upgrades
  # qemu-guest-agent ships in the Hetzner image (root, all RPCs enabled); not needed here
  - DEBIAN_FRONTEND=noninteractive apt-get purge -y qemu-guest-agent

final_message: "Cloud init finished"
