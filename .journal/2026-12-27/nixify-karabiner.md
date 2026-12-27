# Nix-manage Karabiner on all macOS hosts

- Added a `karabiner` recipe to all three Darwin hosts. It owns both the Karabiner configuration and the `karabiner-elements` Homebrew cask; the app remains installed through Brew rather than switching to the nix-darwin package.
- Home Manager links the entire Karabiner config directory (not just `karabiner.json`) so Karabiner can watch it. The committed config matches the live JSON at the final parity check and retains the device-specific NUT65 Right Option → F18 mapping.
- Validation passed: JSON parsing/parity, Alejandra, deadnix, statix, and `nix build` of `beleap-m1air`, `beleap-macmini`, and `csjang-m3pro` Darwin systems.
- No Darwin switch was run. The macOS F18 input-source shortcut is a separate OS preference and was not made declarative here.
- Kept the existing unrelated working-copy changes out of this task's commit.
