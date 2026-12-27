# Network: Wi-Fi via NetworkManager, maya.local via mDNS, firewall default deny.
# The Wi-Fi password is entered once on the laptop with nmcli and is not in git.
{ ... }:

{
  networking.networkmanager.enable = true;
  # Keep the Wi-Fi card awake, so SSH does not lag or drop.
  networking.networkmanager.wifi.powersave = false;

  # mDNS: the Mac reaches the laptop as maya.local.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true; # UDP 5353
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
    };
  };

  # Default deny inbound. SSH opens its own port (modules/ssh.nix).
  networking.firewall.enable = true;
}
