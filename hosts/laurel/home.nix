{ inputs, ... }:

{
  imports = [
    inputs.plasma-manager.homeModules.plasma-manager
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
    ../../modules/home/xdg.nix
    ../../modules/home/dev.nix
    ../../modules/home/flatpak.nix
    ../../modules/home/plasma.nix
    ../../modules/home/proxy-client.nix
    ../../modules/home/shell.nix
  ];

  home.stateVersion = "26.11";
}
