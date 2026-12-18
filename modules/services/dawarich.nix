{ ... }:
{
  flake.modules.nixos.dawarich =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/dawarich";
      network = "dawarich.network";
    in
    {

      homelab.postgresqlApps.dawarich = {
        database = "dawarich";
        environmentFile = hl.services.dawarich.envFile;
        passwordVariable = "DATABASE_PASSWORD";
        extensions = [ "postgis" ];
        databaseExtensions = [ "postgis" ];
        allowedNetworks = [ "10.90.1.0/24" ];
      };

      networking.firewall.interfaces.dawarich0.allowedTCPPorts = [ 5432 ];
      virtualisation.quadlet = {
        networks.dawarich.networkConfig = {
          NetworkName = "dawarich";
          Subnet = "10.90.1.0/24";
          Gateway = "10.90.1.1";
          InterfaceName = "dawarich0";
        };
        containers = {
          dawarich-redis.containerConfig = {
            Image = "docker.io/library/redis:7.0-alpine";
            Network = [ network ];
            NetworkAlias = [ "dawarich-redis" ];
            Volume = [ "${dataDir}/shared:/data" ];
          };

          dawarich = {
            containerConfig = {
              Image = "docker.io/freikin/dawarich:1.25.0";
              Network = [ network ];
              NetworkAlias = [ "dawarich" ];
              PublishPort = [ "127.0.0.1:7731:3000" ];
              Entrypoint = "web-entrypoint.sh";
              Exec = "bin/rails server -p 3000 -b ::";
              Volume = [
                "${dataDir}/public:/var/app/public"
                "${dataDir}/watched:/var/app/tmp/imports/watched"
              ];
              Environment = {
                RAILS_ENV = "production";
                REDIS_URL = "redis://dawarich-redis:6379";
                DATABASE_HOST = "host.containers.internal";
                DATABASE_USERNAME = "dawarich";
                DATABASE_NAME = "dawarich";
                SELF_HOSTED = "true";
                SIDEKIQ_EMBEDDED = "true";
                TIME_ZONE = hl.timeZone;
                APPLICATION_HOSTS = "dawarich.${hl.baseDomain},127.0.0.1";
                OIDC_ISSUER = hl.oidcUrl;
                OIDC_REDIRECT_URI = "https://dawarich.${hl.baseDomain}/users/auth/openid_connect/callback";
              };
            };
            serviceConfig = {
              EnvironmentFile = [ hl.services.dawarich.envFile ];
            };
            unitConfig = {
              After = [
                "postgresql.service"
                "dawarich-redis.service"
              ];
              Requires = [
                "postgresql.service"
                "dawarich-redis.service"
              ];
            };
          };
        };
      };

      systemd.tmpfiles.rules = [
        "d ${dataDir}/shared 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/public 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/watched 0775 ${hl.user.name} ${hl.group.name} - -"
      ];
      homelab.services.dawarich.traefik.service.port = 7731;
    };
}
