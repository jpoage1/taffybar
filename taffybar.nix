{ pkgs ? import <nixpkgs> {} }:

pkgs.stdenv.mkDerivation {
  pname = "my-taffybar";
  version = "1.0";

  # Use current directory as source (contains the built binary)
  src = ./.;

  # Add cabal-install to have access to cabal list-bin
  nativeBuildInputs = with pkgs; [ cabal-install ];

  # No actual building needed since binary is already built
  buildPhase = "true";

  installPhase = ''
    mkdir -p $out/bin

    # Use cabal to find the built binary
    if command -v cabal >/dev/null 2>&1; then
      builtBinary=$(cabal list-bin my-taffybar 2>/dev/null || echo "")

      if [ -n "$builtBinary" ] && [ -f "$builtBinary" ]; then
        echo "Found binary via cabal: $builtBinary"
        cp "$builtBinary" $out/bin/my-taffybar
      else
        echo "Cabal method failed, trying direct path..."
        # Fallback to direct path search
        builtBinary=$(find . -path "*/dist-newstyle/build/*/ghc-*/my-taffybar-*/build/my-taffybar/my-taffybar" -type f 2>/dev/null | head -1)

        if [ -f "$builtBinary" ]; then
          echo "Found binary at: $builtBinary"
          cp "$builtBinary" $out/bin/my-taffybar
        else
          echo "Error: Could not find built binary"
          echo "Contents of current directory:"
          find . -name "my-taffybar" -type f
          exit 1
        fi
      fi
    else
      echo "Error: cabal command not available"
      exit 1
    fi

    # Make sure the binary is executable
    chmod +x $out/bin/my-taffybar
  '';

  # Keep this if you're sure the binary works in your environment
  # Remove if you encounter dynamic linking issues
  dontPatchELF = true;
}
