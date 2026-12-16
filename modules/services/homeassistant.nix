{ ... }:
{
  flake.modules.nixos.homeassistant =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/homeassistant";
      network = "homeassistant.network";
    in
    {
      virtualisation.quadlet.networks.homeassistant.networkConfig.NetworkName = "homeassistant";

      virtualisation.quadlet.containers.homeassistant.containerConfig = {
        Image = "ghcr.io/home-assistant/home-assistant:2026.12.2";
        Network = [ network ];
        NetworkAlias = [ "homeassistant" ];
        PublishPort = [
          "8123:8123"
          "5683:5683/udp"
        ];
        Volume = [ "${dataDir}:/config" ];
        Environment.TZ = hl.timeZone;
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.homeassistant.traefik.service.port = 8123;
    };
}
