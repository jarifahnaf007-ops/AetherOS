#!/usr/bin/env bash
# AetherOS Arch post-install setup. This is NOT a disk installer.
# Run after installing Arch with archinstall, as root.
set -Eeuo pipefail

if (( EUID != 0 )); then
  echo "Run as root: sudo bash aetheros-install.sh"
  exit 1
fi
command -v pacman >/dev/null || { echo "This script requires Arch Linux/pacman."; exit 1; }

echo "AetherOS setup for an existing Arch installation."
echo "This script does not partition, format, or erase any disk."
read -r -p "Continue? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || exit 0

pacman -Syu --needed --noconfirm \
  hyprland hyprlock waybar swaync rofi-wayland swww kitty thunar \
  inter-font papirus-icon-theme nwg-displays nwg-look qt6ct \
  zram-generator thermald networkmanager pipewire pipewire-pulse \
  wireplumber polkit-gnome sudo git matugen

# matugen, hyprgui and shelly may be AUR packages; do not pretend pacman
# can install them. Offer clear manual next steps rather than unsafe root AUR builds.
echo
echo "AUR components (install only after reviewing their current PKGBUILDs):"
echo "  hyprgui-bin, shelly"
echo "This script intentionally does not run makepkg as root."

systemctl enable NetworkManager.service
systemctl enable thermald.service

install -d -m 0755 /etc/systemd
cat > /etc/systemd/zram-generator.conf <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
fs-type = swap
EOF
systemctl daemon-reload

# Install desktop defaults without overwriting existing user configuration.
if ! id aether >/dev/null 2>&1; then
  useradd --create-home --groups wheel,video,audio,input,storage --shell /bin/bash aether
  passwd aether
else
  usermod -aG wheel,video,audio,input,storage aether
fi

install -d -m 0750 /etc/sudoers.d
printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/10-wheel
chmod 0440 /etc/sudoers.d/10-wheel
visudo -cf /etc/sudoers.d/10-wheel

install -d -o aether -g aether /home/aether/.config
if [[ -d /etc/skel/.config ]]; then
  cp -rn /etc/skel/.config/. /home/aether/.config/ || true
fi
if [[ -f /etc/skel/.bash_profile && ! -e /home/aether/.bash_profile ]]; then
  install -o aether -g aether -m 0644 /etc/skel/.bash_profile /home/aether/.bash_profile
fi
chown -R aether:aether /home/aether/.config

echo
echo "AetherOS desktop packages and defaults are installed."
echo "Log in as aether and run: Hyprland"
echo "No disk layout or bootloader was changed."
