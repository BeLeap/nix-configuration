# Add WezTerm scrollback editor key in copy mode

- Bound unmodified `e` in WezTerm's existing default copy-mode key table to capture the pane's scrollback and open it read-only at the end in Neovim in a new tab; the temporary file is removed when Neovim exits.
- Validated by loading `config/recipe/wezterm/wezterm.lua` with `wezterm show-keys --lua --key-table copy_mode`; it emitted `e` as the custom callback action. `jj diff --check` is not supported by the installed jj version; reviewed the focused diff instead.
