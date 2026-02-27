{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    arion.url = "github:hercules-ci/arion";
  };
  outputs = {...} @ inputs:
    inputs.flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = (import inputs.nixpkgs) {
          inherit system;
        };
        images = (inputs.arion.lib.eval {
          inherit pkgs;
          modules = [ ./arion-compose.nix ];
        }).config.build.imagesToLoad;
        composeFile = inputs.arion.lib.build {
          inherit pkgs;
          modules = [ ./arion-compose.nix ];
        };
        host = "unix:///var/run/podman/podman.sock";
        runtimePath = pkgs.lib.makeBinPath [ pkgs.podman pkgs.podman-compose ];
        script = pkgs.writeShellScriptBin "compose" ''
          export DOCKER_HOST=${host}
          export PATH=${runtimePath}:$PATH

          podman-compose -f ${composeFile} "$@"
        '';
        loader = pkgs.writeShellScriptBin "load_images" ''
          echo "Loading images into Podman..."
          for img in ${pkgs.lib.concatStringsSep " " (map (img: img.imageExe) images)}; do
            $img | ${pkgs.podman}/bin/podman load
          done
        '';
        shel = pkgs.writeShellScriptBin "pg" ''
          psql --host=localhost --port=54321 --username=postgres --password
        '';
      in {
        devShells = rec {
          postgres = pkgs.mkShell {
            packages = with pkgs; [
              podman
              script
              loader
              postgresql
              shel
            ];
          };
          default = postgres;
        };
        formatter = let
          treefmtconfig = inputs.treefmt-nix.lib.evalModule pkgs {
            projectRootFile = "flake.nix";
            programs = {
              alejandra.enable = true;
              ruff-format.enable = true;
              toml-sort.enable = true;
              yamlfmt.enable = true;
              mdformat.enable = true;
              shellcheck.enable = true;
              shfmt.enable = true;
            };
            settings.formatter.shellcheck.excludes = [".envrc"];
          };
        in
          treefmtconfig.config.build.wrapper;
        apps = rec {
          dbeaver = {
            type = "app";
            program = "${pkgs.dbeaver-bin}/bin/dbeaver";
          };
          load = {
            type = "app";
            program = "${loader}/bin/load_images";
          };
          compose = {
            type = "app";
            program = "${script}/bin/compose";
          };
        };
        packages = rec {
        };
      }
    );
}
