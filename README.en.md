# Arch Niri Dotfiles

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=archlinux&logoColor=white)
![Niri](https://img.shields.io/badge/WM-Niri-blue)
![Fish](https://img.shields.io/badge/Shell-Fish-orange)
![Wayland](https://img.shields.io/badge/Wayland-FCC624)

[Русский](README.md) | [Documentation](docs/INSTALLATION.en.md)

A minimal Arch Linux setup for daily use and gaming.

![Desktop](assets/screenshots/desktop.jpg)

## Components

- **WM:** Niri
- **Shell:** Noctalia / Fish
- **Terminal:** Alacritty
- **Gaming:** Steam, GameMode, NVIDIA
- **Audio:** PipeWire / WirePlumber
- **Monitoring:** Freeze Monitor, Zram, Earlyoom
- **Gamepad:** AntiMicroX, Gamepad Mode, Gamepad Notify

## Installation

```bash
sudo pacman -Syu --needed git
git clone https://github.com/JloMkAaA/arch-niri-dotfiles.git
cd arch-niri-dotfiles
bash install.sh --all --dry-run
bash install.sh --all
```

For compatible NVIDIA GPUs: `bash install.sh --all --nvidia`.

Read the [documentation](docs/INSTALLATION.en.md) before installation.

## License

[MIT](LICENSE)
