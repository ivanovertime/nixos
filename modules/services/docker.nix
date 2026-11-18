{ ... }:

{
  virtualisation.docker = {
    enable = true;

    # weekly `docker system prune --all` for anything unused for a week:
    # stopped containers, unused images, networks, build cache.
    # Volumes are never pruned — they hold dev databases.
    autoPrune = {
      enable = true;
      dates = "weekly";
      flags = [
        "--all"
        "--filter"
        "until=168h"
      ];
    };

    # journald logs container stderr at priority err, burying real system
    # errors under app output; `docker logs` works the same with local
    daemon.settings.log-driver = "local";
  };
}
