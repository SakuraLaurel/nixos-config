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
  };

  outputs =
    {
      nixpkgs,
      llm-agents,
      dsh-tui-src,
      home-manager,
      plasma-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      nodejs = pkgs.nodejs_26;
      nodeOverrides = {
        inherit nodejs;
        buildNpmPackage = pkgs.buildNpmPackage.override { inherit nodejs; };
      };
      laurelPackages = {
        inherit nodejs;
        inherit (pkgs) pnpm;
        dsh = llm-agents.packages.${system}.dsh.override nodeOverrides;
        dsh-tui = pkgs.callPackage ./pkgs/dsh-tui.nix {
          inherit (laurelPackages) dsh nodejs pnpm;
          src = dsh-tui-src;
        };
        vscode-json-languageserver = pkgs.vscode-json-languageserver.override nodeOverrides;
      };
    in
    {
      nixosConfigurations.laurel = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit laurelPackages; };
        modules = [
          ./hosts/laurel
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit laurelPackages; };
              backupFileExtension = "bak";
              users.sakura = {
                imports = [
                  ./hosts/laurel/home.nix
                  plasma-manager.homeModules.plasma-manager
                ];
              };
            };
          }
        ];
      };
      formatter.${system} = pkgs.nixfmt-tree;
    };
}
