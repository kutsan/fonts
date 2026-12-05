{
  description = "Kutsan's fonts, encrypted with age";

  inputs = {
    nixpkgs = {
      url = "https://flakehub.com/f/DeterminateSystems/nixpkgs-weekly/0.1";
    };
  };

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems =
        function:
        nixpkgs.lib.genAttrs [
          "aarch64-darwin"
          "aarch64-linux"
          "x86_64-linux"
        ] (system: function nixpkgs.legacyPackages.${system});
    in
    {
      lib.encryptedArchive = ./dist/fonts.tar.gz.age;

      apps = forAllSystems (pkgs: {
        build = {
          type = "app";
          program = pkgs.lib.getExe (
            pkgs.writeShellApplication {
              name = "build-fonts";
              runtimeInputs = with pkgs; [
                age
                coreutils
                git
                gnutar
                gzip
              ];
              text = builtins.readFile ./tasks/build.sh;
            }
          );
          meta.description = "Encrypt the fonts in src into dist";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [ pkgs.age ];
        };
      });

      formatter = forAllSystems (
        pkgs:
        pkgs.treefmt.withConfig {
          runtimeInputs = [ pkgs.git ];
          settings = {
            tree-root-file = "flake.nix";
            walk = "git";
            on-unmatched = "info";
            formatter = {
              nix = {
                command = pkgs.lib.getExe pkgs.nixfmt;
                includes = [ "*.nix" ];
              };
              shell = {
                command = pkgs.lib.getExe pkgs.shfmt;
                options = [ "--write" ];
                includes = [ "*.sh" ];
              };
            };
          };
        }
      );

      checks = forAllSystems (pkgs: {
        format = self.formatter.${pkgs.stdenv.hostPlatform.system}.check self;

        nix-lint = pkgs.runCommand "check-nix-lint" { nativeBuildInputs = [ pkgs.nixf-diagnose ]; } ''
          cd ${self}
          find . -type f -name '*.nix' -print0 |
            xargs --null --no-run-if-empty nixf-diagnose --
          touch "$out"
        '';

        shell-lint = pkgs.runCommand "check-shell-lint" { nativeBuildInputs = [ pkgs.shellcheck ]; } ''
          cd ${self}
          find . -type f -name '*.sh' -print0 |
            xargs --null --no-run-if-empty shellcheck --
          touch "$out"
        '';
      });
    };
}
