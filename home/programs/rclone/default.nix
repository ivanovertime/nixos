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
      # full cache so re-reads (video scrubbing, repeated searches) hit local
      # disk instead of streaming from Drive; the caps bound ~/.cache growth
      ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: %h/Drive --vfs-cache-mode full --vfs-cache-max-size 10G --vfs-cache-max-age 168h --dir-cache-time 12h";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install.WantedBy = [ "default.target" ];
  };
}
