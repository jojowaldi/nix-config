{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    discord
    karere
    teamspeak6-client
    spotify
    inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
