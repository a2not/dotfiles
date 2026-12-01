{
  inputs,
  username,
  homeDirectory,
}: {
  mkHomeManager = {system}:
    inputs.home-manager.lib.homeManagerConfiguration {
      extraSpecialArgs = {inherit inputs username homeDirectory;};

      modules = [
        ./home.nix

        inputs.sops-nix.homeManagerModules.sops
      ];

      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          inputs.llm-agents.overlays.shared-nixpkgs
        ];
        config.allowUnfreePredicate = pkg:
          builtins.elem (inputs.nixpkgs.lib.getName pkg) [
            "terraform"
            "copilot-language-server"
            "intelephense"
          ];
      };
    };
}
