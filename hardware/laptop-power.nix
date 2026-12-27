# Dell XPS as an always-on server: lid closed is fine, never sleep, swap for KVM.
#
# Battery charge limit (start 70%, stop 80%) is set in the BIOS (F2 > Power >
# Battery Configuration > Custom). It is stored in firmware, so it is not here.
# The BIOS has no power-on-after-AC-loss option.
{ ... }:

{
  # Ignore the lid on battery, on AC and docked.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # Never suspend or hibernate.
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # Swap: compressed RAM first, then an 8 GiB swapfile on the ext4 root.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024; # MiB
    }
  ];

  # Fan and thermal management for Intel laptops (the lid is closed, heat builds up).
  services.thermald.enable = true;
}
