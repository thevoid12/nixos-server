# Server creation plan

Status: **plan agreed, nothing installed yet.** Open questions are at the end.

## Goal

Turn the laptop into an always-on, headless home server that:
1. self-hosts my projects,
2. is also where I run experiments and learning projects (first one: kilai, which needs `/dev/kvm`),
3. comes back by itself after any restart, and
4. can be rebuilt from a config in git.

After kilai is done, it stays a normal server.

## Machine (measured)

| Item | Value |
|---|---|
| CPU | Intel i7, x86_64, VT-x on, 12 logical CPUs (`nproc`) |
| RAM | 15 GiB total, 8 GiB swap. About 5.5 GiB was available with the desktop running; headless should free several GiB. |
| Kernel | 7.3.8 on Fedora today (Landlock, seccomp, cgroup v2 all fine) |
| `/dev/kvm` | present |
| Access | MacBook (Apple Silicon) is editor only, over SSH |

## Decisions

| Topic | Decision |
|---|---|
| OS | **NixOS, headless.** One reinstall; back up the Fedora data first. |
| GUI | None. NixOS minimal install, console and SSH only. |
| Config | A flake in a separate git repo (suggested `nixos-server/`), so the whole server can be rebuilt on any machine. |
| Separation | **Light split.** A dedicated `lab` user plus one `experiments` systemd slice (memory cap, low CPU weight). No separate `selfhost` zone. |
| Access | Tailscale, key-only SSH, firewall default deny. Cloudflare Tunnel for any public app, no router port forwarding. |

### Why NixOS
- Reproducible: the full server is a config in git.
- Rollback: previous generations are in the boot menu if a change breaks things.
- One reinstall instead of two (Fedora now, Nix later).
- The cost is a learning curve and some friction with pre-built binaries and a custom kernel.

### Why only a light split
- Cgroup limits only protect against resource starvation (a runaway build or too many VMs eating all RAM and getting an app OOM-killed).
- They cannot protect against a host crash from a VMM or KVM bug. Auto-reboot and backups cover that.
- After kilai the limits are no longer needed. They are a few lines of config, so removing them later is trivial.

## Design

### Reboot resilience
- Every service is enabled in the Nix config, so it starts on boot (SSH, Tailscale, apps).
- `kernel.panic=10` and a watchdog, so a hung kernel reboots by itself.
- NixOS generations in the boot menu for rollback after a bad change.
- Check the firmware for "power on after AC loss". If missing, the battery covers short outages.
- No full-disk encryption by default, because it blocks an unattended reboot until someone types a passphrase. If wanted, set up remote unlock over SSH (open question).
- Apps restart automatically on failure (`Restart=always` or container restart policy).

### No GUI
- Boot to multi-user target. No display manager, no desktop packages.
- Everything is done over SSH from the Mac.

### Users and permissions
- `void`: admin, key-only SSH, sudo.
- `lab`: unprivileged, in the `kvm` group, no sudo. Owns kilai and other experiments. cgroup v2 delegation to this user only.
- Self-hosted apps run under their own users, not `lab` and not root.

### The experiments slice
- One slice, `experiments.slice`, for the `lab` user's work.
- Suggested starting values: `MemoryMax` about 8 GiB of 15, low `CPUWeight`, no swap for the slice.
- Remove it when kilai is finished.

### Remote access
- Tailscale for SSH from the Mac and from anywhere.
- SSH: keys only, no root login, no passwords.
- firewalld or the NixOS firewall: default deny inbound except what is explicitly needed.

### Laptop as server
- Ignore lid close; disable suspend and hibernate.
- Battery charge limit around 80% if the firmware supports it.
- Automatic updates, a backup job for app data and configs, a temperature and disk health check.

### kilai-specific rules
- Develop as user `lab`, inside `experiments.slice`, with a flake dev shell for the Rust toolchain.
- Run the jail-escape test and any fuzzing only in a planned window, since a VMM bug can hang the host.
- Result 2 benchmark runs: plugged in, performance governor, other apps stopped, swap must not grow during a run, pin to performance cores if the CPU has mixed cores. Record the hardware in the results.
- N sweep limited to 1, 2, 4, 8 on this machine (16 only on a bigger box).

## Risks

| Risk | Mitigation |
|---|---|
| A VMM or KVM bug hangs or crashes the host and takes the apps down | Cgroups can't prevent this. Auto-reboot on panic, apps restart on boot, backups, risky runs in planned windows |
| 15 GiB RAM is tight for apps and experiments together | Headless, memory cap on the experiments slice, consider more RAM if there is a free slot |
| Laptop thermal throttling skews benchmarks and can hurt the apps | Monitor temperatures, performance governor only during benchmark runs |
| Power loss, no UPS | Battery as a small UPS; firmware auto power-on if available |
| A bad config change locks me out | NixOS rollback from the boot menu; test changes with `nixos-rebuild test` before `switch`; keep a second SSH session open |
| The reinstall loses data | Back up everything from Fedora first; check the backup restores before wiping |

## Steps

1. Back up all data from the Fedora install and verify the backup.
2. Create the `nixos-server/` flake repo: `flake.nix`, `hosts/laptop/configuration.nix`, and modules for `ssh`, `tailscale`, `experiments` (user, group, slice), and `watchdog`. Review it on the Mac before anything runs on the laptop.
3. Write an install checklist: boot the NixOS minimal ISO, partition, `nixos-install` with the flake, first SSH from the Mac.
4. Install, then confirm SSH over Tailscale works and that it comes back after a reboot.
5. Set up laptop-as-server settings (lid, suspend, battery limit), backups and updates.
6. Add the kilai flake dev shell; run the guide's Day 1 checks as user `lab` (`ls -l /dev/kvm`, toolchain).
7. Move the first self-hosted app in.
8. Start kilai Day 1.

## Verification (on the laptop)

- `reboot`: SSH over Tailscale comes back without touching the laptop, and enabled services are active.
- Break the config on purpose, `nixos-rebuild switch`, then roll back from the boot menu or with `nixos-rebuild --rollback`.
- As user `lab`: `ls -l /dev/kvm` works.
- `systemctl status experiments.slice`; stress a process in the slice and confirm it hits its cap while a test service stays responsive.
- In a planned window, trigger a test panic and confirm the machine reboots by itself.

## Open questions

1. Full-disk encryption: skip, or remote unlock over SSH?
2. What will I self-host first, and does anything need to be reachable from the public internet, or is Tailscale-only enough?
3. How are apps packaged: Podman containers, plain systemd services, or NixOS modules?
4. Where do backups go (second disk, another machine, cloud bucket)?
5. Is there a free SODIMM slot (can I add RAM)?
6. Does the firmware support a battery charge limit and power-on after AC loss?
7. Is `MemoryMax` of about 8 GiB for the experiments slice right?
8. Where does the `nixos-server/` repo live (GitHub private repo, or local only)?
