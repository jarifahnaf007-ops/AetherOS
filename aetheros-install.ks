# AetherOS Automated Installation Kickstart / Unattended Profile
# OS Name: AetherOS (Arch + Hyprland + Material You UI)
# Target: Legacy BIOS & UEFI Compatible Hybrid Installation

# System language and keyboard
lang en_US.UTF-8
keyboard us
timezone Europe/London --utc

# Network configuration
network --bootproto=dhcp --device=link --activate --hostname=aetheros

# Authentication & Default User Setup
rootpw --lock
user --name=aether --groups=wheel,video,audio,input,storage --shell=/bin/bash --password=aether

# Disk partitioning (Automatic BIOS + UEFI hybrid detection)
zerombr
clearpart --all --initlabel
autopart --type=plain

# Bootloader configuration (Supports both Legacy BIOS i386-pc and UEFI x86_64-efi)
bootloader --location=mbr --boot-drive=sda --append="quiet splash loglevel=3 rd.udev.log_level=3"

# Core & Desktop Packages
%packages
base
linux
linux-firmware
hyprland
waybar
swaync
rofi-wayland
swww
hyprlock
matugen
hyprgui
nwg-displays
nwg-look
qt6ct
shelly
zram-generator
thermald
grub
efibootmgr
syslinux
ttf-inter
papirus-icon-theme
kitty
thunar
pipewire
pipewire-pulse
wireplumber
networkmanager
%end

# Post-installation system configuration
%post --log=/root/aetheros-post.log
# Enable essential system services
systemctl enable NetworkManager.service
systemctl enable thermald.service

# Configure Zram compressed swap (50% of physical RAM with zstd)
cat << 'EOF' > /etc/systemd/zram-generator.conf
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
fs-type = swap
EOF

# Configure custom AetherOS GRUB bootloader theme
sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="AetherOS"/' /etc/default/grub
sed -i 's|^#GRUB_THEME=.*|GRUB_THEME="/boot/grub/themes/aetheros/theme.txt"|' /etc/default/grub
grub-mkconfig -o /boot/grub/grub.cfg

# Grant wheel group sudo access
echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/wheel
%end

reboot
