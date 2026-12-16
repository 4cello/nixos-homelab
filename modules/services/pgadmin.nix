{ ... }:
{
  flake.modules.nixos.pgadmin =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/pgadmin";
    in
    {
      virtualisation.quadlet.containers.pgadmin = {
        containerConfig = {
          Image = "docker.io/dpage/pgadmin4:latest";
          PublishPort = [ "127.0.0.1:8085:80" ];
          Volume = [ "${dataDir}:/var/lib/pgadmin" ];
          Environment = {
            PGADMIN_CONFIG_AUTHENTICATION_SOURCES = "['oauth2', 'internal']";
            PGADMIN_CONFIG_OAUTH2_AUTO_CREATE_USER = "True";
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.pgadmin-env.path ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0770 5050 5050 - -" ];
      homelab.services.pgadmin.traefik.service.port = 8085;
    };
}
