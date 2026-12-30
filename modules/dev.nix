# Toolchain for the kilai (Multiverse) project: build and run on maya.
# gcc is here because rustc uses `cc` as its linker.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    rustc
    cargo
    rustfmt
    clippy
    gcc
    go
  ];
}
