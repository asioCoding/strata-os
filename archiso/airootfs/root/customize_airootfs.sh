#!/usr/bin/env bash
set -euo pipefail

# Generate UTF-8 locale
sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen

# Configure live user account (user / live)
if ! id -u user >/dev/null 2>&1; then
  useradd -m -G wheel,audio,video,optical,storage,input -s /usr/bin/zsh user
fi
echo "user:live" | chpasswd
echo "root:strataos" | chpasswd

# Ensure sudo group works for wheel on installed system
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers

# Set executable flags
chmod 755 /usr/local/bin/osctl
chmod 440 /etc/sudoers.d/live

# Ensure /etc/skel ownership is copied cleanly
chown -R user:user /home/user

# Enable core systemd services
systemctl enable NetworkManager.service
systemctl enable earlyoom.service
systemctl enable ufw.service
systemctl enable strataos-ufw-init.service
systemctl enable systemd-timesyncd.service
systemctl enable bluetooth.service || true

# Enable wheel-friendly user directories & initial theme generation
su - user -c 'xdg-user-dirs-update' || true
su - user -c '/usr/local/bin/osctl theme apply obsidian --no-reload' || true

# Configure pacman parallel downloads inside installed rootfs
sed -i 's/^#ParallelDownloads = 5/ParallelDownloads = 8/' /etc/pacman.conf
