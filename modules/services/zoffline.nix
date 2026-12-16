{ ... }:
{
  flake.modules.nixos.zoffline =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/zoffline";
    in
    {
      virtualisation.quadlet.containers.zoffline.containerConfig = {
        Image = "ghcr.io/fatsbrown/zoffline:v1.0.169052";
        PublishPort = [
          "3024:3024/udp"
          "3025:3025"
          "3443:443"
        ];
        Volume = [ "${dataDir}:/usr/src/app/zwift-offline/storage" ];
        Environment.TZ = hl.timeZone;
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.zoffline.traefik.service.port = 3443;
    };
}
