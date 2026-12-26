_: {
  perSystem =
    { pkgs, ... }:
    {
      devshells.default = {
        devshell = {
          name = "Blank environment";
          motd = "Welcome to this default devshell!";
        };

        #      options.languages.default = {
        #        enable = lib.mkEnableOption "Enable default configuration.";
        #      };
        packages = with pkgs; [
          # Search for available packages on https://search.nixos.org/packages
          cowsay
        ];
      };
    };
}
