# Karabiner NUT65 input-source configuration check

- Inspected the existing Karabiner Home Manager recipe and host inclusion in `~/nix-configuration`.
- The managed `karabiner.json` has one NUT65 HID entry (keyboard + pointing device) with `right_option` → `f18`; the separate keyboard-only mapping is absent.
- The managed JSON and `~/.config/karabiner/karabiner.json` match semantically. No source config edit was needed.
- Validation: JSON parsing and `nix-instantiate --parse config/recipe/karabiner/default.nix` passed. No Darwin rebuild/switch was run.
- Existing unrelated Jujutsu working-copy changes were left untouched.
