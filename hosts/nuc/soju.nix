{
  flake.nixosModules.nuc =
    let
      host = "irc.nuc.apric.net";
      internalAddr = "127.0.0.1:6667";
    in
    {
      services.soju = {
        enable = true;
        hostName = host;
        listen = [ "irc+insecure://${internalAddr}" ];
        messageStoreDriver = "db";
      };

      systemd.services.soju.serviceConfig.StateDirectoryMode = "0700";
      my.persistence.directories = [ "/var/lib/private/soju" ];

      services.traefik = {
        staticConfigOptions.entryPoints.ircs.address = ":6697";
        dynamicConfigOptions.tcp = {
          routers.soju = {
            entryPoints = [ "ircs" ];
            rule = "HostSNI(`${host}`)";
            service = "soju";
            tls = { };
          };
          services.soju.loadBalancer.servers = [
            { address = internalAddr; }
          ];
        };
      };
    };
}
