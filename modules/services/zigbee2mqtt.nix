{ ... }:
{
  flake.modules.nixos.zigbee2mqtt =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/zigbee2mqtt";
    in
    {
      virtualisation.quadlet.containers.zigbee2mqtt.containerConfig = {
        Image = "docker.io/koenkk/zigbee2mqtt:latest";
        PublishPort = [ "127.0.0.1:33144:8080" ];
        Volume = [
          "${dataDir}:/app/data"
          "/run/udev:/run/udev:ro"
        ];
        AddDevice = [ "/dev/zigbee:/dev/zigbee" ];
        Environment.TZ = hl.timeZone;
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.zigbee2mqtt.traefik.service.port = 33144;
    };
}
