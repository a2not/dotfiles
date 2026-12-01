{
  config,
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

    xdg.configFile."rex/init.lua".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/home-manager/rex/init.lua";
  };
}
