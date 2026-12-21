{
  inputs,
  pkgs,
  self,
  ...
}:

{
  imports = with self.modules; [
    ./hardware-config.nix
    ./asus-ppd.nix
    ../../spec.nix

    services.core.power
    services.gui.igpu
    services.media.miracast
    services.network.cloudflare
    system.suspend-then-hibernate
    apps.creative."3d"

    ../../profiles/general.nix
    ../../profiles/system.nix
    ../../profiles/services.nix
    ../../profiles/apps.nix
  ];

  hostSpec = {
    hostname = "laptop";
    users = [
      inputs.nix-secrets.users.jojowaldi
      {
        username = "root";
        secrets_user = "root";
      }
    ];
  };

  services.asusd = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    asusctl
    tigervnc
  ];

  boot.lanzaboote.measuredBoot.enable = true;
  # systemd-pcrlock allows max 4 generations on ESP with measured boot
  boot.lanzaboote.configurationLimit = 4;
}
