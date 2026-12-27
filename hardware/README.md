# hardware

Settings that exist because maya is a Dell XPS laptop running as a server.

- `laptop-power.nix`: lid ignored, no sleep, zram + 8 GiB swapfile, thermald. Imported by `hosts/maya/configuration.nix`.
- `check.sh`: read-only check of lid, sleep, battery, swap, SSH, KVM and temperatures. Run from the Mac: `ssh laptop 'bash -s' < hardware/check.sh`.

## BIOS (manual, not in Nix)
F2 at the Dell logo.
- Power > Battery Configuration > Custom: start **70**, stop **80**. Done. Stored in firmware, survives reinstalls.
- No power-on-after-AC-loss option exists on this BIOS.
