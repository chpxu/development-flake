{ lib, ... }:
let
  t = lib.types;
in
{
  perSystem =
    {
      pkgs,
      pkgsOlder,
      config,
      helper,
      ...
    }:
    let
      cfg = config.languages.fortran;

      maxGCC = builtins.head (builtins.splitVersion pkgs.gcc.version);
    in
    {
      options.languages.fortran = {
        enable = lib.mkEnableOption "Enable Fortran in the environment.";

        gfortran = lib.mkOption {
          type = t.submodule {
            options = {
              version = lib.mkOption {
                # You may wish to use an older nixpkgs commit (e.g. 25.05) and change these so it works with your needs
                # NixOS 25.05 is the last version to support GCC 9 - 12. This is included in this flake for backwards compat.

                type = t.enum (lib.filter (helper.isAvailable pkgs "gcc") (lib.range 13 30));
                default = maxGCC;
                description = "The gfortran version to use. Defaults to GCC ${toString maxGCC}. NixOS 25.05 is the last version to support gfortran 9 through to 12.";
              };
            };
          };
          default = {
            version = 15;
          };
          description = "The gfortran version to use.";
        };
        fprettify = lib.mkOption {
          default = {
            enable = true;
          };
          type = t.submodule {
            options = {
              enable = lib.mkOption {
                type = t.bool;
                default = true;
              };
              package = lib.mkOption {
                type = t.package;
                default = pkgs.fprettify;
                description = "The fprettify package to use.";
              };
            };
          };
        };
        debugger = lib.mkOption {
          type = t.package;
          default = pkgs.gdb;
          description = "The debugger to use.";
        };
      };

      config = lib.mkIf cfg.enable {
        devshells.fortran =
          _:
          let
            selectGCC = helper.selectFromOlderPkgsInt {
              inherit pkgs pkgsOlder;
              packageName = "gfortran";
              versionCriterion = 13;
              versionConfig = cfg.gfortran.version;
            };
          in
          {
            devshell = {
              name = "fortran";
            };
            packages =
              with pkgs;
              [
                fortran-fpm
                fortls
              ]
              ++ [
                cfg.debugger
                selectGCC
              ]
              # We add a python environment
              ++ lib.optionals cfg.fprettify.enable [
                cfg.fprettify.package
                # (pkgs."python${config.languages.python.version}".withPackages (_: finalPythonPackages))
              ];
          };
      };
    };
}
