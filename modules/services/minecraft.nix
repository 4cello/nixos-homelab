{ ... }:
{
  flake.modules.nixos.minecraft =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/minecraft";
      network = "minecraft.network";
    in
    {
      virtualisation.quadlet.networks.minecraft.networkConfig = {
        NetworkName = "minecraft";
        Subnet = "172.18.48.0/20";
      };

      virtualisation.quadlet.containers.minecraft = {
        containerConfig = {
          Image = "docker.io/itzg/minecraft-server:latest";
          Network = [ network ];
          NetworkAlias = [ "minecraft" ];
          PublishPort = [
            "25123:8123"
            "25565:25565"
          ];
          Volume = [
            "${dataDir}/data:/data"
            "${dataDir}/downloads:/downloads"
          ];
          Environment.EULA = "TRUE";
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.minecraft-env.path ];
      };

      virtualisation.quadlet.containers.playit = {
        containerConfig = {
          Image = "ghcr.io/playit-cloud/playit-agent:0.16";
          Network = [ network ];
          NetworkAlias = [ "playit" ];
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.minecraft-env.path ];
          TimeoutStopSec = "1s";
        };
        unitConfig = {
          After = [ "minecraft.service" ];
          Requires = [ "minecraft.service" ];
        };
      };

      virtualisation.quadlet.containers.minecraft-backups = {
        containerConfig = {
          Image = "docker.io/itzg/mc-backup:latest";
          Network = [ network ];
          Volume = [
            "${dataDir}/data:/data:ro"
            "${dataDir}/backups:/backups"
          ];
          Environment = {
            BACKUP_INTERVAL = "2h";
            RCON_HOST = "minecraft";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.minecraft-env.path ];
        };
        unitConfig = {
          After = [ "minecraft.service" ];
          Requires = [ "minecraft.service" ];
        };
      };

      virtualisation.quadlet.containers.minecraft-rcon = {
        containerConfig = {
          Image = "docker.io/itzg/rcon:latest";
          Network = [ network ];
          NetworkAlias = [ "minecraft-rcon" ];
          PublishPort = [ "127.0.0.1:4326:4326" ];
          Environment = {
            RWA_USERNAME = "admin";
            RWA_PASSWORD = "admin";
            RWA_ADMIN = "TRUE";
            RWA_RCON_HOST = "minecraft";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.minecraft-env.path ];
        };
        unitConfig = {
          After = [ "minecraft.service" ];
          Requires = [ "minecraft.service" ];
        };
      };

      virtualisation.quadlet.containers.minecraft-cloudflared = {
        containerConfig = {
          Image = "docker.io/cloudflare/cloudflared:latest";
          Network = [ network ];
          Exec = "tunnel --loglevel debug run";
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.minecraft-env.path ];
      };

      systemd.tmpfiles.rules =
        map (path: "d ${dataDir}/${path} 0775 ${hl.user.name} ${hl.group.name} - -")
          [
            "data"
            "downloads"
            "backups"
          ];
      homelab.services.minecraft.traefik.service.port = 25123;
      homelab.services.minecraft-rcon.traefik.service.port = 4326;
    };
}
