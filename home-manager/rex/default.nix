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

  # NOTE: adding lima vm as Rex remote host, assuming `~/.ssh/config` has "Includes ~/.lima/default/ssh.config"
  # $ rex hosts add lima-default ssh://lima-default
  #
  # port forwarding required to ssh agent forwarding to work. Rex automatically set SSH_AUTH_SOCK on remote session.
  # $ rex --server lima-default forward new -R 18340:127.0.0.1:18340
  #
  # note that in the current version of Rex, hosts registered by cli will not appear in the UI.
}
