{ lib
, writers
, nix
}:

(writers.writePython3Bin "fat-nix-deps"
  {
    makeWrapperArgs = [ "--prefix" "PATH" ":" (lib.makeBinPath [ nix ]) ];
  }
  (builtins.readFile ./fat-nix-deps.py)).overrideAttrs {
  meta = {
    description = "Find what makes a NixOS closure large, and what removing each part frees";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "fat-nix-deps";
  };
}
