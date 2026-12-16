{ ... }:
{
  flake.modules.nixos.miniflux =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      homelab.postgresqlApps.miniflux.environmentFile = config.sops.templates.miniflux-env.path;
      virtualisation.quadlet.containers.miniflux = {
        containerConfig = {
          Image = "docker.io/miniflux/miniflux:2.3.2";
          PublishPort = [ "127.0.0.1:8081:8080" ];
          Environment = {
            RUN_MIGRATIONS = "1";
            BASE_URL = "https://miniflux.${hl.baseDomain}";
            DISABLE_LOCAL_AUTH = "1";
            OAUTH2_USER_CREATION = "1";
            OAUTH2_REDIRECT_URL = "https://miniflux.${hl.baseDomain}/oauth2/oidc/callback";
            OAUTH2_OIDC_PROVIDER_NAME = "Pocket-Id";
            OAUTH2_PROVIDER = "oidc";
            OAUTH2_OIDC_DISCOVERY_ENDPOINT = hl.oidcUrl;
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.miniflux-env.path ];
        };
        unitConfig = {
          After = [ "postgresql.service" ];
        };
      };
      homelab.services.miniflux.traefik.service.port = 8081;
    };
}
