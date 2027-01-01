{
  inputs,
  host,
  ...
}: let
  localModel = import ../ollama/pi-model.nix;
  localModelRef = "ollama-local/${localModel.id}";
in {
  includes = ["ollama"];

  darwin = {
    home = [
      ({pkgs, ...}: {
        home.packages = [pkgs.poke-token-bar];
      })
    ];
  };
  home = [
    (
      {
        config,
        pkgs,
        ...
      }: let
        piPermissionModeConfig = import ./permission-mode.nix;
        torpiLauncherSource = pkgs.replaceVars ./torpi-launcher.mjs {
          curl = "${pkgs.curl}/bin/curl";
          privoxy = "${pkgs.privoxy}/bin/privoxy";
          privoxyConfigDir = "${pkgs.privoxy}/etc";
          tor = "${pkgs.tor}/bin/tor";
        };
        # Pi uses ripgrep for its grep tool; Linux sandbox modes need bwrap/socat.
        piRuntimePathPackages =
          [pkgs.ripgrep]
          ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            pkgs.bubblewrap
            pkgs.socat
          ];
        # Seed the extension's session-start fallback while preserving any mode
        # forwarded to child Pi processes.
        pi = pkgs.symlinkJoin {
          name = "pi";
          paths = [inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi];
          nativeBuildInputs = [pkgs.makeWrapper];
          postBuild = ''
            wrapProgram $out/bin/pi \
              --set PI_SKIP_VERSION_CHECK 1 \
              --prefix PATH : ${pkgs.lib.makeBinPath piRuntimePathPackages} \
              --run '
                export PI_PERMISSION_MODE="''${PI_PERMISSION_MODE:-${piPermissionModeConfig.defaultMode}}"
                export CONTEXT7_API_KEY="$(${pkgs.coreutils}/bin/cat ${config.age.secrets."context7-api-key".path})"
              '
          '';
        };
        torpi = pkgs.writeShellScriptBin "torpi" ''
          exec ${pkgs.nodejs}/bin/node ${torpiLauncherSource} ${pi}/bin/pi "$@"
        '';
      in {
        imports = [(import ../../../lib/agenix/hm.nix {inherit inputs host;})];

        age.secrets = {
          context7-api-key.file = ./secrets/context7-api-key.age;
        };

        home = {
          packages = [
            pkgs.nodejs
            pi
            torpi
          ];

          file = {
            ".pi/agent/AGENTS.md".source = ../../../files/AGENTS.md;
            ".pi/agent/settings.json".text = builtins.toJSON {
              defaultProvider = "openai";
              defaultModel = "gpt-6-luna";
              defaultThinkingLevel = "max";
              defaultProjectTrust = "ask";
              enableInstallTelemetry = false;
              tuiMode = "regular";
              theme = "gruvbox";
              enabledModels = [
                "gpt-6.3-astra"
                "gpt-6.2-sol"
                "gpt-6-luna"
                "openrouter/z-ai/glm-5.2"
                "ollama/qwen3.5:4b"
                localModelRef
              ];
              compaction.modelOverrides.${localModelRef} = {
                reserveTokens = 4096;
                keepRecentTokens = 2048;
              };
              packages = [
                "npm:@graelo/pi-vim"
                "npm:@nijaru/pi-fast-mode"
                "https://github.com/BeLeap/i-have-adhd-and-aphantasia"
                "npm:@upstash/context7-pi"
                "npm:pi-btw"
                "npm:pi-chrome"
                "npm:pi-notify"
                "npm:pi-permission-modes"
                "npm:pi-web-access"
                "https://github.com/tmustier/pi-queue-steer"
                "npm:pi-title-renamer"
                "https://github.com/monotykamary/pi-invisible-continue"
                "npm:pi-context-view"
              ];
            };
            ".pi/agent/models.json".text = builtins.toJSON {
              providers = {
                ollama = {
                  baseUrl = "http://beleap-macmini:11434/v1";
                  api = "openai-completions";
                  apiKey = "ollama";
                  compat = {
                    supportsDeveloperRole = false;
                    supportsReasoningEffort = false;
                    maxTokensField = "max_tokens";
                  };
                  models = [
                    {
                      id = "qwen3.5:4b";
                      name = "Qwen3.5 4B (beleap-macmini)";
                      reasoning = false;
                      input = ["text" "image"];
                      contextWindow = 32768;
                      maxTokens = 4096;
                      samplingParams = {
                        reasoning_effort = "none";
                      };
                      cost = {
                        input = 0;
                        output = 0;
                        cacheRead = 0;
                        cacheWrite = 0;
                      };
                    }
                  ];
                };
                ollama-local = {
                  baseUrl = "http://127.0.0.1:11434/v1";
                  api = "openai-completions";
                  apiKey = "ollama";
                  compat = {
                    supportsDeveloperRole = false;
                    maxTokensField = "max_tokens";
                  };
                  models = [localModel];
                };
              };
            };
            ".pi/agent/permission-mode/permission-mode.json".text = builtins.toJSON piPermissionModeConfig;
            ".pi/agent/extensions/notify-osc.ts".source = ./notify-osc.ts;
            ".pi/agent/extensions/session-id-footer.ts".source = ./session-id-footer.ts;
            ".pi/agent/extensions/tor-status.ts".source = ./tor-status.ts;
            ".pi/agent/themes/gruvbox.json".source = ./gruvbox.json;
          };
        };
      }
    )
  ];
}
