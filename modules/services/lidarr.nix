{ ... }:
{
  flake.modules.nixos.lidarr =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/lidarr";
    in
    {
      virtualisation.quadlet.containers.lidarr.containerConfig = {
        Image = "lscr.io/linuxserver/lidarr:latest";
        PublishPort = [ "127.0.0.1:8686:8686" ];
        Volume = [
          "${dataDir}:/config"
          "${hl.mounts.merged}:/data"
        ];
        Environment = {
          PUID = toString hl.user.id;
          PGID = toString hl.group.id;
          TZ = hl.timeZone;
          DOCKER_MODS = "ghcr.io/gilbn/theme.park:lidarr";
          TP_THEME = "dark";
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.lidarr.traefik.service.port = 8686;
    };
}
