{
  description = "maya: headless NixOS server on a Dell XPS laptop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { nixpkgs, ... }: {
    nixosConfigurations.maya = nixpkgs.lib.nixosSystem {
      modules = [ ./hosts/maya/configuration.nix ];
    };
  };
}
