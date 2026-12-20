project-name
Minimal Arch-based Linux ISO with Hyprland, built automatically in GitHub Actions.
What's inside:
• Hyprland, Waybar, Fuzzel, Kitty, Thunar
• linux-zen kernel with zram and Btrfs
• Calamares installer
• Automated ISO builds + SHA256SUMS on push
Getting started:
Grab the latest .iso from Releases and verify it:
sha256sum -c SHA256SUMS
Write to USB:
sudo dd bs=4M if=project-name.iso of=/dev/sdX status=progress oflag=sync
Live credentials:
user / live (sudo enabled)
MIT License
