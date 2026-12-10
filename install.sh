#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
R=$PWD
[[ $EUID != 0 ]] || { echo 'Run as regular user, not root'; exit 1; }
DRY=0; DESKTOP=0; GAMING=0; AUDIO=0; MONITOR=0; NVIDIA=0; RTD3=0; AUR=0; EXTRA=0; ASSETS=''; SELECT=0
for arg in "$@"; do
 case "$arg" in
 --all) DESKTOP=1; GAMING=1; AUDIO=1; MONITOR=1; AUR=1; SELECT=1;;
 --desktop) DESKTOP=1; SELECT=1;; --gaming) GAMING=1; SELECT=1;;
 --audio) AUDIO=1; SELECT=1;; --monitoring) MONITOR=1; SELECT=1;;
 --nvidia) NVIDIA=1; SELECT=1;; --rtd3) RTD3=1; NVIDIA=1; SELECT=1;;
 --aur) AUR=1; SELECT=1;; --original-packages) EXTRA=1; SELECT=1;;
 --dry-run) DRY=1;; --assets=*) ASSETS=${arg#*=};;
 --help) echo 'install.sh [--all|--desktop|--gaming|--audio|--monitoring|--nvidia|--rtd3|--aur|--original-packages] [--assets=/path] [--dry-run]'; exit;;
 *) echo "Unknown: $arg"; exit 2;; esac
done
if (( ! SELECT )); then
 if (( DRY )); then DESKTOP=1; GAMING=1; AUDIO=1; MONITOR=1; AUR=1
 else
 read -rp 'Install desktop, gaming, audio, monitoring and reviewed AUR? [y/N] ' ans
 [[ $ans =~ ^[Yy]$ ]] || exit 0
 DESKTOP=1; GAMING=1; AUDIO=1; MONITOR=1; AUR=1
 fi
fi
run(){ printf '+ '; printf '%q ' "$@"; printf '\n'; (( DRY )) || "$@"; }
B="${XDG_STATE_HOME:-$HOME/.local/state}/arch-niri-dotfiles/$(date +%Y%m%d-%H%M%S)-$$"
if (( ! DRY )); then mkdir -p "$B/files"; touch "$B/manifest"; exec > >(tee -a "$B/install.log") 2>&1; sudo -v; fi
trap 'echo "Installation stopped (line $LINENO). Backup: $B" >&2' ERR
backup(){
 local dst=$1 kind=$2 idx
 (( DRY )) && return 0
 idx=$(wc -l < "$B/manifest")
 if [[ -e $dst || -L $dst ]]; then
  if [[ $kind == root ]]; then sudo cp -a -- "$dst" "$B/files/$idx"; else cp -a -- "$dst" "$B/files/$idx"; fi
  printf '%s\t%s\t%s\t%s\n' "$idx" "$kind" present "$dst" >> "$B/manifest"
 else printf '%s\t%s\t%s\t%s\n' "$idx" "$kind" absent "$dst" >> "$B/manifest"; fi
}
put(){ local src=$1 dst=$2 kind=${3:-user} mode=${4:-644}; backup "$dst" "$kind"; if [[ $kind == root ]]; then run sudo install -D -m "$mode" "$src" "$dst"; else run install -D -m "$mode" "$src" "$dst"; fi; }
copytree(){ local src=$1 dst=$2 f; while IFS= read -r -d '' f; do put "$f" "$dst/${f#"$src/"}"; done < <(find "$src" -type f -print0); }
if (( ! DRY )); then
 [[ -f /etc/arch-release ]] || { echo 'Arch Linux required'; exit 1; }
fi
lists=(); (( DESKTOP )) && lists+=(packages/desktop.txt) || :; (( GAMING )) && lists+=(packages/gaming.txt) || :; (( AUDIO )) && lists+=(packages/audio.txt) || :; (( MONITOR )) && lists+=(packages/monitoring.txt) || :; (( NVIDIA )) && lists+=(packages/nvidia.txt) || :
if (( NVIDIA && ! DRY )); then
 lspci -nn | grep -Ei 'VGA|3D|Display' | grep -qi NVIDIA || { echo 'NVIDIA GPU not detected'; exit 1; }
 echo 'NVIDIA profile uses DKMS. Ensure headers for every installed kernel; reboot required.'
