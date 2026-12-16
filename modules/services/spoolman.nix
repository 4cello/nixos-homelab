{ ... }:
{
  flake.modules.nixos.spoolman =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/spoolman";
    in
    {
      virtualisation.quadlet.containers.spoolman.containerConfig = {
        Image = "docker.io/donkieyo/spoolman:latest";
        PublishPort = [ "127.0.0.1:33825:8000" ];
        Volume = [ "${dataDir}:/home/app/.local/share/spoolman" ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.spoolman.traefik.service.port = 33825;
    };
}
