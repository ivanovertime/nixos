{ pkgs, ... }:

{
  home.packages = [ pkgs.rclone ];

  # Google Drive at ~/Drive. The OAuth token is a secret, so the remote lives
  # outside the flake: after rebuild run `rclone config` once and create a
  # remote named `gdrive` (type drive). Until that file exists this unit stays
  # inactive instead of failing at every login.
  systemd.user.services.gdrive-mount = {
    Unit = {
      Description = "Google Drive (rclone FUSE mount)";
      ConditionPathExists = "%h/.config/rclone/rclone.conf";
    };

    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/Drive";
      ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: %h/Drive --vfs-cache-mode writes --dir-cache-time 12h";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install.WantedBy = [ "default.target" ];
  };
}
