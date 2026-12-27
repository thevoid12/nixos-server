# SSH: keys only, no root login. The Mac's laptop-only key is allowed on first boot.
# The matching private key is ~/.ssh/id_ed25519_laptop on the Mac (backup in
# voidzone/secrets/). Only the public key belongs in git.
{ ... }:

{
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.void.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICN5PBuTx+FEI+Cm5Bgav/Hdonyx8r6l+8Ihzoad6qco mac-to-fedora-laptop"
  ];
}
