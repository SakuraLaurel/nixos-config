{ config, ... }:
{
  services.mihomo = {
    enable = true;
    configFile = "${config.users.users.sakura.home}/.config/mihomo/subscription.yaml";
  };
  environment.systemPackages = [ config.services.mihomo.package ];
}
