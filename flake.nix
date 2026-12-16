{
  description = "a2not NixOS/Ubuntu/Darwin configs with home-manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    secrets = {
      url = "git+ssh://git@github.com/a2not/secrets.git";
      flake = false;
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-lima = {
      url = "github:nixos-lima/nixos-lima";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NOTE: Rex has no stable release yet, so this tracks the preview channel.
    # Only `homeModules.default` is used, from `home-manager/rex`.
    # https://www.superlogical.com/rex/docs/linux/installation#the-home-manager-module
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    sops-nix,
    nix-darwin,
    nixos-lima,
    nixos-generators,
    ...
  }: let
    username = let
      sudoUser = builtins.getEnv "SUDO_USER";
      user = builtins.getEnv "USER";
    in
      if sudoUser != ""
      then sudoUser
      else user;
    homeDirectory = let
      sudoHome = builtins.getEnv "SUDO_HOME";
      home = builtins.getEnv "HOME";
    in
      if sudoHome != ""
      then sudoHome
      else home;
  in {
    hm = import ./home-manager {inherit inputs username homeDirectory;};

    homeConfigurations = {
      aarch64-linux = self.hm.mkHomeManager {system = "aarch64-linux";};
      aarch64-darwin = self.hm.mkHomeManager {system = "aarch64-darwin";};
      x86_64-linux = self.hm.mkHomeManager {system = "x86_64-linux";};
    };

    darwinConfigurations."mac" = nix-darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      specialArgs = {inherit inputs username;};
      modules = [
        ./system/darwin
      ];
    };

    nixosConfigurations."lima" = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      specialArgs = {inherit inputs nixos-lima username homeDirectory;};
      modules = [
        sops-nix.nixosModules.sops
        ./system/nixos
      ];
    };

    # TODO: needs linux-builder or nix-rosetta-builder to build
    # https://github.com/nixos-lima/nixos-lima/blob/master/README.md#prerequisites
    #
    # error: a 'aarch64-linux' with features {} is required to build '/nix/store/xxxxxxxx-X-Restart-Triggers-dhcpcd.drv',
    # but I am a 'aarch64-darwin' with features {apple-virt, benchmark, big-parallel, nixos-test}
    img = nixos-generators.nixosGenerate {
      pkgs = import nixpkgs {system = "aarch64-linux";};
      specialArgs = {inherit inputs nixos-lima username homeDirectory;};
      modules = [
        sops-nix.nixosModules.sops
        ./system/nixos
      ];
      format = "qcow-efi";
    };
  };
}
