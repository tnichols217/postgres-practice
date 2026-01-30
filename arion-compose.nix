let
  data_dir = "/var/lib/pgsql";
in {
  project.name = "full-nixos";
  docker-compose.volumes = {
    db-data = {};
  };
  services = {
    postgres = let
      port = 5432;
      externalPort = 54321;
    in { pkgs, lib, ... }: {
      nixos.useSystemd = true;
      nixos.configuration = {
        boot.tmp.useTmpfs = true;
        system.nssModules = lib.mkForce [];
        services = {
          nscd.enable = false;
          postgresql = {
            enable = true;
            settings = {
              inherit port;
              listen_addresses = lib.mkForce "*";
            };
            initialScript = ./init.sql;
            dataDir = data_dir;
            authentication = "host all all 0.0.0.0/0 trust";
          };
        };
        systemd = {
          oomd.enable = false;
          tmpfiles.rules = [
            "z ${data_dir} 700 postgres postgres"
          ];
        };
        system.stateVersion = "26.05";
      };
      service = {
        useHostStore = true;
        ports = [
          "${toString externalPort}:${toString port}"
        ];
        volumes = [ "db-data:${data_dir}" ];
      };
    };
  };
}
