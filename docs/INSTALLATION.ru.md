# Arch Niri Dotfiles

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](../LICENSE)
![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=archlinux&logoColor=white)
![Niri](https://img.shields.io/badge/WM-Niri-blue)
![Shell](https://img.shields.io/badge/Shell-Fish-orange)
![Wayland](https://img.shields.io/badge/Wayland-FCC624)
![NVIDIA](https://img.shields.io/badge/NVIDIA-76B900?logo=nvidia&logoColor=white)


Personal Arch Linux desktop snapshot for Niri, Noctalia, Fish and Alacritty, with gaming and monitoring tools. Based on the supplied 2026-12-10 export. [English notes](../README.en.md).

## Внешний вид

![Рабочий стол Arch Linux — Niri и Noctalia](../assets/screenshots/desktop.jpg)

## Установка

На уже установленном Arch Linux, от обычного пользователя с sudo. Не запускайте из archiso/chroot. Сначала проверьте наличие сети и актуального mirrorlist. Для Steam и lib32 включите `[multilib]` в `/etc/pacman.conf` (секция и Include). Установщик выполняет полное обновление Pacman (`-Syu`), не отключает проверку подписей. На действующей системе предварительно сделайте внешнюю резервную копию.

```bash
sudo pacman -Syu --needed git
# После публикации подставьте URL своего репозитория:
git clone https://github.com/YOUR-NAME/arch-niri-dotfiles.git
cd arch-niri-dotfiles
bash install.sh --all --nvidia --dry-run
bash install.sh --all --nvidia
```

`--all` = desktop + gaming + audio + monitoring + выбранные AUR. `--nvidia` отдельно устанавливает открытый модуль DKMS для поддерживаемых современных NVIDIA (например RTX 4060), userspace и headers известных ядер; проверьте совместимость ядра и драйвера. Не используйте его на старых NVIDIA без проверки. `--rtd3` дополнительно переносит экспериментальные параметры runtime PM; на исходном ноутбуке RTD3 сообщал Not supported, поэтому по умолчанию они не применяются. Не обещает энергосбережения. Перезагрузитесь после установки. Выберите Niri в уже настроенном дисплейном менеджере или запустите `niri-session` из TTY. Установщик не настраивает загрузчик, диски, VPN, display manager или login shell. Для Fish после установки: `chsh -s /usr/bin/fish`.

| Опция | Назначение |
|---|---|
| `--desktop` | Niri, Noctalia, Fish, терминалы, темы и шрифты из пакетов |
| `--gaming` | Steam, GameMode, AntiMicroX, Gamepad Mode/Notify |
| `--audio` | PipeWire, WirePlumber и стандартная звуковая конфигурация |
| `--monitoring` | Freeze Monitor, earlyoom, zram |
| `--aur` | Выбранные пакеты AUR; yay при необходимости |
| `--nvidia` | NVIDIA DKMS, PRIME и Dynamic Boost service |
| `--rtd3` | Экспериментальный runtime power management |
| `--assets=/path` | Импорт личных fonts/icons/themes/Wallpaper из локальной копии |
| `--dry-run` | Показ команд без записи файлов/установки |
| `--original-packages` | Напоминание о полном инвентаре пакетов для ручного выбора |

AUR — пользовательские сборки; проверяйте PKGBUILD и запросы yay/makepkg. Имена пакетов и доступность могут измениться. В архиве отсутствуют индивидуальные настройки PipeWire/WirePlumber, поэтому устанавливаются стандартные. Полный исходный список пакетов сохранён, но автоматически устанавливается только выбранный набор: слепое восстановление ядра, GRUB, VPN и сетевых программ опасно. Проверяйте все конфиги перед установкой. `--gaming` предполагает существующее окружение Niri для собственных скриптов.

## Обновление и резервное копирование

```bash
bash update.sh --all --nvidia
bash rollback.sh ~/.local/state/arch-niri-dotfiles/ИМЯ-КОПИИ
```

При установке резервируются отдельные заменяемые файлы в `~/.local/state/arch-niri-dotfiles/`, записывается manifest и install.log. Откат восстанавливает файлы, но не удаляет установленные пакеты, не возвращает членство в группах и не отменяет enable сервисов; перед откатом остановите затронутые сервисы, после проверьте их состояние и перезагрузитесь. Это не снимок диска. Используйте только собственные доверенные backup manifests. Для отката нового игрового окружения: `systemctl --user disable --now gamepad-mode.service gamepad-notify.service`; для мониторинга: `sudo systemctl disable --now freeze-monitor.service earlyoom.service` (если ранее они не были включены). Не удаляйте резервные копии до проверки.

## Личные ресурсы

В исходном архиве есть только список шрифтов, а не файлы, и нет обоев. Сохраните локально разрешённые к использованию ресурсы в структуре `fonts/`, `icons/`, `themes/`, `Wallpaper/`, затем `bash install.sh --desktop --assets=/path/to/backup`. Не публикуйте проприетарные шрифты или чужие обои без разрешения. Шрифты Apple не включены. Конфигурация использует JetBrains Mono Nerd Font, Noto, IBM Plex и при наличии Cozette/Fixedsys/SF Pro. Путь к обоям `~/Wallpaper/3.jpg` проверяется перед запуском.

## Изменения относительно экспорта

- Убраны абсолютные пути пользователя, местоположение погоды, настройки контроллера с идентификатором устройства, SSH-agent startup, сторонние gateway units, Copilot completion, VPN toggle и неизвестные бинарники. Нет Steam-аккаунтов, игровых файлов или сохранений; их не было в архиве. Ссылки systemd создаются штатным `enable`, а не копируются.
- Niri оставляет исходные рабочие столы, правила VRR и оформление, но не принуждает номера DRM и частоту конкретной матрицы. Проверяйте `niri validate` и `niri msg outputs`. На другом дисплее настройте имя output. Аппаратные настройки не применяются автоматически.
- Gamepad Mode сохраняет исправление Qt `xcb` и максимум три попытки на режим. Notify использует python-evdev и udev uaccess. Группа gamemode добавляется штатно, без ослабления Polkit.
- Freeze Monitor сохраняет исходный интервал 5 секунд и ротацию 10 файлов по 5 MiB (около 50 MiB). Systemd CPUQuota=10%, MemoryMax=96M. Добавлен LogsDirectory. Старые отчёты не включены.
- Zram теперь половина RAM вместо фиксированных 7845 MiB; earlyoom использует `-m 10,5 -s 10,5` вместо агрессивного `-s 100`. Это осознанное изменение, не точная копия. Настройки вступят в силу после перезагрузки. Swapfile не создаётся автоматически.
- Никаких изменений fstab, mkinitcpio, загрузчика, BIOS, дисков или глобальных настроек сети.

## Проверки после установки

```bash
niri validate
systemctl --user status gamepad-mode.service
systemctl --user status gamepad-notify.service
sudo systemctl status freeze-monitor.service earlyoom.service
swapon --show
gamemoded -t  # после выхода из игр
nvidia-smi
```

Скрипты проверены синтаксически и в dry-run, но полноценная установка на реальном Arch/Niri не тестировалась. Сохраняйте исходный архив локально. Публиковать рекомендуется сначала в приватный репозиторий после собственной проверки содержимого.
