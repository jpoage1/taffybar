{ pkgs ? import <nixpkgs> {} }:

let
  myTaffybar = pkgs.haskellPackages.callCabal2nix "my-taffybar" ./. {};
in
pkgs.stdenv.mkDerivation {
  pname = "my-taffybar";
  version = "1.0";
  src = pkgs.lib.cleanSource ./.;
  buildInputs = [
    myTaffybar
  ];

  installPhase = ''
    mkdir -p $out/bin
    cp -r ${myTaffybar}/bin/* $out/bin/
  '';
}
