{ ... }:
{
  flake.modules.nixos.everything-presence =
    { config, ... }:
    {
      virtualisation.quadlet.containers.everything-presence = {
        containerConfig = {
          Image = "docker.io/everythingsmarthome/everything-presence-mmwave-configurator:latest";
          Network = [ "homeassistant.network" ];
          NetworkAlias = [ "everything-presence" ];
          PublishPort = [ "127.0.0.1:8099:8099" ];
          Environment.HA_BASE_URL = "http://homeassistant:8123";
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.everything-presence-env.path ];
      };
      homelab.services.everything-presence.traefik.service.port = 8099;
    };
}
