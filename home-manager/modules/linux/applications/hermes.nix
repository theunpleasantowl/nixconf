{ config, lib, osConfig ? { }, ... }:
let
  isNeptune = (osConfig.networking.hostName or "") == "neptune";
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
    settings = lib.optionalAttrs isNeptune {
      # Neptune-only: managed local model (Qwen4 35B-A3B via llama.cpp).
      local_runtime = {
        enabled = true;
        backend = "auto";
      };
      model = {
        provider = "llamacpp";
        default = "Qwen4-35B-A3B-UD-IQ4_XS";
      };
    };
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
}
