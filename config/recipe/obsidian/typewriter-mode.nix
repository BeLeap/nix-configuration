{
  fetchurl,
  stdenvNoCC,
  unzip,
}: let
  src = fetchurl {
    url = "https://github.com/davisriedel/obsidian-typewriter-mode/releases/download/1.6.1/obsidian-typewriter-mode.zip";
    hash = "sha256-v13l8yvHcfiinph9ptYt27yKEc7HOScEgYHyJS53PJ4=";
  };
in
  stdenvNoCC.mkDerivation {
    pname = "obsidian-typewriter-mode";
    version = "1.6.1";
    inherit src;

    nativeBuildInputs = [unzip];
    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      mkdir -p "$out"
      unzip -j "$src" \
        "obsidian-typewriter-mode/manifest.json" \
        "obsidian-typewriter-mode/main.js" \
        "obsidian-typewriter-mode/styles.css" \
        -d "$out"
    '';
  }
