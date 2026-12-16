{ ... }:
{
  flake.modules.nixos.tandoor =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/tandoor";
    in
    {
      homelab.postgresqlApps.tandoor.environmentFile = config.sops.templates.tandoor-env.path;
      virtualisation.quadlet.containers.tandoor = {
        containerConfig = {
          Image = "docker.io/vabene1111/recipes:latest";
          PublishPort = [ "127.0.0.1:33775:80" ];
          Volume = [
            "${dataDir}/staticfiles:/opt/recipes/staticfiles"
            "${dataDir}/mediafiles:/opt/recipes/mediafiles"
          ];
          Environment = {
            POSTGRES_USER = "tandoor";
            POSTGRES_DB = "tandoor";
            POSTGRES_HOST = "host.containers.internal";
            POSTGRES_PORT = "5432";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.tandoor-env.path ];
        };
        unitConfig = {
          After = [ "postgresql.service" ];
        };
      };
      systemd.tmpfiles.rules = [
        "d ${dataDir}/staticfiles 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/mediafiles 0775 ${hl.user.name} ${hl.group.name} - -"
      ];
      homelab.services.tandoor.traefik.service.port = 33775;
    };
}
