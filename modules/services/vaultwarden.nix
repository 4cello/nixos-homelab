{ ... }:
{
  flake.modules.nixos.vaultwarden =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/vaultwarden";
    in
    {
      virtualisation.quadlet.containers.vaultwarden.containerConfig = {
        Image = "docker.io/vaultwarden/server:1.37.3-alpine";
        PublishPort = [ "127.0.0.1:33801:80" ];
        Volume = [ "${dataDir}:/data" ];
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0770 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.vaultwarden = {
        url = [
          "vaultwarden.${hl.baseDomain}"
          # TODO: CC URL
        ];
        traefik.service.port = 33801;
      };
    };
}
