# Arch Niri Dotfiles

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=archlinux&logoColor=white)
![Niri](https://img.shields.io/badge/WM-Niri-blue)
![Fish](https://img.shields.io/badge/Shell-Fish-orange)
![Wayland](https://img.shields.io/badge/Wayland-FCC624)

[English](README.en.md) | [Документация](docs/INSTALLATION.ru.md)

Минималистичное окружение Arch Linux для повседневной работы и игр.

![Desktop](assets/screenshots/desktop.jpg)

## Компоненты

- **WM:** Niri
- **Shell:** Noctalia / Fish
- **Terminal:** Alacritty
- **Gaming:** Steam, GameMode, NVIDIA
- **Audio:** PipeWire / WirePlumber
- **Monitoring:** Freeze Monitor, Zram, Earlyoom
- **Gamepad:** AntiMicroX, Gamepad Mode, Gamepad Notify

## Установка

```bash
sudo pacman -Syu --needed git
git clone https://github.com/JloMkAaA/arch-niri-dotfiles.git
cd arch-niri-dotfiles
bash install.sh --all --dry-run
bash install.sh --all
```

Для совместимых видеокарт NVIDIA: `bash install.sh --all --nvidia`.

Перед установкой ознакомьтесь с [документацией](docs/INSTALLATION.ru.md).

## Лицензия

[MIT](LICENSE)
