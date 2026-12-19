{
  config,
  inputs,
  lib,
  pkgs,
  self,
  ...
}:

{
  imports = [
    inputs.nixos-eac.nixosModules.default
  ] ++ (with self.modules; [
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
  ]);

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

  # Keep ESP free space for nixos-eac (~115 MB)
  boot.lanzaboote.configurationLimit = 4;

  eac = {
    enable = true;
    autoEnrollKeys.enable = true;
  };

  # VirtualBox builds out-of-tree kernel modules unavailable on the signed EAC kernel
  virtualisation.virtualbox.host.enable = lib.mkIf config.eac.isEacSystem (lib.mkForce false);

  # Replace normal boot's /usr/local/bin symlink with a writable dir for EAC's service installer
  system.activationScripts.eacUsrLocalBin = lib.mkIf config.eac.isEacSystem ''
    if [ -L /usr/local/bin ]; then
      rm -f /usr/local/bin
    fi
    mkdir -p /usr/local/bin
  '';

  # Larger NVIDIA shader cache (10 GB) to avoid mid-match shader recompilation stutter
  environment.variables = {
    __GL_SHADER_DISK_CACHE_SIZE = "10737418240";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };

  # Fix NVIDIA 610/620 + vkd3d-proton Xid 109 hangs in Fortnite Performance mode
  nixpkgs.overlays = [
    (_final: prev: {
      epic-games-launcher = prev.symlinkJoin {
        name = "epic-games-launcher-wrapped";
        paths = [ prev.epic-games-launcher ];
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/epic-games-launcher \
            --prefix VKD3D_DISABLE_EXTENSIONS , VK_NV_raw_access_chains
        '';
      };
    })
  ];

  # installs openrgb + its udev rules, loads i2c-dev/i2c-piix4
  services.hardware.openrgb.enable = true;
  services.esp32-mic-led.enable = true;

  environment.systemPackages = with pkgs; [
    deej
    photocraft
    #lightcraft
  ];
}
