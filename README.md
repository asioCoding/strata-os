# StrataOS

An ultra-lightweight, modular Arch-based Linux distribution engineered for fast boot, low idle memory footprint (< 550 MB), native Btrfs snapshots, and single-file desktop theming. Made by asioCoding and Copilot for fixes.

## Highlights

- **Base & Kernel**: Custom `archiso` profile derived from `releng`, running `linux-zen` with `zram-generator` (zstd), `earlyoom`, and tuned `sysctl.d` VM/network parameters.
- **Filesystem & Security**: Native Btrfs subvolume layout (`@`, `@home`, `@log`, `@pkg`, `@.snapshots`) with `snapper` and pre-configured `ufw` firewall rules enabled via systemd.
- **Wayland Desktop**: Hyprland with VM/bare-metal software-rendering fallbacks, Waybar, SwayNC, Fuzzel, Swaylock-effects, Swww, Kitty + Starship + Zsh, Thunar (archive + thumbnail plugins), and custom Plymouth splash.
- **Centralized Theming**: Every desktop component reads variables generated from `~/.config/os-theme/theme.toml` via `osctl theme apply`. Zero hardcoded hex colors across individual config files.
- **Graphical Installer**: Pre-configured Calamares installer supporting Btrfs (with automatic subvolumes) or ext4 on UEFI and BIOS systems.
- **Automated CI/CD**: GitHub Actions builds the ISO inside a privileged `archlinux:latest` container, caches Pacman packages, runs a headless QEMU smoke test, generates `SHA256SUMS`, and publishes tagged GitHub Releases.

## Live Session Credentials

| Setting | Value |
| --- | --- |
| Username | `user` |
| Password | `live` |
| Sudo | Passwordless (live ISO only; removed on install) |
| Desktop | Hyprland (auto-launched on TTY1) |

## Repository Layout

```text
.github/workflows/build-iso.yml   CI/CD build, cache, QEMU smoke test & release
scripts/build.sh                  Local ISO build helper
scripts/test-qemu.sh              Local QEMU UEFI boot tester
archiso/
  profiledef.sh                   archiso image metadata & permissions
  pacman.conf                     Package repositories & parallel downloads
  packages.x86_64                 Distribution package manifest
  mkinitcpio.conf                 Live initramfs hooks (btrfs, zstd, plymouth)
  efiboot/                        systemd-boot UEFI menu entries
  syslinux/                       BIOS menu entries
  airootfs/
    etc/systemd/zram-generator.conf
    etc/default/earlyoom
    etc/sysctl.d/99-strataos.conf
    etc/snapper/configs/root
    etc/ufw/ufw.conf
    etc/plymouth/plymouthd.conf
    etc/calamares/                Full graphical installer config
    etc/skel/.config/             Modular Wayland dotfiles & theme.toml
    root/customize_airootfs.sh    Image customization & systemd enablement
    usr/local/bin/osctl           System management & theming CLI
docs/                             GitHub Pages interactive web portal
```

## Building Locally

Requires an Arch Linux host (or container) with `archiso` installed:

```bash
git clone https://github.com/strata-os/strataos.git
cd strataos
sudo ./scripts/build.sh
```

Artifacts are written to `./out/`:
- `strataos-YYYY.MM.DD-x86_64.iso`
- `SHA256SUMS`

## Testing in QEMU

```bash
./scripts/test-qemu.sh out/strataos-*.iso
```

## Using `osctl`

```bash
osctl doctor              # Health check: kernel, zram, earlyoom, Btrfs, UFW, Wayland
osctl update              # Sync packages with snapper snapshot check
osctl theme list          # Show installed TOML color palettes
osctl theme apply moss    # Regenerate configs, swap wallpaper, and hot-reload
osctl customize           # Interactive TUI (gum/fzf) for gaps, blur, bar, apps
osctl reload              # Hot-reload Hyprland, Waybar, SwayNC, and swww
osctl clean               # Prune pacman cache, orphan packages, and old journals
```

## Keybindings (Hyprland)

| Shortcut | Action |
| --- | --- |
| `Super + Return` | Open Kitty terminal |
| `Super + Space` | Open Fuzzel application launcher |
| `Super + E` | Open Thunar file manager |
| `Super + Q` | Close active window |
| `Super + L` | Lock screen (Swaylock-effects) |
| `Super + Shift + R` | Hot-reload desktop (`osctl reload`) |
| `Super + Shift + T` | Open customization TUI (`osctl customize`) |
| `Super + N` | Toggle SwayNC notification center |
| `Print` | Region screenshot to clipboard (`grim` + `slurp`) |

## License

MIT — see `LICENSE`.
