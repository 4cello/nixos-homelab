{ ... }:
{
  flake.modules.nixos.music-assistant =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/music-assistant";
    in
    {
      virtualisation.quadlet.containers.music-assistant.containerConfig = {
        Image = "ghcr.io/music-assistant/server:latest";
        Network = "host";
        Volume = [ "${dataDir}:/data" ];
        Environment.LOG_LEVEL = "info";
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.music-assistant.traefik.service.port = 8095;
    };
}
