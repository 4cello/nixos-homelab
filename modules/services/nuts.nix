{ ... }:
{
  flake.modules.nixos.nuts =
    { config, ... }:
    {
      virtualisation.quadlet.containers.nut-upsd = {
        containerConfig = {
          Image = "docker.io/botsudo/nut-upsd:latest";
          PublishPort = [ "3493:3493" ];
          AddDevice = [ "/dev/bus/usb/001:/dev/bus/usb/001" ];
          DeviceCgroupRule = [ "a 189:* rwm" ];
          Environment.UPS_DESC = "Eaton EL650USBDIN";
        };
        serviceConfig.EnvironmentFile = [ config.sops.templates.nuts-env.path ];
      };
      virtualisation.quadlet.containers.nutweb = {
        containerConfig = {
          Image = "ghcr.io/superioone/nut_webgui:latest";
          PublishPort = [ "127.0.0.1:1234:1234" ];
          Environment = {
            POLL_FREQ = "60";
            POLL_INTERVAL = "5";
            UPSD_ADDR = "host.containers.internal";
            UPSD_PORT = "3493";
            UPSD_USER = "admin";
            LISTEN = "0.0.0.0";
            PORT = "1234";
            LOG_LEVEL = "info";
          };
        };
        serviceConfig = {
          EnvironmentFile = [ config.sops.templates.nuts-env.path ];
        };
        unitConfig = {
          After = [ "nut-upsd.service" ];
          Requires = [ "nut-upsd.service" ];
        };
      };
      homelab.services.nutweb.traefik.service.port = 1234;
    };
}
