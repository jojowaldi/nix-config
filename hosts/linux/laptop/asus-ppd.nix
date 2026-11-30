{ config, pkgs, ... }:

let
  python = pkgs.python3.withPackages (p: [ p.dbus-fast ]);
  name = "org.freedesktop.UPower.PowerProfiles";
in
{
  # corona's power page only speaks power-profiles-daemon's D-Bus API; asus-ppd serves it from asusd
  assertions = [
    {
      assertion = !config.services.power-profiles-daemon.enable;
      message = "asus-ppd and power-profiles-daemon both claim ${name}";
    }
  ];

  users.users.asus-ppd = {
    isSystemUser = true;
    group = "asus-ppd";
    # asusd's D-Bus policy only answers adm, sudo, users, wheel and root
    extraGroups = [ "users" ];
  };
  users.groups.asus-ppd = { };

  services.dbus.packages = [
    (pkgs.writeTextDir "share/dbus-1/system.d/asus-ppd.conf" ''
      <!DOCTYPE busconfig PUBLIC "-//freedesktop//DTD D-BUS Bus Configuration 1.0//EN"
        "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
      <busconfig>
        <policy user="asus-ppd">
          <allow own="${name}"/>
        </policy>
        <policy group="users">
          <allow send_destination="${name}"/>
        </policy>
      </busconfig>
    '')
  ];

  systemd.services.asus-ppd = {
    description = "power-profiles-daemon D-Bus API backed by asusd";
    after = [ "asusd.service" ];
    bindsTo = [ "asusd.service" ];
    # multi-user.target starts it on switch/boot; asusd.service brings it back after asusd restarts
    wantedBy = [
      "multi-user.target"
      "asusd.service"
    ];
    serviceConfig = {
      ExecStart = "${python.interpreter} ${./asus-ppd.py}";
      User = "asus-ppd";
      Restart = "on-failure";
    };
  };
}
