{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    comfy-desktop
    lmstudio
  ];

  services.ollama = {
    enable = true;
    # shortcut: nixpkgs ollama-cuda misses nvml.h (cuda_nvml_dev); drop once upstream adds it
    package = pkgs.ollama-cuda.overrideAttrs (old: {
      buildInputs = old.buildInputs ++ [ pkgs.cudaPackages.cuda_nvml_dev ];
    });
    openFirewall = true;
    host = "0.0.0.0";
  };

  networking.firewall.allowedTCPPorts = [ 1234 ]; # lmstudio server
}
