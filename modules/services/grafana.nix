{ ... }:
{
  flake.modules.nixos.grafana =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/grafana";
    in
    {
      virtualisation.quadlet.containers.grafana.containerConfig = {
        Image = "docker.io/grafana/grafana:13.3.3";
        PublishPort = [ "127.0.0.1:3300:3000" ];
        Volume = [ "${dataDir}:/var/lib/grafana" ];
        User = "1000";
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 1000 ${hl.group.name} - -" ];
      homelab.services.grafana.traefik.service.port = 3300;
    };
}
