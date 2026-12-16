{ ... }:
{
  flake.modules.nixos.mainsail =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/3dprinting";
    in
    {
      virtualisation.quadlet.containers.mainsail.containerConfig = {
        Image = "ghcr.io/mainsail-crew/mainsail:sha-ab186f3";
        PublishPort = [ "127.0.0.1:33824:80" ];
        Volume = [ "${dataDir}/mainsail/config.json:/usr/share/nginx/html/config.json:ro" ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir}/mainsail 0755 root root - -" ];
      homelab.services.mainsail.traefik.service.port = 33824;
    };
}
