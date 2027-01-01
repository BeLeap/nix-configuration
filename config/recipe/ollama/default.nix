{host, ...}: let
  piModel = import ./pi-model.nix;
  ollama = "/opt/homebrew/bin/ollama";
  servesSharedOllama = host.name == "beleap-macmini";
in {
  nixos.system = [
    ({pkgs, ...}: {
      services.ollama = {
        enable = true;
        host = "127.0.0.1";
        package = pkgs.unstable.ollama;
        loadModels = [piModel.id];
        environmentVariables = {
          OLLAMA_CONTEXT_LENGTH = toString piModel.contextWindow;
          OLLAMA_NUM_PARALLEL = "1";
          OLLAMA_MAX_LOADED_MODELS = "1";
          OLLAMA_NO_CLOUD = "1";
        };
      };
    })
  ];

  darwin = {
    system = [
      (_: {
        homebrew.brews = ["ollama"];
      })
    ];

    home = [
      ({pkgs, ...}: let
        pullPiModel = pkgs.writeShellScript "ollama-pull-pi-model" ''
          export OLLAMA_HOST=127.0.0.1:11434
          for attempt in {1..60}; do
            if ${ollama} list >/dev/null 2>&1; then
              if ${ollama} show ${pkgs.lib.escapeShellArg piModel.id} >/dev/null 2>&1; then
                exit 0
              fi
              exec ${ollama} pull ${pkgs.lib.escapeShellArg piModel.id}
            fi
            sleep 1
          done
          echo "Ollama did not start listening on $OLLAMA_HOST" >&2
          exit 1
        '';
      in {
        launchd.agents.ollama = {
          enable = true;
          config = {
            Program = ollama;
            ProgramArguments = ["serve"];
            KeepAlive = true;
            RunAtLoad = true;
            StandardOutPath = "/tmp/ollama.out.log";
            StandardErrorPath = "/tmp/ollama.err.log";
            EnvironmentVariables = {
              # Keep serving the existing shared Qwen provider on the Mac mini.
              OLLAMA_HOST =
                if servesSharedOllama
                then "0.0.0.0:11434"
                else "127.0.0.1:11434";
              OLLAMA_CONTEXT_LENGTH =
                if servesSharedOllama
                then "32768"
                else toString piModel.contextWindow;
              OLLAMA_NUM_PARALLEL = "1";
              OLLAMA_MAX_LOADED_MODELS = "1";
              OLLAMA_NO_CLOUD = "1";
            };
          };
        };
        launchd.agents.ollama-pi-model = {
          enable = true;
          config = {
            ProgramArguments = ["${pullPiModel}"];
            RunAtLoad = true;
            StartInterval = 3600;
            StandardOutPath = "/tmp/ollama-pi-model.out.log";
            StandardErrorPath = "/tmp/ollama-pi-model.err.log";
          };
        };
      })
    ];
  };
}
