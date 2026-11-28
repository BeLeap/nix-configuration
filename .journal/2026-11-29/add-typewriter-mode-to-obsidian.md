# Add Typewriter Mode to Obsidian

- Added `config/recipe/obsidian/typewriter-mode.nix` to package Typewriter Mode 1.6.1 from the upstream release ZIP.
- Pinned the release ZIP with its SHA-256 SRI hash.
- Enabled the package in `programs.obsidian.vaults.personal.settings.communityPlugins`.
- Home Manager generates `.obsidian/community-plugins.json` with `typewriter-mode` and links the plugin files from the Nix store.

## Validation

- `nix build --no-link .#darwinConfigurations.beleap-m1air.system`: passed.
- `nix eval --raw .#darwinConfigurations.beleap-macmini.system.drvPath`: passed.
- `nix fmt -- --check config/recipe/obsidian/default.nix config/recipe/obsidian/typewriter-mode.nix`: passed.
- `nix-instantiate --parse` passed for both changed Nix files.
- The built plugin package contains `main.js`, `manifest.json`, and `styles.css`.
- The generated community plugin registry contains `typewriter-mode`.
- No Obsidian activation or system switch ran.