fi
if ((${#lists[@]})); then
 mapfile -t pkgs < <(cat "${lists[@]}" | sort -u)
 if (( NVIDIA )); then
  if (( DRY )); then pkgs+=(linux-headers); else
   for k in linux linux-lts linux-zen linux-hardened; do if pacman -Q "$k" >/dev/null 2>&1; then pkgs+=("$k-headers"); fi; done
   if pacman -Q nvidia-open >/dev/null 2>&1; then echo 'Review pacman conflict/replacement of nvidia-open with DKMS.'; fi
  fi
 fi
 if (( ! DRY )); then
  if printf '%s\n' "${pkgs[@]}" | grep -Eq '^(steam|lib32-)'; then
   pacman-conf --repo-list | grep -qx multilib || { echo 'Enable [multilib] in /etc/pacman.conf first; no automatic edit.'; exit 1; }
  fi
 fi
 run sudo pacman -Syu --needed "${pkgs[@]}"
fi
if (( EXTRA )); then
 echo 'Original inventory includes kernel, bootloader, VPN, drivers and unrelated apps. Review packages/official-original.txt and packages/aur-original.txt first.'
 echo 'To install specific additional packages, use pacman -S --needed or yay -S --needed after review. No automatic replay of unsafe inventory.'
fi
if (( AUR )); then
 echo 'AUR: review PKGBUILDs and prompts. Original full AUR inventory is packages/aur-original.txt.'
 if (( DRY )); then run yay -S --needed $(cat packages/aur.txt)
 else
  if ! command -v yay >/dev/null; then
   sudo pacman -S --needed base-devel git
   tmp=$(mktemp -d); git clone https://aur.archlinux.org/yay.git "$tmp/yay"; (cd "$tmp/yay" && makepkg -si); rm -rf -- "$tmp"
  fi
  mapfile -t aurpkgs < packages/aur.txt; run yay -S --needed "${aurpkgs[@]}"
 fi
fi
C=${XDG_CONFIG_HOME:-$HOME/.config}
if (( DESKTOP )); then
 for d in "$R"/config/*; do case ${d##*/} in systemd|antimicrox|pipewire|wireplumber) continue;; esac; if [[ -d $d ]]; then copytree "$d" "$C/${d##*/}"; else put "$d" "$C/${d##*/}"; fi; done
 if (( ! DRY )); then niri validate; fi
fi
if (( GAMING )); then
 copytree "$R/config/antimicrox" "$C/antimicrox"
 copytree "$R/config/systemd/user" "$C/systemd/user"
 put scripts/gamepad-mode "$HOME/.local/bin/gamepad-mode" user 755
 put scripts/niri-gamemode "$HOME/.local/bin/niri-gamemode" user 755
 put scripts/gamepad-notify/notify.py "$HOME/.local/share/gamepad-notify/notify.py" user 755
 put scripts/gamepad-notify/config.json "$HOME/.local/share/gamepad-notify/config.json"
 # wrapper must resolve config next to actual script, not local/bin
 backup "$HOME/.local/bin/gamepad-notify" user
 run mkdir -p "$HOME/.local/bin"
 run ln -sfn "$HOME/.local/share/gamepad-notify/notify.py" "$HOME/.local/bin/gamepad-notify"
 put system/70-gamepad-notify.rules /etc/udev/rules.d/70-gamepad-notify.rules root
 run sudo usermod -aG gamemode "$USER"
 if (( ! DRY )); then systemctl --user daemon-reload; systemctl --user enable gamepad-mode.service; fi
fi
if (( AUDIO )); then
 for d in pipewire wireplumber; do [[ ! -d config/$d ]] || copytree "$R/config/$d" "$C/$d"; done
 if (( ! DRY )); then systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service; fi
fi
if (( MONITOR )); then
 put scripts/freeze-monitor.py /opt/freeze-monitor/monitor.py root 755
 put system/freeze-monitor.service /etc/systemd/system/freeze-monitor.service root
 put system/earlyoom /etc/default/earlyoom root
 put system/zram-generator.conf /etc/systemd/zram-generator.conf root
 put system/90-zram-performance.conf /etc/sysctl.d/90-zram-performance.conf root
 run sudo systemctl daemon-reload
 run sudo systemctl enable freeze-monitor.service earlyoom.service
fi
if (( NVIDIA )); then run sudo systemctl enable nvidia-powerd.service; fi
if (( RTD3 )); then
 echo 'Experimental RTD3 profile: original laptop reported Not supported. May not help.'
 put profiles/nvidia-rtd3.conf /etc/modprobe.d/nvidia-rtd3.conf root
 put profiles/99-nvidia-runtime-pm.rules /etc/udev/rules.d/99-nvidia-runtime-pm.rules root
fi
if [[ -n $ASSETS ]]; then
 [[ -d $ASSETS ]] || { echo 'Assets directory not found'; exit 1; }
 for d in fonts icons themes; do [[ ! -d $ASSETS/$d ]] || copytree "$ASSETS/$d" "$HOME/.local/share/$d"; done
 if [[ -d $ASSETS/Wallpaper ]]; then copytree "$ASSETS/Wallpaper" "$HOME/Wallpaper"; fi
 run fc-cache -f
fi
echo "Finished. Backup: $B. Re-login or reboot to apply services and group membership."
echo 'Rollback restores files only, not packages/groups/service enablement. See README.'
