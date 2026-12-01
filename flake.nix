{
  description = "BeLeap personal nix configurations";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
      "https://beleap-nix-overlay.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "beleap-nix-overlay.cachix.org-1:SJdfYkwp5t+YoeraOtUcqyKIxvnWQ1GdiNoC21F+En0="
    ];
  };

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-darwin.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nixpkgs-master.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    nix-mac-app-identity = {
      url = "github:natsukium/nix-mac-app-identity";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    aerospace-scratchpad = {
      # v0.7.1 packaging fix, published after the release tag.
      url = "github:cristianoliveira/aerospace-scratchpad/5a21995dba7ad7a04c79a421c78a5b8eeeeb5f07";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    any-lsp = {
      url = "github:BeLeap/any-lsp";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-darwin = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    hanadia-mono = {
      url = "github:BeLeap/hanadia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix.url = "github:ryantm/agenix";
    llm-agents.url = "github:numtide/llm-agents.nix";
    beleap-overlay.url = "github:BeLeap/nix-overlay";
    direnv-overlay.url = "github:BeLeap/direnv-overlay";
    direnv-instant.url = "github:Mic92/direnv-instant/1.2.0";
    jj-starship.url = "github:dmmulroy/jj-starship/v0.7.1";
    try.url = "github:tobi/try/v1.9.0";
    nixvim.url = "github:nix-community/nixvim";
  };

  outputs = inputs @ {nixpkgs, ...}: let
    lib = inputs.nixpkgs.lib;
    mkHost = import ./lib/metadata.nix {inherit lib;};
    hosts = map mkHost (import ./config/hosts.nix);
    systems = lib.unique (map (host: host.platform) hosts);
  in
    (import ./lib/build-configs.nix {
      inherit inputs lib;
    })
    hosts
    // {
      formatter = lib.genAttrs systems (system: (import nixpkgs {inherit system;}).alejandra);
      devShells = lib.genAttrs systems (system: let
        pkgs = import nixpkgs {inherit system;};
      in {
        default = pkgs.mkShell {
          packages = with pkgs; [
            alejandra
            deadnix
            statix
          ];
        };
      });

      checks = lib.genAttrs systems (system: let
        pkgs = import nixpkgs {inherit system;};
        recipeGraphTests = import ./tests/recipe-graph.nix {inherit lib;};
      in {
        recipe-graph = assert builtins.deepSeq recipeGraphTests true; pkgs.runCommand "recipe-graph-tests" {} "touch $out";
      });
    };
}
