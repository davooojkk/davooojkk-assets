#!/usr/bin/env bash
set -u
printf '\n=== Sistema ===\n'; cat /etc/os-release; grub-install --version
printf '\n=== UEFI ===\n'; test -d /sys/firmware/efi && echo UEFI || echo Legacy
sudo efibootmgr -v
printf '\n=== Particiones ===\n'; lsblk -f
printf '\n=== Ajustes ===\n'; sudo grep -nE 'GRUB_(THEME|TERMINAL|GFXMODE|TIMEOUT|DEFAULT|DISABLE_OS_PROBER)' /etc/default/grub /etc/default/grub.d/*.cfg
printf '\n=== GRUB generado ===\n'; sudo grep -nE 'set theme=|gfxmode=|terminal_output|loadfont|^menuentry |^submenu ' /boot/grub/grub.cfg
printf '\n=== Validación ===\n'; sudo grub-script-check /boot/grub/grub.cfg
