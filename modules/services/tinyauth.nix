{ ... }:
{
  flake.modules.nixos.tinyauth =
    { config, ... }:
    {
      virtualisation.quadlet.containers.tinyauth = {
        containerConfig = {
          Image = "ghcr.io/steveiliop56/tinyauth:v4";
          PublishPort = [ "127.0.0.1:1412:3000" ];
          Environment = {
            APP_URL = "https://tinyauth.${config.homelab.baseDomain}";
            PROVIDERS_POCKETID_AUTH_URL = "${config.homelab.oidcUrl}/authorize";
            PROVIDERS_POCKETID_TOKEN_URL = "${config.homelab.oidcUrl}/api/oidc/token";
            PROVIDERS_POCKETID_USER_INFO_URL = "${config.homelab.oidcUrl}/api/oidc/userinfo";
            PROVIDERS_POCKETID_REDIRECT_URL = "https://tinyauth.${config.homelab.baseDomain}/api/oauth/callback/pocketid";
            PROVIDERS_POCKETID_SCOPES = "openid email profile groups";
            PROVIDERS_POCKETID_NAME = "Pocket ID";
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.tinyauth-env.path ];
      };
      homelab.services.tinyauth.traefik.service.port = 1412;
    };
}
