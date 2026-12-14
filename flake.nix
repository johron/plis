{
  description = "Zig development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zig.url = "github:mitchellh/zig-overlay";
    zls = {
      url = "github:zigtools/zls";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.zig-overlay.follows = "zig";
    };
  };

  outputs =
    {
      nixpkgs,
      zig,
      zls,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f {
            pkgs = import nixpkgs {
              inherit system;
              overlays = [ zig.overlays.default ];
            };
            inherit system;
          }
        );
    in
    {
      packages = forAllSystems (
        { pkgs, ... }: {
          default = pkgs.stdenvNoCC.mkDerivation {
            pname = "plis";
            version = "0.1.0";

            src = pkgs.lib.cleanSource ./.;

            nativeBuildInputs = [
              pkgs.zigpkgs."0.17.1"
              pkgs.makeWrapper
            ];

            dontConfigure = true;

            buildPhase = ''
              runHook preBuild

              export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/zig-cache"
              export ZIG_LOCAL_CACHE_DIR="$TMPDIR/zig-local-cache"

              zig build \
                --prefix "$out" \
                -Doptimize=ReleaseFast

              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              wrapProgram "$out/bin/plis" \
                --prefix PATH : ${
                  pkgs.lib.makeBinPath [
                    pkgs.fish
                    pkgs.git
                  ]
                }

              runHook postInstall
            '';
          };
        }
      );

      devShells = forAllSystems (
        { pkgs, system }: {
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.zigpkgs."0.17.1"
              zls.packages.${system}.zls
              pkgs.fish
              pkgs.git
            ];
          };
        }
      );
    };
}
