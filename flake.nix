{
  description = "0xhealer/dotfiles: NixOS with niri and Noctalia";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # not in nixpkgs: community flakes
    helium = {
      url = "github:AlvaroParker/helium-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      inherit (import ./nix/host.nix) host user;
    in
    {
      nixosConfigurations.${host} = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs host user; };
        modules = [
          inputs.spicetify-nix.nixosModules.spicetify
          ./nix/configuration.nix
          ./nix/hardware-configuration.nix # nix/install.sh copies it from /etc/nixos
        ];
      };
    };
}
