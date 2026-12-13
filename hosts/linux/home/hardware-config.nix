{
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    ./disk-config.nix
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ata_piix"
    "ohci_pci"
    "ehci_pci"
    "nvme"
    "usbhid"
    "ahci"
    "sd_mod"
    "sr_mod"
  ];
  # connector numbers (DP-n, HDMI-A-n) are shared by all GPUs; nvidia must claim them before amdgpu
  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_drm"
  ];
  boot.kernelModules = [
    "kvm-amd"
    "sg"
  ];
  boot.extraModulePackages = [ ];
  hardware.cpu.amd.updateMicrocode = true;

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;
  # networking.interfaces.enp1s0.useDHCP = lib.mkDefault true;
  networking.interfaces.enp6s0.wakeOnLan.enable = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  fileSystems = {
    "/mnt/windows" = {
      device = "/dev/disk/by-id/nvme-WD_BLACK_SN850X_2000GB_24123G800740_1-part3";
      fsType = "ntfs";
      mountPoint = "/mnt/windows";
      options = [
        "nofail"
        "noauto"
        "x-systemd.automount"
        "x-systemd.idle-timeout=60"
        "x-systemd.device-timeout=5s"
      ];
    };
    # ex-windows ssd, steam library only
    "/mnt/games" = {
      device = "/dev/disk/by-id/ata-Samsung_SSD_870_QVO_4TB_S5STNF0WB04702X-part2";
      fsType = "ntfs";
      options = [
        "uid=1000"
        "gid=100"
        "nofail"
        "x-systemd.automount"
        "x-systemd.device-timeout=5s"
      ];
    };
  };

  hostSpec.hyprlandMonitorConfig = builtins.readFile ./monitors.lua;

  services.corona-greeter = {
    settings.monitor = "DP-3";
    outputs = {
      HDMI-A-1.position = "0,0";
      DP-3.position = "1920,0";
      DP-2.position = "4480,0";
    };
  };

  services.tailscale = {
    useRoutingFeatures = "both";
    extraSetFlags = [
      "--advertise-routes=192.168.178.0/24"
    ];
  };
}
