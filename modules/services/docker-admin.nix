{ ... }:
{
  flake.modules.nixos.docker-admin =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/docker-admin";
      podmanSocket = "/run/podman/podman.sock";
      adminNetwork = "docker-proxy.network";
      socketProxyEnvironment = {
        EVENTS = "1";
        PING = "1";
        VERSION = "1";
        AUTH = "0";
        SECRETS = "0";
        POST = "1";
        BUILD = "0";
        COMMIT = "0";
        CONFIGS = "0";
        CONTAINERS = "1";
        DISTRIBUTION = "0";
        EXEC = "1";
        IMAGES = "1";
        INFO = "1";
        NETWORKS = "1";
        NODES = "0";
        PLUGINS = "0";
        SERVICES = "0";
        SESSION = "0";
        SWARM = "0";
        SYSTEM = "0";
        TASKS = "0";
        VOLUMES = "1";
      };
    in
    {
      virtualisation.quadlet.networks.docker-proxy.networkConfig.NetworkName = "docker-proxy";

      virtualisation.quadlet.containers.socket-proxy.containerConfig = {
        Image = "docker.io/tecnativa/docker-socket-proxy:latest";
        Network = [ adminNetwork ];
        NetworkAlias = [ "proxy" ];
        Volume = [ "${podmanSocket}:/var/run/docker.sock" ];
        Environment = socketProxyEnvironment;
      };
      virtualisation.quadlet.containers.socket-proxy.unitConfig = {
        After = [ "podman.socket" ];
        Requires = [ "podman.socket" ];
      };

      virtualisation.quadlet.containers.arcane = {
        containerConfig = {
          Image = "ghcr.io/getarcaneapp/manager:latest";
          Network = [ adminNetwork ];
          PublishPort = [ "127.0.0.1:3552:3552" ];
          Volume = [ "${dataDir}/arcane:/app/data" ];
          Environment = {
            PUID = "1000";
            PGID = "1000";
            DOCKER_HOST = "tcp://proxy:2375";
            AUTH_LOCAL_ENABLED = "false";
            OIDC_ENABLED = "true";
            OIDC_PROVIDER_NAME = "Pocket-ID";
            OIDC_SCOPES = "openid email profile groups";
            OIDC_ROLE_MAPPINGS = "[{\"claimValue\":\"admins\",\"roleId\":\"role_admin\"}]";
            OIDC_ISSUER_URL = hl.oidcUrl;
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.docker-admin-env.path ];
        };
        unitConfig = {
          After = [ "socket-proxy.service" ];
          Requires = [ "socket-proxy.service" ];
        };
      };

      virtualisation.quadlet.containers.dozzle-agent.containerConfig = {
        Image = "docker.io/amir20/dozzle:latest";
        PublishPort = [ "7007:7007" ];
        Volume = [ "${podmanSocket}:/var/run/docker.sock" ];
        Exec = "agent";
      };
      virtualisation.quadlet.containers.dozzle-agent.unitConfig = {
        After = [ "podman.socket" ];
        Requires = [ "podman.socket" ];
      };

      virtualisation.quadlet.containers.whatsupdocker = {
        containerConfig = {
          Image = "docker.io/fmartinou/whats-up-docker:latest";
          PublishPort = [ "127.0.0.1:3001:3000" ];
          Volume = [ "${podmanSocket}:/var/run/docker.sock" ];
        };
        unitConfig = {
          After = [ "podman.socket" ];
          Requires = [ "podman.socket" ];
        };
      };

      virtualisation.quadlet.containers.dozzle.containerConfig = {
        Image = "docker.io/amir20/dozzle:latest";
        PublishPort = [ "127.0.0.1:8080:8080" ];
        Volume = [ "${podmanSocket}:/var/run/docker.sock" ];
        Environment.DOZZLE_REMOTE_AGENT = "192.168.1.2:7007";
      };
      virtualisation.quadlet.containers.dozzle.unitConfig = {
        After = [ "podman.socket" ];
        Requires = [ "podman.socket" ];
      };

      virtualisation.quadlet.containers.diun = {
        containerConfig = {
          Image = "ghcr.io/crazymax/diun:latest";
          Exec = "serve";
          Volume = [
            "${dataDir}/diun:/data"
            "${podmanSocket}:/var/run/docker.sock"
          ];
          Environment = {
            TZ = hl.timeZone;
            DIUN_WATCH_WORKERS = "20";
            DIUN_WATCH_SCHEDULE = "34 2 * * *";
            DIUN_WATCH_JITTER = "30s";
            DIUN_PROVIDERS_DOCKER = "true";
            DIUN_PROVIDERS_DOCKER_WATCHBYDEFAULT = "true";
            DIUN_NOTIF_MQTT_HOST = "emqx";
            DIUN_NOTIF_MQTT_CLIENT = "diun";
            DIUN_NOTIF_MQTT_TOPIC = "diun/";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.docker-admin-env.path ];
        };
        unitConfig = {
          After = [ "podman.socket" ];
          Requires = [ "podman.socket" ];
        };
      };

      systemd.tmpfiles.rules = [
        "d ${dataDir}/arcane 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/diun 0775 ${hl.user.name} ${hl.group.name} - -"
      ];
      homelab.services = {
        arcane.traefik.service.port = 3552;
        whatsupdocker.traefik.service.port = 3001;
        dozzle.traefik.service.port = 8080;
      };
    };
}
