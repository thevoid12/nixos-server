#!/usr/bin/env bash
# Install NixOS host "maya" from the NixOS minimal USB. WIPES THE TARGET DISK.
#
# Run on the live USB, from a copy of this repo (see install/README.md):
#   sudo bash install/install.sh /dev/nvme0n1
#
# What it does:
#   1. asks you to type the disk name to confirm the wipe
#   2. GPT: p1 = 1 GiB EFI (FAT32, label BOOT), p2 = rest (ext4, label nixos)
#   3. mounts them at /mnt and /mnt/boot
#   4. generates hosts/maya/hardware-configuration.nix into this repo copy
#   5. copies the repo to /mnt/etc/nixos-server and runs nixos-install
#   6. asks you for void's password (root gets none; use sudo as void)
#
# Afterwards: copy hosts/maya/hardware-configuration.nix back to the Mac and commit it.
set -euo pipefail

DISK="${1:-}"
HOST=maya
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_REPO=/mnt/etc/nixos-server

die() { echo "error: $*" >&2; exit 1; }
step() { echo; echo "==> $*"; }

[[ $EUID -eq 0 ]] || die "run with sudo"
[[ -n "$DISK" ]] || die "usage: sudo bash install/install.sh /dev/<disk>   (see lsblk)"
[[ -b "$DISK" ]] || die "$DISK is not a block device"
[[ -f "$REPO/flake.nix" && -d "$REPO/hosts/$HOST" ]] || die "run from a copy of the nixos-server repo"
[[ -d /sys/firmware/efi ]] || die "not booted in UEFI mode; reboot and pick the UEFI USB entry"

# Partition names: nvme0n1 -> nvme0n1p1, sda -> sda1
if [[ "$DISK" =~ [0-9]$ ]]; then P="${DISK}p"; else P="$DISK"; fi
BOOT="${P}1"
ROOT="${P}2"

step "Target disk"
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MODEL "$DISK"
echo
echo "EVERYTHING on $DISK will be erased."
read -r -p "Type the disk name ($(basename "$DISK")) to continue: " answer
[[ "$answer" == "$(basename "$DISK")" ]] || die "not confirmed, nothing changed"

step "Unmounting anything left on $DISK"
umount -R /mnt 2>/dev/null || true
swapoff -a 2>/dev/null || true

step "Partitioning $DISK (GPT: 1 GiB EFI + ext4 rest)"
sgdisk --zap-all "$DISK"
sgdisk -n1:0:+1G -t1:ef00 -c1:BOOT \
       -n2:0:0   -t2:8300 -c2:nixos "$DISK"
partprobe "$DISK" || true
udevadm settle

step "Formatting"
mkfs.fat -F 32 -n BOOT "$BOOT"
mkfs.ext4 -F -L nixos "$ROOT"
udevadm settle

step "Mounting"
mount /dev/disk/by-label/nixos /mnt
mkdir -p /mnt/boot
mount -o fmask=0077,dmask=0077 /dev/disk/by-label/BOOT /mnt/boot

step "Generating hardware-configuration.nix"
nixos-generate-config --root /mnt --show-hardware-config > "$REPO/hosts/$HOST/hardware-configuration.nix"
cat "$REPO/hosts/$HOST/hardware-configuration.nix"

step "Copying repo to $TARGET_REPO"
mkdir -p "$TARGET_REPO"
cp -a "$REPO/." "$TARGET_REPO/"

step "Installing NixOS ($HOST)"
nixos-install --flake "$TARGET_REPO#$HOST" --no-root-passwd

step "Set the password for void (used for sudo and console login)"
until nixos-enter --root /mnt -c 'passwd void'; do echo "try again"; done

step "Done"
echo "Next:"
echo "  1. Copy $REPO/hosts/$HOST/hardware-configuration.nix to the Mac repo and commit it."
echo "  2. reboot, remove the USB, log in as void at the console."
echo "  3. Wi-Fi once: nmcli device wifi connect \"<name>\" --ask"
echo "  4. From the Mac: ssh void@maya.local"
