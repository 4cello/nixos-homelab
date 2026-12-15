{ ... }:
let
  name = "homebox";
  version = "0.27.1";
in
{
  flake.modules.nixos."${name}" =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/${name}";
    in
    {
      virtualisation.quadlet.containers.${name} = {
        containerConfig = {
          Image = "ghcr.io/sysadminsmedia/homebox:${version}";
          PublishPort = [ "127.0.0.1:7745:7745" ];
          Volume = [ "${dataDir}:/data" ];
          EnvironmentFile = config.homelab.services.${name}.envFile;
          Environment = {
            HBOX_LOG_LEVEL = "info";
            HBOX_LOG_FORMAT = "text";
            HBOX_WEB_MAX_UPLOAD_SIZE = "10";
            HBOX_OPTIONS_ALLOW_REGISTRATION = "false";
            HBOX_SWAGGER_HOST = "7745";
          };
        };
      };

      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];

      homelab.services.${name}.traefik.service.port = 7745;
    };
}
