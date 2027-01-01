{ ... }:

{
  flake.modules.homeManager.icloud-drive =
    { config, pkgs, ... }:

    let
      mountPoint = "${config.home.homeDirectory}/iCloud";
      # Written by `rclone config`, which also keeps Apple's session tokens in it: it must stay writable
      # and out of the Nix store.
      rcloneConfig = "${config.xdg.configHome}/rclone/rclone.conf";
      # The setuid wrapper: the one in the store may not mount for a user.
      fusermount = "/run/wrappers/bin/fusermount3";
    in
    {
      home.packages = [ pkgs.rclone ];

      systemd.user.services.icloud-drive = {
        Unit = {
          Description = "iCloud Drive (rclone)";
          # Skipped until the account is set up.
          ConditionPathExists = rcloneConfig;
          # Apple's session expires after 30 days: give up then instead of retrying the login forever.
          StartLimitIntervalSec = "10min";
          StartLimitBurst = 5;
        };
        Service = {
          Type = "notify";
          Environment = [ "PATH=/run/wrappers/bin" ];
          ExecStartPre = [
            # A crashed rclone leaves a dead mount behind, which blocks the next one.
            "-${fusermount} -uzq ${mountPoint}"
            "${pkgs.coreutils}/bin/mkdir -p ${mountPoint}"
          ];
          ExecStart = "${pkgs.rclone}/bin/rclone mount icloud: ${mountPoint} --config ${rcloneConfig} --vfs-cache-mode full --vfs-cache-max-size 5G";
          # rclone's exit code after a clean unmount on SIGTERM.
          SuccessExitStatus = 143;
          Restart = "on-failure";
          RestartSec = 30;
        };
        Install.WantedBy = [ "default.target" ];
      };
    };
}
