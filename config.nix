{ pkgs, ... }: {
  languages = {
    typst = {
      enable = true;
      tinymist.enable = true;
    };
    python = {
      enable = true;
      version = "314";
      extraPythonPackages = with pkgs.python314Packages; [
        numpy
        scipy
        matplotlib
      ];
      uv.enable = false;
      tools.ruff = true;
    };
    cpp = {
      enable = true;
      compiler = "gcc";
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
