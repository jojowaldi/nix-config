{
  pkgs,
  lib,
  isLinux,
  ...
}:

{
  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    initContent = ''
      if [[ $- == *i* ]]; then
        exec fish
      fi
    '';
  };

  home.sessionVariables = {
    LIBVIRT_DEFAULT_URI = "qemu:///system";
    LIBCLANG_PATH = "/run/current-system/sw/share/nix-ld/lib";
  }
  // (
    if isLinux then
      {
        CHROME_EXECUTABLE = "${pkgs.google-chrome}/bin/google-chrome-stable";
      }
    else
      { }
  );

  # nixpkgs rustup pins its store path into toolchain linker wrappers at install time;
  # repoint them on every switch so a GC of the old rustup doesn't break linking.
  home.activation.fixRustupLinkerWrappers = lib.mkIf isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      for f in "$HOME"/.rustup/toolchains/*/lib/rustlib/*/bin/gcc-ld/*; do
        [ -f "$f" ] || continue
        run ${pkgs.gnused}/bin/sed -i -E \
          's|/nix/store/[a-z0-9]+-rustup-[^/]+/nix-support/|${pkgs.rustup}/nix-support/|g' "$f"
      done
    ''
  );
}
