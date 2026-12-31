{
  flake.nixosModules.nuc =
    { pkgs, ... }:
    {
      systemd.services.sub-store = {
        wantedBy = [ "multi-user.target" ];
        environment = {
          SUB_STORE_BACKEND_MERGE = "true"; # frontend and API on one port
          SUB_STORE_FRONTEND_PATH = "${pkgs.sub-store-frontend}";
          SUB_STORE_FRONTEND_BACKEND_PATH = "/api";
          SUB_STORE_CORS_ALLOWED_ORIGINS = "https://sub-store.nuc.apric.net,https://sub-store.apric.net";
          SUB_STORE_DATA_BASE_PATH = "/var/lib/sub-store";
        };
        serviceConfig = {
          ExecStart = "${pkgs.sub-store}/bin/sub-store";
          DynamicUser = true;
          StateDirectory = "sub-store";
          Restart = "on-failure";
        };
      };
      my.persistence.directories = [ "/var/lib/private/sub-store" ];

      services.traefik.dynamicConfigOptions.http = {
        routers.sub-store = {
          rule = "Host(`sub-store.nuc.apric.net`) || Host(`sub-store.apric.net`)";
          service = "sub-store";
        };
        services.sub-store.loadBalancer.servers = [ { url = "http://127.0.0.1:3000"; } ];
      };
    };
}
