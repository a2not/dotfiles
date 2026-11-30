# dotfiles

[![built with nix](https://builtwithnix.org/badge.svg)](https://builtwithnix.org)

Personal Nix flake: home-manager (macOS + Linux), nix-darwin, NixOS on a lima VM.

## usage

```sh
# age key for sops-nix. it's in the password manager.
make sops-age

# home-manager switch (auto-detects platform)
make home

# system rebuild
make darwin-rebuild    # mac
make nixos-rebuild     # lima VM

# lima VM
make lima-vm
make init-lima

make update            # nix flake update
```

<!--

### (only on ubuntu) set zsh as default shell

```sh
# change default shell to zsh
sudo sed --in-place -e '/auth.*required.*pam_shells.so/s/required/sufficient/g' /etc/pam.d/chsh
chsh -s $(which zsh)
```
-->

