# AetherOS v0.2.0 starter files

## Important: Arch Linux does not use Kickstart
The old `.ks` file is Fedora/Anaconda Kickstart syntax. Arch Linux has no native Kickstart installer.
For Arch, this bundle provides:
- `.github/workflows/build.yml`: GitHub Actions + Archiso ISO builder.
- `archinstall/user_configuration.json`: a conservative archinstall starter configuration with no disk layout or automatic formatting.
- The live ISO includes `aetheros-installer`, which offers automatic/best-effort or manual partitioning through Archinstall.
- `scripts/aetheros-install.sh`: post-install setup for an already-installed Arch system. It does not partition or format disks.

## Install into your repository
Copy the contents of this folder into the root of your GitHub repository, preserving folders.
Replace `.github/workflows/build.yml` with this version. Keep a backup of the previous workflow and v0.1.0 release.

## Build
Push to `main` or run Actions > Build AetherOS Live ISO > Run workflow.
For a release, create and push a version tag such as `v0.2.0`, or run the workflow with `release_tag` set to `v0.2.0`.

## Important limitations before calling it finished
- This build workflow uses Archiso's upstream `releng` profile and configures a live root session. It is a live desktop ISO, not a graphical disk installer.
- `hyprgui`, `shelly`, and `matugen` are not added by pacman here. Their package source/status must be verified and integrated separately; this avoids silently failing builds or unsafe AUR builds as root.
- The live session uses the upstream releng root account and starts Hyprland on tty1. This is suitable for a first boot test, not a polished multi-user login manager.
- The installer launcher presents both partitioning choices. Automatic mode requires typing `ERASE` before opening Archinstall; Archinstall still asks you to select the disk and review/confirm its layout. Manual mode opens Archinstall so you can create the layout yourself.
- The `archinstall` JSON is a starting template; review it against the installed archinstall version before use. It intentionally omits disk configuration to avoid wiping a drive.
- Test in a VM before trying real hardware. No file in this bundle automatically erases a disk.
