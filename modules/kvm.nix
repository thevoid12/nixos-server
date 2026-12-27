# KVM for the kilai experiments: /dev/kvm usable by the kvm group (void is in it).
{ ... }:

{
  boot.kernelModules = [ "kvm-intel" ];
}
