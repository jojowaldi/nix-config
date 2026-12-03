{ pkgs, lib, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    # shortcut: 1.0.171 dropped the legacy module updater, so point bootstrap at the bundled modules; drop once nixpkgs fixes it
    (discord.override {
      unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          bi=$out/opt/Discord/resources/build_info.json
          ${lib.getExe jq} --arg m "$out/opt/Discord/modules" '. + {disableUpdater: true, localModulesRoot: $m}' $bi > bi.tmp
          mv bi.tmp $bi
        '';
      });
    })
    karere
    teamspeak6-client
    spotify
    inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
