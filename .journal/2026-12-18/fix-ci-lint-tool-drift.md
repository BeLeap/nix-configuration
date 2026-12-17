# Fix CI lint-tool version drift

## Outcome

- Diagnosed Actions run 49703663851, job 153106884706: the `check` job failed only at Alejandra's formatting check for `tests/recipe-graph.nix` (exit code 2). Nix installation and formatter startup succeeded.
- CI invoked floating `nixpkgs#alejandra`, which resolved to Alejandra 5.0.0 in the run. The repository's locked development shell provides Alejandra 4.1.0; the file passes 4.1.0 but fails 5.0.0. This is formatter-version drift, not a Nix parse/test/build failure.
- Updated `.github/workflows/build.yml` to run Alejandra, Deadnix, and Statix from the repository's flake-locked development shell via `nix develop --accept-flake-config`, keeping the CI lint tool versions aligned with the lock file.

## Validation

- `nix develop --accept-flake-config --command alejandra --check .`: passed (Alejandra 4.1.0).
- `nix develop --accept-flake-config --command deadnix --fail .`: passed.
- `nix develop --accept-flake-config --command statix check .`: passed.
- Confirmed the unlocked upstream Alejandra 5.0.0 check reproduces the CI failure on `tests/recipe-graph.nix`.
