{
  config,
  lib,
  ...
}:

{
  systemd.tmpfiles.rules = lib.mkIf (!(config.eac.isEacSystem or false)) [
    "L+ /usr/local/bin - - - - /run/current-system/sw/bin/"
  ];

  system.stateVersion = "26.05";
}
