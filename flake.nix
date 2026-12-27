{
  description = "WigAI: MCP server extension for Bitwig Studio, built from source";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        default = wigai-full;
        wigai-full = pkgs.callPackage ./nix/package.nix {
          src = self;
          version = "0.16.0-fortesoft.${self.shortRev or self.dirtyShortRev or "dev"}";
        };
      });

      apps = forAllSystems (pkgs: {
        update-deps = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.wigai-full.mitmCache.updateScript}";
          meta.description = "Regenerate nix/deps.json after changing Gradle dependencies";
        };
      });

      homeManagerModules.default = import ./nix/home-manager.nix self;

      checks = forAllSystems (pkgs: {
        inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) wigai-full;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.jdk21
            pkgs.git
          ];
        };
      });
    };
}
