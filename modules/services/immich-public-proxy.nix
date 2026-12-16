{ ... }:
{
  flake.modules.nixos.immich-public-proxy =
    { config, ... }:
    {
      virtualisation.quadlet.containers.immich-public-proxy.containerConfig = {
        Image = "docker.io/alangrainger/immich-public-proxy:latest";
        Network = "host";
        Environment.IMMICH_URL = "http://127.0.0.1:${toString config.services.immich.port}";
      };
      homelab.services.immich-public-proxy = {
        url = [
          # TODO: immich.cc, photos.0xg
        ];
        traefik.service.port = 3000;
      };
    };
}
