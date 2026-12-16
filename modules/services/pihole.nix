{ ... }:
{
  flake.modules.nixos.pihole =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/pihole";
    in
    {
      virtualisation.quadlet.containers.pihole = {
        containerConfig = {
          Image = "docker.io/pihole/pihole:latest";
          PublishPort = [
            "53:53/tcp"
            "53:53/udp"
            "67:67/udp"
            "127.0.0.1:8089:80/tcp"
          ];
          Volume = [ "${dataDir}:/etc/pihole" ];
          AddCapability = [ "NET_ADMIN" ];
          Environment.TZ = hl.timeZone;
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.pihole-env.path ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.pihole.traefik.service.port = 8089;
    };
}
