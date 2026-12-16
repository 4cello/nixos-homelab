{ ... }:
{
  flake.modules.nixos.bookorbit =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/bookorbit";
    in
    {
      homelab.postgresqlApps.bookorbit = {
        environmentFile = config.sops.templates.bookorbit-env.path;
        extensions = [ "pgvector" ];
        databaseExtensions = [ "vector" ];
      };

      virtualisation.quadlet.containers.bookorbit = {
        containerConfig = {
          Image = "ghcr.io/bookorbit/bookorbit:2.9.0";
          PublishPort = [ "127.0.0.1:3000:3000" ];
          Volume = [
            "${hl.mounts.merged}/media/books:/books"
            "${dataDir}/app:/data"
          ];
          Environment = {
            TZ = hl.timeZone;
            PUID = toString hl.user.id;
            PGID = toString hl.group.id;
            NODE_ENV = "production";
            PORT = "3000";
            POSTGRES_HOST = "host.containers.internal";
            POSTGRES_PORT = "5432";
            POSTGRES_USER = "bookorbit";
            POSTGRES_DB = "bookorbit";
            OIDC_ALLOW_LOCAL_ISSUERS = "true";
            DISABLE_LOCAL_AUTH = "true";
          };
          ReadOnly = true;
          Tmpfs = [ "/tmp" ];
          DropCapability = [ "ALL" ];
          AddCapability = [
            "CHOWN"
            "DAC_OVERRIDE"
            "FOWNER"
            "SETGID"
            "SETUID"
          ];
          SecurityLabelDisable = true;
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.bookorbit-env.path ];
        };
        unitConfig = {
          After = [ "postgresql.service" ];
        };
      };
      systemd.tmpfiles.rules = [ "d ${dataDir}/app 0775 ${hl.user.name} ${hl.group.name} - -" ];
      homelab.services.bookorbit.traefik.service.port = 3000;
    };
}
