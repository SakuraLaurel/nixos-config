{
  description = "Sakura's Intel i5-12400 desktop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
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
  };

  outputs =
    {
      nixpkgs,
      llm-agents,
      home-manager,
      plasma-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      nodejs = pkgs.nodejs_latest;
      nodeOverrides = {
        inherit nodejs;
        buildNpmPackage = pkgs.buildNpmPackage.override { inherit nodejs; };
      };
      laurelPackages = {
        inherit nodejs;
        inherit (pkgs) pnpm;
        dsh = pkgs.callPackage ./hosts/laurel/dsh.nix {
          base = llm-agents.packages.${system}.dsh.override nodeOverrides;
          inherit nodejs;
        };
        vscode-json-languageserver = pkgs.vscode-json-languageserver.override nodeOverrides;
      };
    in
    {
      nixosConfigurations.laurel = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/laurel
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit laurelPackages; };
              backupFileExtension = "bak";
              sharedModules = [ plasma-manager.homeModules.plasma-manager ];
              users.sakura = import ./hosts/laurel/home.nix;
            };
          }
        ];
      };
      packages.${system} = laurelPackages;
      formatter.${system} = pkgs.nixfmt-tree;
    };
}
