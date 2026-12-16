{ ... }:
{
  flake.modules.nixos.pinchflat =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/pinchflat";
      mediaDir = "${hl.mounts.merged}/media/youtube";
    in
    {
      virtualisation.quadlet.containers.pinchflat.containerConfig = {
        Image = "ghcr.io/kieraneglin/pinchflat:latest";
        PublishPort = [ "127.0.0.1:8945:8945" ];
        Volume = [
          "${dataDir}:/config"
          "${mediaDir}:/data"
        ];
        Environment.TZ = hl.timeZone;
      };
      systemd.tmpfiles.rules = [
        "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${mediaDir} 0775 ${hl.user.name} ${hl.group.name} - -"
      ];
      homelab.services.pinchflat.traefik.service.port = 8945;
    };
}
