{
  config,
  lib,
  ...
}:
let
  cfg = config.services.donetick;
  domain = config.networking.domain;
  fqdn = if cfg.reverseProxy.subdomain != "" then "${cfg.reverseProxy.subdomain}.${domain}" else domain;
in
{
  options.services.donetick = {
    enable = lib.mkEnableOption "Donetick task manager container with Podman";

    port = lib.mkOption {
      type = lib.types.port;
      default = 2021;
      description = "Port the Donetick server listens on.";
    };

    image = lib.mkOption {
      type = lib.types.str;
      default = "docker.io/donetick/donetick:v0.1.91";
      description = "Container image to run.";
    };

    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/var/lib/donetick";
      description = "Host directory for the SQLite database.";
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Extra environment variables for Donetick.";
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Environment file passed to the container, e.g. for DT_JWT_SECRET.";
      example = "config.sops.templates.\"donetick-env\".path";
    };

    reverseProxy = {
      enable = lib.mkEnableOption "Nginx reverse proxy for Donetick";

      subdomain = lib.mkOption {
        type = lib.types.str;
        default = "tick";
        description = "Subdomain for the Nginx virtual host. Leave empty for the root domain.";
      };

      forceSSL = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Force SSL and enable ACME for the Nginx virtual host.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    virtualisation.podman.enable = true;
    virtualisation.podman.dockerCompat = true;
    virtualisation.oci-containers.backend = "podman";

    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0700 root root -"
    ];

    virtualisation.oci-containers.containers.donetick = {
      inherit (cfg) image;
      environment = {
        DT_ENV = "selfhosted";
        DT_SQLITE_PATH = "/donetick-data/donetick.db";
        TZ = config.time.timeZone;
      }
      // cfg.environment;
      environmentFiles = lib.optional (cfg.environmentFile != null) cfg.environmentFile;
      volumes = [
        "${cfg.dataDir}:/donetick-data:rw"
      ];
      ports = [
        "127.0.0.1:${toString cfg.port}:${toString cfg.port}"
      ];
      log-driver = "journald";
    };

    systemd.services."podman-donetick".serviceConfig.Restart = lib.mkForce "always";

    services.nginx.virtualHosts = lib.mkIf cfg.reverseProxy.enable {
      "${fqdn}" = {
        enableACME = cfg.reverseProxy.forceSSL;
        forceSSL = cfg.reverseProxy.forceSSL;
        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString cfg.port}";
          proxyWebsockets = true;
        };
      };
    };
  };
}
