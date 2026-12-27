{
  lib,
  ...
}:
let
  t = lib.types;
in
{
  perSystem =
    {
      pkgs,
      config,
      helper,
      ...
    }:
    let
      cfg = config.languages.js;
      availNodeVersions = lib.filter (helper.isAvailable pkgs "nodejs_") (lib.range 22 30);

    in
    {
      options.languages.js = {
        enable = lib.mkOption {
          type = t.bool;
          default = false;
          description = "Enable JS in the environment.";
        };
        asdf = lib.mkOption {
          type = t.bool;
          description = "Whether to enable the asdf-version manager, The Multiple Runtime Version Manager for managing NodeJS projects.";
          default = false;
        };
        nodeVersion = lib.mkOption {
          type = t.enum availNodeVersions;
          default = 24;
        };
        extraNodePackages = lib.mkOption {
          # I would discourage installing from nixpkgs due to lack of packages
          # and they are often out of date.
          # I personally just use the package manager, a node version and let yarn do the rest.
          type = t.listOf t.package;
          description = "Node.js packages from nixpkgs.";
          default = [ ];
        };
        corepack = lib.mkOption {
          default = {
            enable = false;
            version = cfg.nodeVersion;
          };
          type = t.submodule {
            options = {
              enable = lib.mkOption {
                type = t.bool;
                default = false;
                description = "Node.js Corepack is consists of wrappers for npm, pnpm and Yarn.";
              };
              package = lib.mkOption {
                type = t.package;
                default = pkgs.corepack;
                description = "The corepack package to use.";
              };
            };
          };
        };
        packageManager = lib.mkOption {
          type = t.package;
          default = pkgs.yarn-berry_4; # This is Yarn 4+
        };
        env = lib.mkOption {
          type = t.listOf t.attrs;
          default = [ ];
          description = "Additional environment variables to add.";
        };
      };
      config = lib.mkIf cfg.enable {
        devshells.js = _: {
          devshell = {
            name = "js/node";
            motd = "";
          };
          packages =
            cfg.extraNodePackages
            ++ [ (if cfg.asdf then pkgs.asdf-vm else pkgs."nodejs_${toString cfg.nodeVersion}") ]
            # corepack provides yarn/pnpm itself; otherwise install packageManager
            ++ [
              (
                if cfg.corepack.enable then
                  lib.hiPrio cfg.corepack.package # Node < 25 also ships bin/corepack
                else
                  cfg.packageManager
              )
            ];
          env =
            lib.optionals cfg.asdf [
              {
                # https://asdf-vm.com/guide/getting-started.html
                name = "ASDF_DATA_DIR";
                eval = "$PRJ_ROOT/.asdf"; # Normally set to "$HOME/.asdf", but to avoid conflicts it is probably safer to put it in project directory. NOT $DEVSHELL_DIR as that is read-only
              }
              {
                name = "PATH";
                prefix = "$PRJ_ROOT/.asdf/shims";
              }
            ]
            ++ lib.optionals cfg.corepack.enable [
              {
                name = "COREPACK_HOME";
                eval = "$PRJ_ROOT/.cache/node/corepack";
              }
            ]
            ++ cfg.env;
        };
      };
    };
}
