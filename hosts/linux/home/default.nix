{
  inputs,
  pkgs,
  self,
  ...
}:

{
  imports = with self.modules; [
    ./hardware-config.nix
    ../../spec.nix

    system.no-sleep

    services.gui.nvidia
    services.gui.flatpak
    services.core.cooling
    services.core.ups
    #services.network.nix-serve
    services.network.wayvnc
    #services.media.gpu-screen-recorder
    #services.media.jellyfin
    services.media.ollama
    services.coding.virtualization

    apps.coding.gamedev
    apps.coding.graphics_coding
    apps.creative."3d"
    apps.creative."3d_print"
    apps.creative.winboat
    apps.gaming.games
    apps.tools.profiling

    ../../profiles/general.nix
    ../../profiles/system.nix
    ../../profiles/services.nix
    ../../profiles/apps.nix
  ];

  hostSpec = {
    hostname = "home";
    users = [
      inputs.nix-secrets.users.jojowaldi
      {
        username = "root";
        secrets_user = "root";
      }
    ];
  };

  # installs openrgb + its udev rules, loads i2c-dev/i2c-piix4
  services.hardware.openrgb.enable = true;
  services.esp32-mic-led.enable = true;

  environment.systemPackages = with pkgs; [
    deej
    photocraft
    #lightcraft
  ];
}
