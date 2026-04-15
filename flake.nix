{
  description = "Auggie CLI Client by Augment Code";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
        lib = pkgs.lib;
        pname = "auggie";
        version = "0.24.0";

        auggie = pkgs.stdenvNoCC.mkDerivation {
          inherit pname version;

          src = pkgs.fetchurl {
            url = "https://registry.npmjs.org/@augmentcode/auggie/-/auggie-${version}.tgz";
            hash = "sha256-wYTMLMyZXxCrJVj0cBk99W77IdpxQMXzdnIMIWpRnFQ=";
          };

          sourceRoot = "package";

          nativeBuildInputs = with pkgs; [
            makeWrapper
          ];

          installPhase = ''
            runHook preInstall

            mkdir -p "$out/bin" "$out/share/${pname}"
            cp -r . $out/share/$pname

            makeWrapper ${pkgs.nodejs_22}/bin/node "$out/bin/auggie" \
              --set-default AUGMENT_DISABLE_AUTO_UPDATE 1 \
              --add-flags $out/share/${pname}/augment.mjs
            
            runHook postInstall
          '';
          
          meta = {
            description = "Auggie CLI Client by Augment Code";
            homepage = "https://augmentcode.com";
            mainProgram = pname;
            platforms = lib.platforms.linux ++ lib.platforms.darwin;
            license = lib.licenses.unfree;
          };
        };
      in {
        packages.default = auggie;
        packages.auggie = auggie;

        apps.default = flake-utils.lib.mkApp {
          drv = auggie;
        };

        checks.default = pkgs.testers.testVersion {
          package = auggie;
        };

        devShells.default = pkgs.mkShell {
          packages = [
            auggie
          ];
        };
      });
}
