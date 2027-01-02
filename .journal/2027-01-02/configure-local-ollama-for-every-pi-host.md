# Configure local Ollama for every Pi host

## Outcome

- Made the shared Pi recipe include the Ollama recipe so every configured Pi host gets its own local Ollama service.
- Pointed Pi's Ollama provider at `127.0.0.1:11434` and renamed the model label to `Qwen3.5 4B (local Ollama)`.
- Kept Darwin Ollama listeners on loopback and disabled cloud features; added a loopback-only NixOS service with firewall access disabled and cloud features disabled.
- Updated `torpi`'s Privoxy direct exception from the former Mac mini/Tailscale endpoint to local `127.0.0.1:11434`, preserving its sandbox boundary while keeping local inference off Tor.

## Validation

- Alejandra check, Nix parsing, and `node --check config/recipe/pi/torpi-launcher.mjs` passed.
- Evaluated Pi provider and local Ollama service settings for all three Darwin and all four NixOS host configurations.
- Built all three Darwin systems and the aarch64-darwin recipe-graph check successfully.
- Full NixOS toplevel evaluation remains blocked by the existing `pkgs.unstable.utm` package being unavailable on `aarch64-linux` in the shared development recipe; the changed NixOS Ollama and Pi settings evaluated successfully.

## Follow-up

- Model pulls remain explicit to avoid adding network-dependent activation/startup behavior. After applying the configuration on each host, run `ollama pull qwen3.5:4b` once.
- NixOS VM profiles currently allocate 4 GiB; monitor memory use with the 4B model and lower the model size if a VM cannot load it comfortably.

## Validation update after rebasing onto current master

- Alejandra, Nix parsing, Node syntax, and generated Pi/Ollama setting evaluations passed for all seven hosts after the rebase.
- The full Darwin build against the updated flake lock exceeded the 30-minute command timeout. A focused M1 Air build was then stopped while still fetching/building a 1.3 GiB dependency closure. The all-three-Darwin build and recipe-graph check passed before the rebase, against the prior lock state.
