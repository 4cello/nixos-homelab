{ ... }:
{
  flake.modules.nixos.forgejo-container =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/forgejo";
    in
    {
      virtualisation.quadlet.containers.forgejo.containerConfig = {
        Image = "codeberg.org/forgejo/forgejo:15";
        PublishPort = [
          "127.0.0.1:33351:3000"
          "2222:22"
        ];
        Volume = [
          "${dataDir}:/data"
          "/etc/localtime:/etc/localtime:ro"
        ];
        Environment = {
          USER_UID = "1000";
          USER_GID = "1000";
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 1000 1000 - -" ];
      homelab.services.forgejo.traefik.service.port = 33351;
    };
}
