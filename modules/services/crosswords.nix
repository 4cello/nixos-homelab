{ ... }:
{
  flake.modules.nixos.crosswords =
    { config, ... }:
    {
      homelab.postgresqlApps.crosswords = {
        environmentFile = config.sops.templates.crosswords-env.path;
        passwordVariable = "PGPASSWORD";
      };
      virtualisation.quadlet.containers.crosswords = {
        containerConfig = {
          Image = "ghcr.io/4cello/crossword-webapp:main";
          PublishPort = [ "127.0.0.1:7783:8080" ];
          Environment = {
            PGHOST = "host.containers.internal";
            PGUSER = "crosswords";
            PGDATABASE = "crosswords";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.crosswords-env.path ];
        };
        unitConfig = {
          After = [ "postgresql.service" ];
        };
      };
      homelab.services.crosswords = {
        # TODO: CC URL
        traefik.service.port = 7783;
      };
    };
}
