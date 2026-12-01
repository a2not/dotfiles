{
  lib,
  pkgs,
  inputs,
  ...
}: let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in {
  imports = [inputs.rex.homeModules.default];

  config = lib.mkIf isLinux {
    programs.rex.enable = true;
    services.rex.enable = true;
  };
}
