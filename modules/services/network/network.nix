{ config, pkgs, ... }:

{
  networking.hostName = config.hostSpec.hostname;
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 10823 ];
  networking.firewall.allowedUDPPorts = [ 10823 ];   
  #networking.firewall.package = pkgs.iptables-legacy;

  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [
      networkmanager-openvpn
    ];
  };

  # per-link DNS, so Tailscale's MagicDNS doesn't override VPN (WireGuard) DNS
  services.resolved.enable = true;

  systemd.services.NetworkManager-wait-online.enable = false;
  systemd.services.NetworkManager-wait-online-initrd.enable = false;
}
