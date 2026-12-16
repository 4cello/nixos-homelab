{ ... }:
{
  flake.modules.nixos.komodo =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/komodo";
      podmanSocket = "/run/podman/podman.sock";
      network = "podman";
    in
    {
      virtualisation.quadlet.containers.komodo-mongo = {
        containerConfig = {
          Image = "docker.io/library/mongo:latest";
          Network = [ network ];
          NetworkAlias = [ "mongo" ];
          Exec = "--quiet --wiredTigerCacheSizeGB 0.25";
          Volume = [
            "${dataDir}/db:/data/db"
            "${dataDir}/configdb:/data/configdb"
          ];
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.komodo-env.path ];
      };

      virtualisation.quadlet.containers.komodo = {
        containerConfig = {
          Image = "ghcr.io/moghtech/komodo-core:latest";
          Network = [ network ];
          PublishPort = [ "127.0.0.1:9120:9120" ];
          Volume = [ "${dataDir}/backups:/backups" ];
          Environment = {
            KOMODO_DATABASE_ADDRESS = "mongo:27017";
            KOMODO_FIRST_SERVER = "https://periphery:8120";
            KOMODO_FIRST_SERVER_NAME = config.networking.hostName;
            KOMODO_OIDC_PROVIDER = hl.oidcUrl;
            DOCKER_SOCKET = podmanSocket;
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.komodo-env.path ];
        };
        unitConfig = {
          After = [ "komodo-mongo.service" ];
          Requires = [ "komodo-mongo.service" ];
        };
      };

      virtualisation.quadlet.containers.komodo-periphery = {
        containerConfig = {
          Image = "ghcr.io/moghtech/komodo-periphery:latest";
          Network = [ network ];
          NetworkAlias = [ "periphery" ];
          PublishPort = [ "8120:8120" ];
          Volume = [
            "${podmanSocket}:/var/run/docker.sock"
            "/proc:/proc"
            "/etc/komodo:/etc/komodo"
          ];
          Environment.DOCKER_SOCKET = podmanSocket;
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.komodo-env.path ];
        };
        unitConfig = {
          After = [ "podman.socket" ];
          Requires = [ "podman.socket" ];
        };
      };

      virtualisation.quadlet.containers.renovate = {
        containerConfig = {
          Image = "docker.io/renovate/renovate:42";
          Environment = {
            LOG_LEVEL = "warn";
            RENOVATE_PLATFORM = "forgejo";
            RENOVATE_ENDPOINT = "https://forgejo.${hl.baseDomain}";
            # TODO: author
            RENOVATE_GIT_AUTHOR = "Renovate Bot <renovate@>";
            RENOVATE_AUTODISCOVER = "true";
            ASSIGNEE_USER = "jg";
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.komodo-env.path ];
      };

      systemd.tmpfiles.rules = [
        "d ${dataDir}/db 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/configdb 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/backups 0775 ${hl.user.name} ${hl.group.name} - -"
        "d /etc/komodo 0755 root root - -"
      ];
      homelab.services.komodo.traefik.service.port = 9120;
    };
}
