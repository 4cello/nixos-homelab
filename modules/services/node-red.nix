{ ... }:
{
  flake.modules.nixos.node-red =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/node-red";
    in
    {
      virtualisation.quadlet.containers.node-red.containerConfig = {
        Image = "docker.io/nodered/node-red:latest";
        PublishPort = [ "127.0.0.1:1880:1880" ];
        Volume = [ "${dataDir}:/data" ];
        User = "1000:1000";
        Environment.TZ = hl.timeZone;
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 1000 1000 - -" ];
      homelab.services.node-red.traefik.service.port = 1880;
    };
}
