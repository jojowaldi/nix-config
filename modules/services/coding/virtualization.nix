{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    virt-manager
    libvirt
    virt-manager
    qemu
    quickemu
    uefi-run
    swtpm
  ];

  boot.kernelParams = [ "kvm.enable_virt_at_load=0" ];

  virtualisation.libvirtd = {
    allowedBridges = [
      "nm-bridge"
      "virbr0"
    ];
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
      vhostUserPackages = [ pkgs.virtiofsd ];
    };
  };
  environment.variables = {
    LIBVIRT_DEFAULT_URI = "qemu:///system";
  };
  networking.firewall.trustedInterfaces = [ "virbr0" ];

  # shortcut: nixpkgs virtualbox-host module passes `virtualbox` but kernel module now takes
  # `virtualboxHardened`; remove once upstream module/package agree again
  nixpkgs.overlays = [
    (final: prev: {
      linuxPackages_latest = prev.linuxPackages_latest.extend (
        kfinal: kprev: {
          virtualbox = kprev.virtualbox // {
            override =
              args:
              kprev.virtualbox.override (
                removeAttrs args [ "virtualbox" ] // { virtualboxHardened = args.virtualbox; }
              );
          };
        }
      );
    })
  ];

  virtualisation.virtualbox = {
    host = {
      enable = true;
      enableExtensionPack = true;
    };
  };

  virtualisation.waydroid.enable = true;

  boot.binfmt.emulatedSystems = [
    "aarch64-linux"
  ];
}
