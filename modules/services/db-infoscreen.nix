{ ... }:
{
  flake.modules.nixos.db-infoscreen =
    { config, ... }:
    {
      virtualisation.quadlet.containers.db-infoscreen.containerConfig = {
        Image = "docker.io/derfnull/db-fakedisplay:latest";
        PublishPort = [ "127.0.0.1:8092:8092" ];
      };
      homelab.services.db-infoscreen.traefik.service.port = 8092;
    };
}
