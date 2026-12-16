{ ... }:
{
  flake.modules.nixos.mqttx =
    { config, ... }:
    {
      virtualisation.quadlet.containers.mqttx.containerConfig = {
        Image = "docker.io/emqx/mqttx-web:latest";
        PublishPort = [ "127.0.0.1:8089:80" ];
      };
      homelab.services.mqttx.traefik.service.port = 8089;
    };
}
