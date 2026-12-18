{ ... }:
{
  flake.modules.nixos.postgres =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.homelab.postgresqlApps;
      names = lib.attrNames cfg;
    in
    {
      options.homelab.postgresqlApps = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule (
            { name, ... }:
            {
              options = {
                database = lib.mkOption {
                  type = lib.types.str;
                  default = name;
                };
                user = lib.mkOption {
                  type = lib.types.str;
                  default = name;
                };
                environmentFile = lib.mkOption {
                  type = lib.types.path;
                  description = "SOPS rendered environment file containing the database password.";
                };
                passwordVariable = lib.mkOption {
                  type = lib.types.str;
                  default = "POSTGRES_PASSWORD";
                };
                extensions = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ ];
                };
                databaseExtensions = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ ];
                };
                allowedNetworks = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [
                    "10.88.0.0/16"
                    "127.0.0.1/32"
                  ];
                  description = "Client CIDRs allowed to connect to this database user.";
                };
                ensureClauses = lib.mkOption {
                  type = lib.types.attrsOf lib.types.anything;
                  default = { };
                };
              };
            }
          )
        );
        default = { };
        description = "PostgreSQL databases and users for homelab applications.";
      };

      config = lib.mkIf (names != [ ]) {
        services.postgresql = {
          enable = true;
          ensureDatabases = lib.unique (lib.mapAttrsToList (_: value: value.database) cfg);
          ensureUsers = lib.mapAttrsToList (_: value: {
            name = value.user;
            ensureDBOwnership = true;
            ensureClauses = value.ensureClauses;
          }) cfg;
          settings.listen_addresses = lib.mkForce "*";
          extensions =
            ps:
            map (extension: ps.${extension}) (
              lib.unique (lib.concatMap (value: value.extensions) (lib.attrValues cfg))
            );
          authentication = lib.mkBefore (
            lib.concatStringsSep "\n" (
              lib.concatLists (
                lib.mapAttrsToList (
                  _: value:
                  map (cidr: "host ${value.database} ${value.user} ${cidr} scram-sha-256") value.allowedNetworks
                ) cfg
              )
            )
          );
        };

        networking.firewall.interfaces.podman0.allowedTCPPorts = [ 5432 ];

        systemd.services = lib.mapAttrs' (
          name: value:
          lib.nameValuePair "postgresql-set-password-${name}" {
            description = "Set the PostgreSQL password for ${name}";
            wantedBy = [ "multi-user.target" ];
            after = [ "postgresql.service" ];
            requires = [ "postgresql.service" ];
            serviceConfig = {
              Type = "oneshot";
              User = "postgres";
              EnvironmentFile = value.environmentFile;
            };
            path = [ pkgs.postgresql ];
            script = ''
              psql --set ON_ERROR_STOP=1 <<'SQL'
              \getenv app_db_password ${value.passwordVariable}
              \connect ${value.database}
              ${lib.concatMapStringsSep "\n" (
                extension: "CREATE EXTENSION IF NOT EXISTS ${extension};"
              ) value.databaseExtensions}
              ALTER ROLE ${value.user} WITH PASSWORD :'app_db_password';
              SQL
            '';
          }
        ) cfg;
      };
    };
}
