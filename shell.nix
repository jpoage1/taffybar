{ pkgs ? import <nixpkgs> {  } }:

let
  my-taffybar = pkgs.haskellPackages.callCabal2nix "my-taffybar" ./. {};
in

pkgs.haskellPackages.shellFor {
  packages = p: [ p.taffybar my-taffybar ];

  withHoogle = true;

  # Add some development tools to the shell.
  nativeBuildInputs = (with pkgs; [
    # gcc13
    # hidapi
    cabal-install
    haskell-language-server
    python312Packages.hid
    python312Packages.pyusb
  ]) ++ (with pkgs.haskellPackages; [
    hlint
    ormolu
    weeder
    # implicit-hie
    # hie-bios
  ]);


  shellHook = ''
    # export CC=${pkgs.gcc13}/bin/gcc
    # export CXX=${pkgs.gcc13}/bin/g++
    export PATH=$PWD/dist-newstyle/build/x86_64-linux/ghc-*/my-taffybar-*/build/my-taffybar:$PATH
    alias install-my-taffybar='nix-env -f ./taffybar.nix -i'
    alias build='cabal build && nix-env -f ./taffybar.nix -i'
  '' + pkgs.haskellPackages.taffybar.env.shellHook;
}
