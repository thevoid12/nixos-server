#!/usr/bin/env bash
# Verify maya's hardware and base settings. Read-only, safe to run any time:
#   ssh laptop 'bash -s' < hardware/check.sh
set -uo pipefail

echo "== host =="
echo "$(hostname) / $(. /etc/os-release; echo "$PRETTY_NAME") / kernel $(uname -r)"

echo
echo "== lid handling (want: ignore on all three) =="
systemd-analyze cat-config systemd/logind.conf 2>/dev/null | grep -i '^HandleLidSwitch' || echo "no HandleLidSwitch lines found"

echo
echo "== sleep targets (want: masked or not-found) =="
for t in sleep suspend hibernate hybrid-sleep; do
  printf '%-20s %s\n' "$t.target" "$(systemctl is-enabled "$t.target" 2>&1)"
done

echo
echo "== battery (BIOS limit 70 start / 80 stop) =="
for b in /sys/class/power_supply/BAT*; do
  [ -d "$b" ] || continue
  echo "$(basename "$b"): $(cat "$b/capacity")% $(cat "$b/status")"
  for f in charge_control_start_threshold charge_control_end_threshold; do
    [ -f "$b/$f" ] && echo "  $f=$(cat "$b/$f")"
  done
done

echo
echo "== swap (want: zram + /var/lib/swapfile) =="
swapon --show

echo
echo "== ssh (want: active, passwordauthentication no, permitrootlogin no) =="
echo "sshd: $(systemctl is-active sshd)"
grep -iE '^(PasswordAuthentication|PermitRootLogin|KbdInteractiveAuthentication) ' /etc/ssh/sshd_config 2>/dev/null

echo
echo "== KVM =="
ls -l /dev/kvm 2>&1
[ -r /dev/kvm ] && [ -w /dev/kvm ] && echo "user can open /dev/kvm" || echo "user can NOT open /dev/kvm"
lscpu | grep -i virtualization
echo "cpus: $(nproc)"; free -h | sed -n '1,2p'

echo
echo "== temperatures =="
command -v sensors >/dev/null && sensors 2>/dev/null | grep -iE 'package|core 0' | head -2
