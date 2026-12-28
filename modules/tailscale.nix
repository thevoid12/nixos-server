# Tailscale: reach maya from anywhere (not only the home Wi-Fi).
#
# tailscaled starts at boot and keeps maya's identity in /var/lib/tailscale,
# so it reconnects by itself after a reboot, Wi-Fi drop or power cut.
# First login is a one-time `sudo tailscale up` (opens a login link).
# In the Tailscale admin console, "Disable key expiry" for maya, or it is
# logged out after 180 days. A reinstall wipes /var/lib/tailscale: log in again.
#
# SSH over Tailscale is normal OpenSSH with the same key (modules/ssh.nix).
# Nothing else is opened to the tailnet yet.
{ ... }:
# The services.tailscale module does all of this:
# - adds pkgs.tailscale to the system packages, so the tailscale command exists
# - creates the tailscaled systemd service and enables it at boot, with automatic restart if it crashes
# - creates /var/lib/tailscale for maya's saved identity
# - opens UDP 41641 in the firewall, because we set openFirewall = true
{
  services.tailscale = {
    enable = true;
    openFirewall = true; # UDP 41641, for direct (not relayed) connections
  };
}
