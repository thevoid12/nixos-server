# install

Reinstall maya from scratch. `install.sh` wipes the target disk.

1. Write the NixOS 26.11 minimal ISO to a USB stick (on the Mac, in Terminal.app, not via `!` in Claude Code because sudo needs a terminal):
   `sudo dd if=<iso> of=/dev/rdiskN bs=4m status=progress && sync`
2. Boot it on the laptop: F12 at the Dell logo, pick the USB entry (not the plain "UEFI" one, that is the internal disk).
3. On the laptop: `sudo nmtui` (Wi-Fi), `passwd` (temporary), `ip -4 addr` (note the IP).
4. From the Mac: `ssh-copy-id -i ~/.ssh/id_ed25519_laptop.pub nixos@<ip>`, then copy the repo:
   `rsync -a --exclude .git ./ nixos@<ip>:nixos-server/`
5. On the installer: `cd nixos-server && sudo bash install/install.sh /dev/nvme0n1`
6. Copy `hosts/maya/hardware-configuration.nix` back to the Mac and commit it:
   `scp nixos@<ip>:nixos-server/hosts/maya/hardware-configuration.nix hosts/maya/`
7. Reboot, remove the USB. Log in as `void`, `nmcli device wifi connect "<name>" --ask`, then `ssh void@maya.local` from the Mac.
