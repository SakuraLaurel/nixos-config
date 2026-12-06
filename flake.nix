{
  description = "Sakura Laurel's i5-12400 + RX 6400 (maybe)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dsh-tui-src = {
      url = "github:ccch1mneyyy/dsh-TUI";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      overlays = [ (import ./overlays { inherit inputs; }) ];
    in
    {
      nixosConfigurations.laurel = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/laurel
          home-manager.nixosModules.home-manager
          {
            nixpkgs = {
              inherit overlays;
              hostPlatform = system;
            };
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.sakura.imports = [ ./hosts/laurel/home.nix ];
            };
          }
        ];
      };
      formatter.${system} = pkgs.nixfmt-tree;
    };
}
