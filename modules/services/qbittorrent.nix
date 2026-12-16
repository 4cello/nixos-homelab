{ ... }:
{
  flake.modules.nixos.qbittorrent =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/qbittorrent";
    in
    {
      virtualisation.quadlet.containers.qbittorrent = {
        containerConfig = {
          Image = "lscr.io/linuxserver/qbittorrent:latest";
          Network = "container:systemd-gluetun";
          Volume = [
            "${dataDir}:/config"
            "${hl.mounts.merged}/torrents:/downloads"
            "${hl.mounts.merged}/watch:/watch"
          ];
          Environment = {
            PUID = toString hl.user.id;
            PGID = toString hl.group.id;
            UMASK = "002";
            TZ = hl.timeZone;
            WEBUI_PORT = "8080";
            DOCKER_MODS = "ghcr.io/vuetorrent/vuetorrent-lsio-mod:latest";
            TP_THEME = "dark";
          };
        };
        unitConfig = {
          After = [ "gluetun.service" ];
          Requires = [ "gluetun.service" ];
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.qbittorrent.traefik.service.port = 8080;
    };
}
