{ ... }:
let
  name = "changedetection";
  serviceName = "${name}-io";
in
{
  flake.modules.nixos."${name}" =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      services.${serviceName} = {
        enable = true;
        # user = hl.user.name;
        # group = hl.group.name;
        behindProxy = true;
      };

      homelab.services."${name}" = {
        traefik.service.port = config.services.${serviceName}.port;
        traefik.middlewares = [ "tinyauth" ];
      };
    };
}
