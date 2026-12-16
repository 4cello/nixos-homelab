{ ... }:
{
  flake.modules.nixos.pocket-id =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/pocket-id";
    in
    {
      virtualisation.quadlet.containers.pocket-id = {
        containerConfig = {
          Image = "ghcr.io/pocket-id/pocket-id:v2";
          PublishPort = [ "127.0.0.1:1411:1411" ];
          Volume = [ "${dataDir}:/app/data" ];
          Environment = {
            APP_URL = hl.oidcUrl;
            PUID = "1000";
            PGID = "1000";
            TRUST_PROXY = "true";
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.pocket-id-env.path ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0770 1000 1000 - -" ];
      homelab.services.pocket-id.traefik.service.port = 1411;
    };
}
