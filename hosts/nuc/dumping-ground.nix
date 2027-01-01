{

  flake.homeModules.nuc =
    { pkgs, ... }:
    {
      my.hfdownloader = {
        enable = true;
        webUI.enable = true;
        settings.endpoint = "https://hf-mirror.com";
      };

      home.packages = [ pkgs.python3Packages.huggingface-hub ];
    };

  flake.nixosModules.nuc =
    { config, ... }:
    {
      services.traefik.dynamicConfigOptions.http = {
        routers.hfdownloader = {
          rule = "Host(`hfdownloader.nuc.apric.net`) || Host(`hfdownloader.apric.net`)";
          service = "hfdownloader";
        };
        services.hfdownloader.loadBalancer.servers = [
          {
            url = "http://127.0.0.1:${
              toString config.home-manager.users.${config.my.primaryUser}.my.hfdownloader.webUI.port
            }";
          }
        ];
      };
    };
}
