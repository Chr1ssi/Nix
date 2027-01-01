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
        local.claude-desktop
      ];

      # Chromium claims these types too and wins without an explicit default.
      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "image/gif" = [ "imv-dir.desktop" ];
          "image/jpeg" = [ "imv-dir.desktop" ];
          "image/png" = [ "imv-dir.desktop" ];
          "image/webp" = [ "imv-dir.desktop" ];
        };
      };
    };
}
