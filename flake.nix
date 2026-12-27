{
  description = "vtdo";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/e7a3ca8092b61ff85b6a45bf863ea2b2d6a661b3";
    lean4-nix = {
      url = "github:heartpunk/lean4-nix/71d7ab05cf5c7048ce8604c9958e60543f9f5f33";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, lean4-nix, ... }:
    let
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor = system: import nixpkgs {
        inherit system;
        overlays = [
          (lean4-nix.readToolchainFile {
            toolchain = ./lean-toolchain;
            binary = true;
          })
        ];
      };
    in {
      devShells = forAllSystems (system:
        let pkgs = pkgsFor system;
        in {
          default = pkgs.mkShell {
            packages = [ pkgs.lean pkgs.mystmd pkgs.nodejs ];
          };
        });
    };
}
