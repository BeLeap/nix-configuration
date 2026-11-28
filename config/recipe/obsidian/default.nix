_: {
  darwin = {
    home = [
      ({pkgs, ...}: let
        typewriterMode = pkgs.callPackage ./typewriter-mode.nix {};
      in {
        programs.obsidian = {
          enable = true;
          vaults.obsidian = {
            enable = true;
            target = "Documents/Obsidian";
            settings.communityPlugins = [typewriterMode];
            settings.extraFiles."daily-notes.json".text = builtins.toJSON {
              folder = "01_Journal";
            };
          };
        };
      })
    ];
    system = [
      ({pkgs, ...}: {
        system.defaults.dock.persistent-apps = [
          {app = "${pkgs.obsidian}/Applications/Obsidian.app";}
        ];
      })
    ];
  };
}
