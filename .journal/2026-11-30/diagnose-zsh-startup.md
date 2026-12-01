# Diagnose Slow Zsh Startup

- Found duplicate completion initialization. Nix-Darwin's `/etc/zshrc:23` runs `compinit`; Home Manager's `~/.zshrc:8` runs it again. `config/recipe/zsh/default.nix` enables Zsh at both system and Home Manager scope.
- PTY startup without prompt averaged 3.23 seconds across three normal runs. Setting `NOSYSZSHRC=1` reduced the Home Manager-only median to 1.02 seconds.
- PTY startup through the first prompt averaged 5.26 seconds normally and 0.99 seconds with `NOSYSZSHRC=1`.
- `zprof` recorded two `compinit` calls totaling 4.12 seconds. Those calls also ran `compdump` twice (1.97 seconds total), `compdef` 1,740 times (0.81 seconds), and `compaudit` four times (0.30 seconds). The existing `~/.zcompdump` lists 3,060 completion files.
- Secondary command costs were small: Homebrew `shellenv` took 0.02 seconds, and `starship prompt` took 0.03 seconds in the current repository.
- No shell configuration changed. Recommended follow-up: configure one layer to own completion initialization, then recheck startup and Kubectl completion.

## Follow-up: keep system completion initialization

- Added `programs.zsh.enableCompletion = false;` to the Home Manager block in `config/recipe/zsh/default.nix`. The Nix-Darwin system completion setting remains enabled.
- This keeps the existing system `compinit` and removes only Home Manager's duplicate call. The choice is minimal for this configuration, not a general rule that Home Manager should own less completion setup.
- Validation passed: Alejandra formatting check. Nix evaluation returned Home Manager `enableCompletion = false` and system `enableCompletion = true`.
- `nh darwin switch` has not run. The active `~/.zshrc` still uses the previous generation until the configuration is activated.
