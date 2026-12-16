{ ... }:
{
  flake.modules.nixos.zerobyte =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/zerobyte";
    in
    {
      virtualisation.quadlet.containers.zerobyte.containerConfig = {
        Image = "ghcr.io/nicotsx/zerobyte:v0.17";
        PublishPort = [ "127.0.0.1:4096:4096" ];
        AddCapability = [ "SYS_ADMIN" ];
        AddDevice = [ "/dev/fuse:/dev/fuse" ];
        Volume = [
          "/etc/localtime:/etc/localtime:ro"
          "${dataDir}:/var/lib/zerobyte"
        ];
        Environment.TZ = hl.timeZone;
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.zerobyte.traefik.service.port = 4096;
    };
}
