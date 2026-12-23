{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    darktable
    drawio
    gimp
  ];
}
