{ ... }:
{
  flake.modules.nixos.garage =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/garage";
      network = "garage.network";
    in
    {
      virtualisation.quadlet.networks.garage.networkConfig.NetworkName = "garage";

      virtualisation.quadlet.containers.garage = {
        containerConfig = {
          Image = "docker.io/dxflrs/garage:v2.0.0";
          Network = [ network ];
          NetworkAlias = [ "garage" ];
          PublishPort = [
            "3900:3900"
            "3902:3902"
            "127.0.0.1:3903:3903"
          ];
          Volume = [
            "${dataDir}/config.toml:/etc/garage.toml:ro"
            "${dataDir}/meta:/var/lib/garage/meta"
            "${dataDir}/data:/var/lib/garage/data"
          ];
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.garage-env.path ];
      };
      virtualisation.quadlet.containers.garage-webui = {
        containerConfig = {
          Image = "docker.io/khairul169/garage-webui:latest";
          Network = [ network ];
          NetworkAlias = [ "garage-webui" ];
          PublishPort = [ "127.0.0.1:3909:3909" ];
          Volume = [ "${dataDir}/config.toml:/etc/garage.toml:ro" ];
          Environment = {
            API_BASE_URL = "http://garage:3903";
            S3_ENDPOINT_URL = "http://garage:3900";
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.garage-env.path ];
      };
      systemd.tmpfiles.rules = [
        "d ${dataDir}/meta 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/data 0775 ${hl.user.name} ${hl.group.name} - -"
      ];
      homelab.services.garage-webui.traefik.service.port = 3909;
    };
}
