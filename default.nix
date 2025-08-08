# default.nix
(import <nixpkgs> { }).haskellPackages.callCabal2nix "my-taffybar" (import <nixpkgs> {}).fetchGit {
  url = "file://${toString ./}";
  ref = "refs/heads/main";
} {}
