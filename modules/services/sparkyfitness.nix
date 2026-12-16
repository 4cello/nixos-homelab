{ ... }:
{
  flake.modules.nixos.sparkyfitness =
    { config, ... }:
    let
      hl = config.homelab;
      dataDir = "${hl.mounts.config}/sparkyfitness";
      version = "latest";
      network = "sparkyfitness.network";
    in
    {
      virtualisation.quadlet.networks.sparkyfitness.networkConfig = {
        NetworkName = "sparkyfitness";
        Subnet = "10.90.2.0/24";
        Gateway = "10.90.2.1";
        InterfaceName = "sparky0";
      };
      networking.firewall.interfaces.sparky0.allowedTCPPorts = [ 5432 ];

      homelab.postgresqlApps.sparkyfitness = {
        database = "sparkyfitness_db";
        user = "sparky";
        environmentFile = config.sops.templates.sparkyfitness-env.path;
        passwordVariable = "SPARKY_FITNESS_DB_PASSWORD";
        allowedNetworks = [ "10.90.2.0/24" ];
        ensureClauses = {
          createrole = true;
          createdb = true;
        };
      };

      virtualisation.quadlet.containers.sparkyfitness-server = {
        containerConfig = {
          Image = "docker.io/codewithcj/sparkyfitness_server:${version}";
          Network = [ network ];
          NetworkAlias = [ "sparkyfitness-server" ];
          Volume = [
            "${dataDir}/backup:/app/SparkyFitnessServer/backup"
            "${dataDir}/uploads:/app/SparkyFitnessServer/uploads"
          ];
          Environment = {
            SPARKY_FITNESS_DB_HOST = "host.containers.internal";
            SPARKY_FITNESS_DB_PORT = "5432";
            SPARKY_FITNESS_SERVER_PORT = "3010";
            GARMIN_MICROSERVICE_URL = "http://sparkyfitness-garmin:8000";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.sparkyfitness-env.path ];
        };
        unitConfig = {
          After = [
            "postgresql.service"
            "sparkyfitness-garmin.service"
          ];
          Requires = [ "postgresql.service" ];
        };
      };

      virtualisation.quadlet.containers.sparkyfitness-garmin = {
        containerConfig = {
          Image = "docker.io/codewithcj/sparkyfitness_garmin:${version}";
          Network = [ network ];
          NetworkAlias = [ "sparkyfitness-garmin" ];
          Environment = {
            GARMIN_MICROSERVICE_URL = "http://sparkyfitness-garmin:8000";
            GARMIN_SERVICE_PORT = "8000";
          };
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.sparkyfitness-env.path ];
      };

      virtualisation.quadlet.containers.sparkyfitness-frontend.containerConfig = {
        Image = "docker.io/codewithcj/sparkyfitness:${version}";
        Network = [ network ];
        NetworkAlias = [ "sparkyfitness-frontend" ];
        PublishPort = [ "127.0.0.1:8086:80" ];
        Environment = {
          SPARKY_FITNESS_SERVER_HOST = "sparkyfitness-server";
          SPARKY_FITNESS_SERVER_PORT = "3010";
        };
      };

      systemd.tmpfiles.rules = [
        "d ${dataDir}/backup 0775 ${hl.user.name} ${hl.group.name} - -"
        "d ${dataDir}/uploads 0775 ${hl.user.name} ${hl.group.name} - -"
      ];
      homelab.services.sparkyfitness.traefik.service.port = 8086;
    };
}
