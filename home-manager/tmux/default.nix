{pkgs, ...}: let
  outputEnd = pkgs.writeShellApplication {
    name = "tmux-output-end";
    runtimeInputs = [pkgs.tmux];
    text = builtins.readFile ./output-end.sh;
  };
in {
  programs.tmux = {
    enable = true;
    extraConfig =
      builtins.readFile ./tmux.conf
      + ''
        bind -T copy-mode-vi M-o run-shell '${outputEnd}/bin/tmux-output-end "#{pane_id}"'
        bind -T copy-mode M-o run-shell '${outputEnd}/bin/tmux-output-end "#{pane_id}"'
      '';
    plugins = with pkgs; [
      {
        plugin = tmuxPlugins.minimal-tmux-status;
        extraConfig = ''
          set -g @minimal-tmux-justify "left"
        '';
      }
    ];
  };

  home.packages = with pkgs; [
    xclip
    xsel
  ];
}
