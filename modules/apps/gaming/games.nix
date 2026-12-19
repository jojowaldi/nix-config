{
  pkgs,
  inputs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    heroic
    epic-games-launcher
    #r2modman
    wine
    winetricks
    gamemode
    # chiaki-ng # broken: nanopb-generator wrapper breaks build (nixpkgs), re-enable after fix

    inputs.proton.packages.${stdenv.hostPlatform.system}.default
  ];

  # chiaki-ng PS5 discovery replies (broadcast, not matched by conntrack)
  networking.firewall.allowedUDPPorts = [ 9302 9303 ];
}
