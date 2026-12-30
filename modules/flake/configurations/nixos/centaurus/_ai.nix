{ config, pkgs, ... }:
{
  # nixpkgs.config.rocmSupport = true;

  sops.secrets.searx-env = { };

  networking.firewall.allowedTCPPorts = [
    49374 # opencode
  ];

  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp-vulkan;
    settings = {
      host = "0.0.0.0";
      port = 11435;

      device = "Vulkan0";
      threads = 8;
      threads-batch = 8;
      parallel = 1;

      fit = "on";
      fit-target = 1024;

      models-max = 1;
      sleep-idle-seconds = 300;

      models-preset =
        let
          fetchHuggingFace =
            {
              repo,
              file,
              rev ? "main",
              sha256,
            }:
            toString (
              pkgs.fetchurl {
                url = "https://huggingface.co/${repo}/resolve/${rev}/${file}";
                inherit sha256;
              }
            );
          qwen4 = {
            repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
            rev = "5b8788d17dd22efd7ba0b78c05ac2d02ce35a121";
          };
        in
        toString (
          (pkgs.formats.ini { }).generate "models-preset.ini" {
            "Qwen4-35B-A3B" = {
              model = fetchHuggingFace {
                inherit (qwen4) repo rev;
                file = "Qwen4-35B-A3B-GSQ-RCO-Q4_K_S-00001-of-00002.gguf";
                sha256 = "1176f80cdc04a581ce8490405217ee98112fd96fec488d02d8bd6d4f4390f374";
              };
              ple = fetchHuggingFace {
                inherit (qwen4) repo rev;
                file = "ngram/Qwen4-35B-A3B-ngram-BF16.gguf";
                sha256 = "7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49";
              };
              mmproj = fetchHuggingFace {
                inherit (qwen4) repo rev;
                file = "mmproj-Qwen4-35B-A3B-BF16.gguf";
                sha256 = "93d26db1c905ea7fe0635cd85ff7622c477b94dc5d6fbe3f9926a14ad123d69a";
              };

              no-mmproj-offload = true;
              image-min-tokens = 1024;

              load-mode = "mmap";
              lazy-mode = "on";
              ctx-size = 262144;
              flash-attn = "on";
              cache-type-k = "q8_0";
              cache-type-v = "q8_0";

              spec-type = "draft-mtp";
              spec-draft-n-max = 2;

              batch-size = 2048;
              ubatch-size = 512;
              ctx-checkpoints = 8;
              checkpoint-min-step = 4096;

              temp = 1.0;
              top-p = 0.95;
              top-k = 20;
              min-p = 0.0;
              presence-penalty = 0.0;
              repeat-penalty = 1.0;
              reasoning = "on";
              reasoning-effort = "high";
              reasoning-budget = 2048;
            };
          }
        );
    };
  };

  # TODO https://github.com/NixOS/nixpkgs/issues/441531
  systemd.services.llama-cpp.environment = {
    XDG_CACHE_HOME = "/var/cache/llama-cpp";
    MESA_SHADER_CACHE_DIR = "/var/cache/llama-cpp";
  };

  services.searx = {
    enable = true;
    environmentFile = config.sops.secrets.searx-env.path;
    settings = {
      server = {
        bind_address = "127.0.0.1";
        port = 8888;
        secret_key = "$SEARX_SECRET_KEY";
        limiter = false;
      };
      search.formats = [
        "html"
        "json"
      ];
      use_default_settings.engines.keep_only = [
        "brave"
        "duckduckgo"
        "qwant"
        "wikipedia"
        "wikidata"
        "github"
        "stackoverflow"
        "arch linux wiki"
        "gentoo"
        "mdn"
        "pypi"
        "arxiv"
        "semantic scholar"
      ];
      engines = [
        {
          name = "qwant";
          disabled = false;
        }
      ];
    };
  };

  home-manager.users.koi = {
    programs = {
      opencode.settings.server.hostname = "0.0.0.0";

      pi-coding-agent = {
        settings = {
          defaultProvider = "llamacpp";
          defaultModel = "Qwen4-35B-A3B";
          defaultThinkingLevel = "high";
        };
        models.providers.llamacpp = {
          baseUrl = "http://localhost:${toString config.services.llama-cpp.settings.port}/v1";
          api = "openai-completions";
          apiKey = "none";
          models = [
            {
              id = "Qwen4-35B-A3B";
              name = "Qwen4 35B A3B (ISTA Q4_K_S)";
              reasoning = true;
              thinkingLevelMap = {
                off = null;
                minimal = null;
                medium = null;
                xhigh = "xhigh";
              };
              input = [
                "text"
                "image"
              ];
              contextWindow = 262144;
              maxTokens = 32768;
              cost = {
                input = 0.02;
                output = 0.15;
                cacheRead = 0;
                cacheWrite = 0;
              };
            }
          ];
        };
      };
    };

    home.file.".pi/agent/web-search.json".text = builtins.toJSON {
      provider = "searxng";
      searxngBaseUrl = "http://localhost:${toString config.services.searx.settings.server.port}";
      webSearch.allowedProviders = [ "searxng" ];
      fetchRouting.providers = [ "http" ];
      retrievalOnly = true;
    };
  };
}
