{ ... }:
{
  flake.modules.nixos.pokelabels =
    { config, ... }:
    {
      homelab.postgresqlApps.pokelabels = {
        database = "labeldb";
        user = "labeluser";
        environmentFile = config.sops.templates.pokelabels-env.path;
        passwordVariable = "LABEL_DB_PASSWORD";
      };
      virtualisation.quadlet.containers.pokelabels = {
        containerConfig = {
          Image = "ghcr.io/4cello/materiallabels:main";
          PublishPort = [ "127.0.0.1:7784:3000" ];
          Environment.LABEL_DB_HOST = "host.containers.internal";
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.pokelabels-env.path ];
        };
        unitConfig = {
          After = [ "postgresql.service" ];
        };
      };
      homelab.services.pokelabels = {
        # TODO: CC URL
        traefik.service.port = 7784;
      };
    };
}
