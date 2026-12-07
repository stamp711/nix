{
  config,
  lib,
  self,
  ...
}:
let
  sparkBaseUrl = lib.removeSuffix "/v1" config.modelBackends.spark.baseUrl;
  hosts = [
    "bifrost.nuc.apric.net"
    "bifrost.apric.net"
  ];
in
{
  flake.nixosModules.nuc =
    { config, ... }:
    let
      setupToken = self.lib.mkAgeSecret config {
        rekeyFile = ./setup-token.env.age;
        generator.script = { pkgs, ... }: ''
          printf 'BIFROST_SETUP_TOKEN=%s\n' "$(${lib.getExe pkgs.openssl} rand -hex 32)"
        '';
      };
    in
    {
      age.secrets = setupToken.ageSecret;

      services.bifrost = {
        enable = true;
        environmentFile = setupToken.path; # for initial dashboard auth setup
        settings = {
          client = {
            log_retention_days = 30; # Default 0 disables cleanup.
            enforce_auth_on_inference = false;
            allowed_origins = map (h: "https://${h}") hosts;
          };
          plugins = [
            {
              name = "telemetry"; # Local Prometheus metrics.
              enabled = false;
            }
          ];
          providers.spark = {
            network_config.base_url = sparkBaseUrl;
            network_config.allow_private_network = true; # LAN endpoints and fake-IP DNS.
            custom_provider_config = {
              base_provider_type = "openai";
              is_key_less = true;
            };
          };
        };
      };

      systemd.services.bifrost.serviceConfig.StateDirectoryMode = "0700";

      my.persistence.directories = [ "/var/lib/private/bifrost" ];

      # Deferred persistence designs:
      # - Bind mount only paths already in /persist. Let services create new paths on
      #   root, then move them to /persist before the next wipe, keeping parent
      #   ownership and permissions. Conflict handling is still to be decided.
      # - Centralize ownership/modes so services do not manage shared parents.
      # - Reuse systemd-tmpfiles directory metadata when preparing persisted parents.
      # Match systemd's private-directory permissions in the backing tree.
      systemd.tmpfiles.rules = [
        "d ${config.my.persistence.path}/var/lib/private 0700 root root -"
      ];

      services.traefik.dynamicConfigOptions.http = {
        routers.bifrost = {
          rule = lib.concatMapStringsSep " || " (h: "Host(`${h}`)") hosts;
          service = "bifrost";
        };
        services.bifrost.loadBalancer.servers = [
          { url = "http://127.0.0.1:${toString config.services.bifrost.port}"; }
        ];
      };

    };
}
