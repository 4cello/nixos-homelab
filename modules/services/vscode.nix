{ ... }:
{
  flake.modules.nixos.vscode =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/vscode";
    in
    {
      virtualisation.quadlet.containers.vscode = {
        containerConfig = {
          Image = "lscr.io/linuxserver/code-server:latest";
          PublishPort = [ "127.0.0.1:8443:8443" ];
          Volume = [
            "/run/podman/podman.sock:/var/run/docker.sock:ro"
            "${dataDir}:/config"
            "/mnt/carracosta:/mnt/carracosta"
            "/mnt/sharpedo:/mnt/sharpedo"
            "/mnt/sharpedo/docker/homeassistant/config:/mnt/homeassistant"
            "/mnt/sharpedo/smb:/mnt/smb"
            "/home/jg:/mnt/home"
          ];
          Environment = {
            PUID = "1000";
            PGID = "1000";
            TZ = hl.timeZone;
            DEFAULT_WORKSPACE = "/mnt/docker";
            DOCKER_MODS = "linuxserver/mods:universal-docker|linuxserver/mods:universal-git|linuxserver/mods:code-server-zsh";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.vscode-env.path ];
        };
        unitConfig = {
          After = [ "podman.socket" ];
          Requires = [ "podman.socket" ];
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 1000 ${hl.group.name} - -" ];
      homelab.services.vscode.traefik.service.port = 8443;
    };
}
