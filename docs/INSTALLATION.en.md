# Arch Niri Dotfiles

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](../LICENSE)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=archlinux&logoColor=white)
![Niri](https://img.shields.io/badge/WM-Niri-blue)
![Shell](https://img.shields.io/badge/Shell-Fish-orange)
![Wayland](https://img.shields.io/badge/Wayland-FCC624)
![NVIDIA](https://img.shields.io/badge/NVIDIA-76B900?logo=nvidia&logoColor=white)


A personal Arch Linux configuration snapshot for Niri, Noctalia, Fish, Alacritty, Steam, GameMode, Gamepad Mode/Notify, PipeWire, zram, earlyoom and Freeze Monitor. See the [Russian README](../README.md) for the full installation and rollback instructions.

## Desktop preview

![Arch Linux desktop — Niri and Noctalia](../assets/screenshots/desktop.jpg)

Run on an installed Arch Linux system as a non-root user with sudo. Enable multilib if using Steam. Preview with `bash install.sh --all --nvidia --dry-run`, then `bash install.sh --all --nvidia` on a supported modern NVIDIA machine. Omit `--nvidia` on other hardware. The separate `--rtd3` option is experimental. Review AUR builds before accepting. Back up your data first.

The installer backs up replaced files and logs operations; rollback restores files only, not package or service state. Custom font and wallpaper binaries were absent from the source export and are not distributed. Original package inventories are retained for manual selection. Personal account data, third-party gateway services, VPN settings and host-specific device paths were excluded. Audio uses standard configuration. No disk, bootloader or BIOS modifications. Syntax and dry-run checks only; not tested on a live Arch installation.
