# maya: the whole machine. Phase 1 = headless NixOS + KVM experiments.
# See design/server_creation.md for why each choice was made.
{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix # generated on the laptop at install time
    ../../hardware/laptop-power.nix
    ../../modules/ssh.nix
    ../../modules/network.nix
    ../../modules/kvm.nix
    ../../modules/tailscale.nix
    ../../modules/dev.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  # Boot: UEFI, systemd-boot. Old generations stay in the boot menu for rollback.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 20;
  boot.loader.efi.canTouchEfiVariables = true;

  # Firmware blobs (Wi-Fi) and CPU microcode.
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;

  networking.hostName = "maya";
  time.timeZone = "UTC";
  i18n.defaultLocale = "en_US.UTF-8";

  # Headless: no display manager, no desktop. Console and SSH only.

  users.users.void = {
    isNormalUser = true;
    description = "void";
    extraGroups = [
      "wheel" # sudo
      "networkmanager" # manage Wi-Fi without sudo
      "kvm" # /dev/kvm for experiments
    ];
    # Password is set once with `passwd void` after install, never stored in git.
  };

  # /etc/nixos -> the git clone, so plain `sudo nixos-rebuild switch` finds
  # the flake (and picks nixosConfigurations.maya by hostname).
  systemd.tmpfiles.rules = [ "L+ /etc/nixos - - - - /home/void/nixos-server" ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "@wheel" ];
    auto-optimise-store = true;
  };

  # Weekly cleanup: delete generations older than 14 days.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  environment.systemPackages = with pkgs; [
    git
    curl
    htop
    tmux
    neovim
    lm_sensors
    powertop
  ];

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  # Do not change after install: it records the release the machine was first
  # installed with, so stateful services keep their data format on upgrades.
  system.stateVersion = "26.11";
}
