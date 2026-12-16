{ ... }:
{
  flake.modules.nixos.mqtt =
    { config, pkgs, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/mqtt";
      conf = pkgs.writeText "mosquitto.conf" ''
        persistence true
        persistence_location /mosquitto/data
        log_type error
        log_type warning
        per_listener_settings true
        listener 1883
        allow_anonymous false
        password_file /mosquitto/config/users
        acl_file /mosquitto/config/acl_all
        listener 9001
        protocol websockets
        password_file /mosquitto/config/users
        acl_file /mosquitto/config/acl_all
        listener 9002
        protocol websockets
        password_file /mosquitto/config/users
        acl_file /mosquitto/config/acl_cloudflare
      '';
      aclAll = pkgs.writeText "acl_all" ''
        user mqtt
        topic readwrite #

        user cloudflare
        topic readwrite #
      '';
      aclCloudflare = pkgs.writeText "acl_cloudflare" ''
        user cloudflare
        topic readwrite owntracks/#
      '';
    in
    {
      virtualisation.quadlet.containers.mqtt.containerConfig = {
        Image = "docker.io/library/eclipse-mosquitto:2.1.2-alpine";
        PublishPort = [
          "1883:1883"
          "127.0.0.1:9001:9001"
        ];
        Volume = [
          "${conf}:/mosquitto/config/mosquitto.conf:ro"
          "${aclAll}:/mosquitto/config/acl_all:ro"
          "${aclCloudflare}:/mosquitto/config/acl_cloudflare:ro"
          "${config.sops.templates.mqtt-users.path}:/mosquitto/config/users:ro"
          "${dataDir}:/mosquitto/data"
        ];
        Environment = {
          UID = "1000";
          GID = "1000";
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.mqtt.traefik.service.port = 9001;
    };
}
