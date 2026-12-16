{ ... }:
{
  flake.modules.nixos.error-pages =
    { config, ... }:
    {
      virtualisation.quadlet.containers.error-pages.containerConfig = {
        Image = "docker.io/tarampampam/error-pages:latest";
        PublishPort = [ "127.0.0.1:8098:8080" ];
        Exec = "--log-level=warn serve";
        Environment.TEMPLATE_NAME = "cats";
      };
      homelab.services.error-pages.traefik.service.port = 8098;
    };
}
