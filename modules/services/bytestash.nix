{ ... }:
{
  flake.modules.nixos.bytestash =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/bytestash";
    in
    {
      virtualisation.quadlet.containers.bytestash = {
        containerConfig = {
          Image = "ghcr.io/jordan-dalby/bytestash:latest";
          PublishPort = [ "127.0.0.1:33500:5000" ];
          Volume = [ "${dataDir}:/data/snippets" ];
          Environment = {
            TOKEN_EXPIRY = "24h";
            DISABLE_ACCOUNTS = "false";
            DISABLE_INTERNAL_ACCOUNTS = "true";
            OIDC_ENABLED = "true";
            OIDC_DISPLAY_NAME = "Pocket ID";
            OIDC_ISSUER_URL = hl.oidcUrl;
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.bytestash-env.path ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.bytestash.traefik.service.port = 33500;
    };
}
