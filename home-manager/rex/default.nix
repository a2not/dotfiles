{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
in {
  imports = [inputs.rex.homeModules.default];

  config = lib.mkMerge [
    (lib.mkIf isDarwin {
      xdg.configFile."rex/init.lua".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/home-manager/rex/init.lua";
    })

    (lib.mkIf isLinux {
      programs.rex.enable = true;
      services.rex.enable = true;
    })
  ];
}
