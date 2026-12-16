{ ... }:
{
  flake.modules.nixos.scanservjs =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/scanservjs";
    in
    {
      virtualisation.quadlet.containers.scanservjs.containerConfig = {
        Image = "docker.io/sbs20/scanservjs:latest";
        PublishPort = [ "127.0.0.1:8082:8080" ];
        Volume = [
          "/var/run/dbus:/var/run/dbus"
          "${dataDir}/config:/etc/scanservjs"
          "${dataDir}/scans:/var/lib/scanservjs/output"
        ];
      };
      systemd.tmpfiles.rules = [
        "d ${dataDir}/config 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/scans 0775 ${hl.user.name} ${hl.group.name} - -"
      ];
      homelab.services.scanservjs.traefik.service.port = 8082;
    };
}
