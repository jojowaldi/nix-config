{ pkgs, lib, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  services.logind.settings.Login = {
    HandleLidSwitch = lib.mkDefault "suspend";
    HandleLidSwitchDocked = lib.mkDefault "ignore";
    HandleLidSwitchExternalPower = lib.mkDefault "suspend";
  };

  boot = {
    consoleLogLevel = 3;
    initrd = {
      systemd.tpm2.enable = true;
    };
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
      # Ugreen USB enclosure (Realtek RTL9210): force usb-storage instead of UAS
      "usb-storage.quirks=0bda:9210:u"
    ];
  };
}
