{
  config,
  pkgs,
  lib,
  username,
  homeDirectory,
  ...
}: {
  users.users.${username} = {
    isNormalUser = true;
    home = homeDirectory;
    extraGroups = [
      "users"
      "wheel"
      "docker"
    ];
    useDefaultShell = true;

    # Rex runs as a systemd user service (`home-manager/rex`). Lingering keeps
    # it up while logged out, so sessions survive an SSH disconnect.
    linger = true;
  };
}
