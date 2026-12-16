{ ... }:
{
  flake.modules.nixos.owncast =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/owncast";
    in
    {
      virtualisation.quadlet.containers.owncast.containerConfig = {
        Image = "docker.io/owncast/owncast:latest";
        PublishPort = [
          "127.0.0.1:8088:8080"
          "1935:1935"
        ];
        Volume = [ "${dataDir}:/app/data" ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.owncast.traefik.service.port = 8088;
    };
}
