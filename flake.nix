{
  description = "vtdo";

  inputs = {
    ifrl.url = "github:heartpunk/ifrl/5f67049576962b25e664515a1b1db4b8dc6eeb24";
    nixpkgs.url = "github:NixOS/nixpkgs/e7a3ca8092b61ff85b6a45bf863ea2b2d6a661b3";
    lean4-nix = {
      url = "github:heartpunk/lean4-nix/71d7ab05cf5c7048ce8604c9958e60543f9f5f33";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, lean4-nix, ifrl, ... }:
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
          # Use the same exact compiler store path as the IFRL worker for
          # ordinary CI. Keep the documentation shell and its platforms intact.
          ci = let
            tools = import ifrl.inputs.nixpkgs {
              inherit system;
              overlays = [ (ifrl.lib.lean4-nix.readToolchainFile {
                toolchain = ./lean-toolchain;
                binary = true;
              }) ];
            };
            bazel = import "${ifrl}/nix/bazel.nix" { pkgs = tools; };
          in tools.mkShellNoCC {
            packages = [ bazel tools.lean tools.git tools.python312 ];
            IFRL_SRC = ifrl.outPath;
          };
          default = pkgs.mkShell {
            packages = [ pkgs.lean pkgs.mystmd pkgs.nodejs ];
          };
        });
    };
}
