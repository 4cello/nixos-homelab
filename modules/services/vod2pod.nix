{ ... }:
{
  flake.modules.nixos.vod2pod =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/vod2pod-rss";
      network = "vod2pod.network";
    in
    {
      virtualisation.quadlet.networks.vod2pod.networkConfig.NetworkName = "vod2pod";

      virtualisation.quadlet.containers.vod2pod-redis.containerConfig = {
        Image = "docker.io/library/redis:6.2";
        Network = [ network ];
        NetworkAlias = [ "redis" ];
        Exec = "redis-server --save 20 1 --loglevel warning";
      };
      virtualisation.quadlet.containers.vod2pod = {
        containerConfig = {
          Image = "docker.io/madiele/vod2pod-rss:latest";
          Network = [ network ];
          NetworkAlias = [ "vod2pod" ];
          PublishPort = [ "127.0.0.1:8080:8080" ];
          Volume = [ "${dataDir}/cookies.txt:/cookies.txt:ro" ];
          Environment = {
            TZ = hl.timeZone;
            YOUTUBE_YT_DLP_GET_URL_EXTRA_ARGS = "[\"--cookies\",\"/cookies.txt\"]";
            MP3_BITRATE = "192";
            TRANSCODE = "true";
            SUBFOLDER = "/";
            RUST_LOG = "INFO";
            REDIS_ADDRESS = "redis";
            REDIS_PORT = "6379";
          };
        };
        unitConfig = {
          After = [ "vod2pod-redis.service" ];
          Requires = [ "vod2pod-redis.service" ];
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir} 0755 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.vod2pod = {
        traefik.service.port = 8080;
        traefik.middlewares = [ "allow-local-ips@file" ];
      };
    };
}
