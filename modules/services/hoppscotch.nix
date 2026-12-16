{ ... }:
{
  flake.modules.nixos.hoppscotch =
    { config, ... }:
    {
      homelab.postgresqlApps.hoppscotch.environmentFile = config.sops.templates.hoppscotch-env.path;

      virtualisation.quadlet.containers.hoppscotch.containerConfig = {
        Image = "docker.io/hoppscotch/hoppscotch:latest";
        PublishPort = [ "127.0.0.1:33512:80" ];
      };
      virtualisation.quadlet.containers.hoppscotch.serviceConfig.EnvironmentFile = [
        config.sops.templates.hoppscotch-env.path
      ];
      virtualisation.quadlet.containers.hoppscotch.unitConfig = {
        After = [ "postgresql.service" ];
      };
      homelab.services.hoppscotch.traefik.service.port = 33512;
    };
}
