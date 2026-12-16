{ ... }:
{
  flake.modules.nixos.scantopl =
    { config, ... }:
    let
      hl = config.homelab;
      scanDir = "${hl.mounts.config}/scanservjs/scans";
    in
    {
      virtualisation.quadlet.containers.scantopl = {
        containerConfig = {
          Image = "ghcr.io/celedhrim/scantopl:v1.0.3";
          Volume = [ "${scanDir}:/output" ];
          Environment.PLURL = "https://paperless.${config.homelab.baseDomain}";
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.scantopl-env.path ];
      };
    };
}
