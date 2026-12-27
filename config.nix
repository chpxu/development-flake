{ pkgs, ... }: {
  languages = {
    typst = {
      enable = true;
      tinymist.enable = true;
    };
    python = {
      enable = true;
      version = "314";
      nixPackages = with pkgs.python314Packages; [
        numpy
        scipy
        matplotlib
      ];
      uv.enable = true;
      uv.ruff = true;
    };
    cpp = {
      enable = true;
      gcc.enable = true;
      gcc.version = 15;
      cmake.enable = true;
      includes = with pkgs; [
        curl
      ];
      libraries = with pkgs; [
        curl
      ];
    };
    js.enable = true;
    fortran.enable = true;
  };
}
