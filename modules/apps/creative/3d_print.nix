{ pkgsUnstableNoCuda, ... }:

{
  environment.systemPackages = with pkgsUnstableNoCuda; [
    freecad
    # WebKitGTK dmabuf renderer crashes on Hyprland: "Error 71 (Protocol error)"
    (symlinkJoin {
      name = "orca-slicer";
      paths = [ orca-slicer ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/orca-slicer --set WEBKIT_DISABLE_DMABUF_RENDERER 1
      '';
    })
  ];
}
