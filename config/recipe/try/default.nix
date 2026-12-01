{inputs, ...}: {
  home = [
    inputs.try.homeModules.default
    ({pkgs, ...}: let
      tryPackage = inputs.try.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        inherit (pkgs) ruby;
      };
    in {
      home.packages = [
        pkgs.ruby
        tryPackage
      ];
      programs.try = {
        enable = true;
        package = tryPackage;
        path = "~/ws";
      };
    })
  ];
}
