{ config, ... }:

{
  flake.modules.nixos.apps = {
    # Also opens LocalSend's port (53317) in the firewall.
    programs.localsend.enable = true;

    home-manager.sharedModules = [ config.flake.modules.homeManager.apps ];
  };

  flake.modules.homeManager.apps =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        mpv
        imv
        # Only the PDF plugin: the comic book one would become the default app for 7z, rar and tar archives.
        (zathura.override { plugins = [ zathuraPkgs.zathura_pdf_mupdf ]; })
        local.claude-desktop
      ];

      # Chromium claims these types too and wins without an explicit default.
      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "application/pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
          "image/gif" = [ "imv-dir.desktop" ];
          "image/jpeg" = [ "imv-dir.desktop" ];
          "image/png" = [ "imv-dir.desktop" ];
          "image/webp" = [ "imv-dir.desktop" ];
        };
      };
    };
}
