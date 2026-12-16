{ ... }:
{
  flake.modules.nixos.gluetun =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/gluetun";
    in
    {
      virtualisation.quadlet.containers.gluetun = {
        containerConfig = {
          Image = "docker.io/qmcgaw/gluetun:latest";
          AddCapability = [ "NET_ADMIN" ];
          AddDevice = [ "/dev/net/tun:/dev/net/tun" ];
          PublishPort = [
            "8888:8888/tcp"
            "8388:8388/tcp"
            "8388:8388/udp"
            "8080:8080/tcp"
            "6881:6881/tcp"
            "6881:6881/udp"
          ];
          Volume = [ "${dataDir}:/gluetun" ];
          Environment = {
            PUID = toString hl.user.id;
            PGID = toString hl.group.id;
            TZ = hl.timeZone;
            HTTPPROXY = "on";
            SHADOWSOCKS = "on";
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.arrs-vpn-env.path ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
    };
}
