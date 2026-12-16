{ ... }:
{
  flake.modules.nixos.audiobookshelf =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/audiobookshelf";
      version = "2.39.0";
    in
    {
      virtualisation.quadlet.containers.audiobookshelf.containerConfig = {
        Image = "ghcr.io/advplyr/audiobookshelf:${version}";
        PublishPort = [ "127.0.0.1:13380:80" ];
        Volume = [
          "${dataDir}/config:/config"
          "${hl.mounts.merged}/media/audiobooks:/audiobooks"
          "${hl.mounts.merged}/media/podcasts:/podcasts"
          "${hl.mounts.config}/abs_metadata:/metadata"
        ];
        Environment.TZ = hl.timeZone;
      };
      systemd.tmpfiles.rules = [ "d ${dataDir}/config 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.audiobookshelf.traefik.service.port = 13380;
    };
}
