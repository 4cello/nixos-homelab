{ ... }:
{
  flake.modules.nixos.dashy =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/dashy";
      version = "4.10.4";
    in
    {
      virtualisation.quadlet.containers.dashy.containerConfig = {
        Image = "docker.io/lissy93/dashy:${version}";
        PublishPort = [ "127.0.0.1:33431:8080" ];
        Volume = [ "${dataDir}:/app/user-data" ];
        Environment = {
          NODE_ENV = "production";
          UID = "1000";
          GID = "1000";
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.dashy.traefik.service.port = 33431;
    };
}
