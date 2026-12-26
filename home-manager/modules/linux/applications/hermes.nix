{ config, inputs, lib, osConfig ? { }, pkgs, system, ... }:
let
  isNeptune = (osConfig.networking.hostName or "") == "neptune";
  qwenModelId = "Qwen4-35B-A3B-UD-IQ4_XS";
  # Hermes publishes the llama.cpp pin as a Nix package. The upstream archive
  # also needs these Nix libraries for its Vulkan server and loader; adding
  # them here lets autoPatchelf fix every ELF reference at build time.
  qwenRuntime = inputs.hermes-agent.packages.${system}.pm-llamacpp-vulkan.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.openssl pkgs.vulkan-loader ];
  });
  qwenFiles = {
    shard1 = pkgs.fetchurl {
      name = "Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf";
      url = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/85a51187d937d87d799be9a10fa30732ee31432c/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf";
      hash = "sha256-UT0CnIwmfuB8nWdC3ZlYYpu3PUBGYEUkzjpnNLgTEgw=";
    };
    shard2 = pkgs.fetchurl {
      name = "Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf";
      url = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/85a51187d937d87d799be9a10fa30732ee31432c/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf";
      hash = "sha256-QZuThW55pvIzgWDZjTtrdQQsV3hq+SwwEEBbe4CNxLQ=";
    };
    mmproj = pkgs.fetchurl {
      name = "mmproj-BF16.gguf";
      url = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/85a51187d937d87d799be9a10fa30732ee31432c/mmproj-BF16.gguf";
      hash = "sha256-2zzO9ydJMnK9M4yoej4YbKr1/kQhGN4cVh9+B6wVpw4=";
    };
  };
  qwenModel = pkgs.runCommand "qwen4-35b-a3b-ud-iq4-xs" { } ''
    mkdir -p "$out"
    ln -s ${qwenFiles.shard1} "$out/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"
    ln -s ${qwenFiles.shard2} "$out/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf"
    ln -s ${qwenFiles.mmproj} "$out/mmproj-BF16.gguf"
  '';
  hasHermesSecrets =
    builtins.hasAttr "hermes/endpoint" config.sops.secrets
    && builtins.hasAttr "hermes/session_token" config.sops.secrets;
  hasHermesEnv = builtins.hasAttr "hermes/env" config.sops.secrets;
in
{
  # Hermes Agent (Nous Research) - CLI + Desktop.
  # Docs: https://hermesagent.com/docs/getting-started/nix-setup
  programs.hermes-agent = {
    enable = true;
    desktop.enable = true;
  };

  # Declarative config (proper Nix setup; no configFile escape hatch).
  # Secrets stay in sops-decrypted env file, not in the Nix store.
  services.hermes-agent = {
    enable = true;
    # Keep the local Hermes backend only on Neptune, where it serves Qwen.
    gateway.enable = isNeptune;
    backend.mode = if isNeptune then "serve" else "none";
    settings = lib.optionalAttrs isNeptune {
      # Neptune-only: use the separately Nix-managed llama-server below.
      # Hermes connects through the documented explicit llama.cpp endpoint.
      local_runtime = {
        enabled = false;
        backend = "vulkan";
      };
      model = {
        provider = "llamacpp";
        default = qwenModelId;
      };
      providers.llamacpp = {
        base_url = "http://127.0.0.1:8081/v1";
        model = qwenModelId;
      };
    };
    extraPackages = lib.optionals isNeptune [ qwenRuntime ];
    # Edit secrets with:
    #   sops home-manager/users/hibiki/secrets/secrets.yaml
    environmentFiles = lib.optionals hasHermesEnv [
      config.sops.secrets."hermes/env".path
    ];
  };

  # Hermes remote gateway connection (secrets from sops).
  # Manual desktop/web setup:
  #   URL:       contents of $HERMES_GATEWAY_ENDPOINT_FILE
  #   Auth mode: Session token
  #   Token:     contents of $HERMES_SESSION_TOKEN_FILE
  home.sessionVariables = lib.mkIf hasHermesSecrets {
    HERMES_GATEWAY_ENDPOINT_FILE = config.sops.secrets."hermes/endpoint".path;
    HERMES_SESSION_TOKEN_FILE = config.sops.secrets."hermes/session_token".path;
  };

  # The service and its immutable model weights are Nix-managed. Nothing is
  # installed into Hermes's writable PM runtime store.
  systemd.user.services.hermes-qwen-local = lib.mkIf isNeptune {
    Unit = {
      Description = "Hermes local Qwen4 llama.cpp server";
      After = [ "network.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${qwenRuntime}/bin/llama-server --model ${qwenModel}/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf --mmproj ${qwenModel}/mmproj-BF16.gguf --alias ${qwenModelId} --host 127.0.0.1 --port 8081 --ctx-size 65536 --n-gpu-layers auto --parallel 1 --jinja";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
