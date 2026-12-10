#!/usr/bin/env bash
set -euo pipefail
[[ $EUID != 0 && $# == 1 ]] || { echo 'Usage: bash rollback.sh /path/to/backup'; exit 1; }
B=$(realpath "$1"); [[ -f $B/manifest ]] || exit 1
read -rp 'Restore files from this backup? Packages, groups and service enablement are not reverted. [y/N] ' a
[[ $a =~ ^[Yy]$ ]] || exit 0
sudo -v
while IFS=$'\t' read -r idx kind state dst; do
 [[ $idx =~ ^[0-9]+$ && $dst == /* && $dst != / ]] || exit 1
 cmd=(); [[ $kind != root ]] || cmd=(sudo)
 if [[ -d $dst && ! -L $dst ]]; then echo "Skipping directory: $dst"; continue; fi
 "${cmd[@]}" rm -f -- "$dst"
 if [[ $state == present ]]; then "${cmd[@]}" cp -a -- "$B/files/$idx" "$dst"; fi
done < <(tac "$B/manifest")
sudo systemctl daemon-reload
systemctl --user daemon-reload
echo 'Files restored; review enabled services and reboot if necessary.'
