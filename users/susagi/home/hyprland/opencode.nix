{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib) getExe;
in
{
  programs = {
    opencode = {
      enable = true;
      enableMcpIntegration = config.programs.mcp.enable;
      skills = {
        logseq-second-brain = ./skills/logseq-second-brain;
      };
      settings = {
        autoshare = false;
        autoupdate = false;
        permission = {
          external_directory = {
            "/nix/store/**" = "allow";
            "/home/susagi/Documents/logseq/**" = "allow";
          };
        };
        model = "deepseek/deepseek-v4.1-flash-1017";
        provider = {
          openrouter = {
            name = "Openrouter";
            # npm = "@ai-sdk/openai-compatible";
            options = {
              baseURL = "https://openrouter.ai/api/v1";
              apiKey = "{env:OPENROUTER_KEY}";
            };
            models = {
              "deepseek/deepseek-v4.1-flash-1017" = {
                name = "DeepSeek V4.1 Flash";
                tool_call = true;
              };
              # "deepseek/deepseek-v4-pro" = {
              #   name = "DeepSeek V4 Pro";
              #   tool_call = true;
              # };
            };
          };
          gwdg = {

            name = "GWDG";
            # npm = "@ai-sdk/openai-compatible";
            options = {
              baseURL = "https://chat-ai.academiccloud.de/v1";
              apiKey = "{env:GWDG_KEY}";
            };
            models = {
              "deepseek-v4.1-flash-1017" = {
                name = "DeepSeek V4.1 Flash";
                tool_call = true;
              };
              "glm-5.3-flash" = {
                name = "GLM 5.3 Flash";
                tool_call = true;
              };
            };
          };
          kiconnect = {
            name = "KIConnect NRW";
            # npm = "@ai-sdk/openai-compatible";
            options = {
              baseURL = "https://chat.kiconnect.nrw/api/v1";
              apiKey = "{env:KICONNECT_KEY}";
            };
            models = {
              "gemma-4-31b-it" = {
                name = "Gemma 4 31B IT";
                tool_call = true;
              };
              "glm-5.3-flash" = {
                name = "GLM 5.3 Flash";
                tool_call = true;
              };
              "mistralai-mistral-small-4-119b-2603" = {
                name = "Mistral Small 4 119B";
                tool_call = true;
              };
              "openai-gpt-5.6-luna" = {
                name = "GPT-5.6 Luna";
                tool_call = true;
              };
              "openai-gpt-5.6-sol" = {
                name = "GPT-5.6 Sol";
                tool_call = true;
              };
              "qwen3.5-397b-a17b" = {
                name = "Qwen 3.5 397B A17B";
                tool_call = true;
              };
              "qwen3.8-27b" = {
                name = "Qwen 3.8 27B";
                tool_call = true;
              };
              "qwen3-omni-30b-a3b-instruct" = {
                name = "Qwen3 Omni 30B A3B Instruct";
                tool_call = true;
              };
            };
          };
        };
      };
    };

    mcp = {
      enable = true;
      servers = {
        # embedded-debugger = {
        #   command = getExe pkgs.synix.embedded-debugger-mcp;
        #   env = {
        #     RUST_LOG = "info";
        #   };
        # };
        # forgejo = {
        #   command = getExe pkgs.forgejo-mcp;
        #   args = [
        #     "--transport"
        #     "stdio"
        #     "--url"
        #     "https://git.sid.ovh"
        #   ];
        #   env = {
        #     FORGEJO_USER_AGENT = "forgejo-mcp/1.0.0";
        #   };
        #   envFile = config.sops.templates.forgejo-mcp-env-file.path;
        # };
        nixos = {
          command = getExe pkgs.mcp-nixos;
        };
        playwright = {
          command = getExe pkgs.playwright-mcp;
          args = [
            "--headless"
            "--user-data-dir"
            "${config.xdg.cacheHome}/playwright-mcp"
          ];
        };
      };
    };

    zsh.initContent = ''
      source ${config.sops.templates.openrouter-env.path}
      source ${config.sops.templates.gwdg-env.path}
      source ${config.sops.templates.kiconnect-env.path}
    '';
  };

  sops = {
    secrets.openrouter-api-key = { };
    templates.openrouter-env.content = ''
      export OPENROUTER_KEY=${config.sops.placeholder.openrouter-api-key}
    '';

    secrets.gwdg-api-key = { };
    templates.gwdg-env.content = ''
      export GWDG_KEY=${config.sops.placeholder.gwdg-api-key}
    '';

    secrets.kiconnect-api-key = { };
    templates.kiconnect-env.content = ''
      export KICONNECT_KEY=${config.sops.placeholder.kiconnect-api-key}
    '';

    # secrets.-api-key = { };
    # templates.requesty-env.content = ''
    #   export REQUESTY_API_KEY=${config.sops.placeholder.requesty-api-key}
    # '';

    # secrets.forgejo-mcp-access-token = { };
    # templates.forgejo-mcp-env-file.content = ''
    #   FORGEJO_ACCESS_TOKEN=${config.sops.placeholder.forgejo-mcp-access-token}
    # '';
  };
}
