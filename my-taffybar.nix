{ pkgs ? import <nixpkgs> {} }:

pkgs.haskellPackages.callCabal2nix "my-taffybar" (pkgs.lib.cleanSource ./.) {}
