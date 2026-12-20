#!/usr/bin/env bash
set -euo pipefail

# Ensure clean empty fstab on live ISO so systemd never waits on missing partitions
: > /etc/fstab

# Set root password to 'live' (unlocks root for emergency/recovery console)
echo "root:live" | chpasswd

# Create live user 'user' with password 'live' and required groups
if ! id -u user >/dev/null 2>&1; then
  useradd -m -G wheel,audio,video,storage,optical,input -s /bin/zsh user
fi
echo "user:live" | chpasswd

# Ensure home directory permissions and executable permissions on osctl
chown -R user:user /home/user
chmod +x /usr/local/bin/osctl

# Enable essential system services (ignore if optional service is absent)
systemctl enable NetworkManager.service
systemctl enable ufw.service || true
systemctl enable strataos-ufw-init.service || true
systemctl enable bluetooth.service || true
systemctl enable sddm.service || true

# Set default graphical target
systemctl set-default graphical.target
