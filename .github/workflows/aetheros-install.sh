#!/usr/bin/env bash
# AetherOS Arch post-install setup
# Run this from an installed Arch/AetherOS system as root.
# This script does NOT partition or format disks.

set -Eeuo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Please run this script as root: sudo bash aetheros-install.sh"
  exit 1
fi

echo "AetherOS setup — Arch Linux"
echo "This configures the desktop and services. It will NOT erase or repartition disks."
read -r -p "Continue? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || exit 0

if ! command -v pacman >/dev/null 2>&1; then
  echo "Error: pacman was not found. This script is for Arch Linux."
  exit 1
fi

echo "Updating package databases and installing AetherOS components..."
pacman -Syu --needed --noconfirm \
  hyprland hyprlock waybar swaync rofi-wayland swww foot thunar \
  inter-font papirus-icon-theme gtk4 python-gobject python-pillow \
  zram-generator thermald grub efibootmgr syslinux networkmanager \
  pipewire pipewire-pulse wireplumber polkit-gnome sudo

# Install optional packages when they are available in enabled repositories.
# AUR-only components are deliberately not installed by this root script.
optional_packages=(matugen nwg-displays nwg-look qt6ct)
for package in "${optional_packages[@]}"; do
  if pacman -Si "$package" >/dev/null 2>&1; then
    pacman -S --needed --noconfirm "$package"
  else
    echo "Optional package '$package' is not in your enabled pacman repositories; skipping."
  fi
done

echo "Enabling core services..."
systemctl enable NetworkManager.service
systemctl enable thermald.service
systemctl enable zramswap.service 2>/dev/null || true

install -d -m 0755 /etc/systemd
cat > /etc/systemd/zram-generator.conf <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
fs-type = swap
EOF

# Configure GRUB branding without assuming a particular boot mode or disk.
if [[ -f /etc/default/grub ]]; then
  if grep -q '^GRUB_DISTRIBUTOR=' /etc/default/grub; then
    sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="AetherOS"/' /etc/default/grub
  else
    printf '\nGRUB_DISTRIBUTOR="AetherOS"\n' >> /etc/default/grub
  fi

  theme_file="/boot/grub/themes/aetheros/theme.txt"
  if [[ -f "$theme_file" ]]; then
    if grep -q '^GRUB_THEME=' /etc/default/grub; then
      sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$theme_file\"|" /etc/default/grub
    else
      printf 'GRUB_THEME="%s"\n' "$theme_file" >> /etc/default/grub
    fi
    grub-mkconfig -o /boot/grub/grub.cfg
  else
    echo "AetherOS GRUB theme not found at $theme_file; keeping GRUB branding only."
  fi
fi

# Create the default AetherOS account interactively if it does not exist.
if ! id aether >/dev/null 2>&1; then
  echo "Creating the 'aether' user. You will be asked to set a password."
  useradd --create-home --groups wheel,video,audio,input,storage --shell /bin/bash aether
  passwd aether
else
  usermod -aG wheel,video,audio,input,storage aether
fi

# Allow wheel users to use sudo, using a dedicated sudoers drop-in.
install -d -m 0750 /etc/sudoers.d
printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/10-wheel
chmod 0440 /etc/sudoers.d/10-wheel
visudo -cf /etc/sudoers.d/10-wheel

# Copy the ISO's prepared Material You desktop defaults for the aether account
# without overwriting any existing user customizations.
if [[ -d /etc/skel/.config ]]; then
  install -d -o aether -g aether /home/aether/.config
  cp -rn /etc/skel/.config/. /home/aether/.config/ 2>/dev/null || true
  chown -R aether:aether /home/aether/.config
fi

echo
echo "AetherOS setup finished."
echo "Reboot when ready. Your existing partitions and bootloader installation were not altered."
echo "If this is a fresh installation, install/configure GRUB for your actual BIOS/UEFI mode separately."
