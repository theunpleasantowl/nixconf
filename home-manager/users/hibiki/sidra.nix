{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  colors = config.lib.stylix.colors or { };
  sidraSource = pkgs.writeText "sidra-linux.nix" (
    builtins.replaceStrings
      [ "sha256-K5ZRChpW6Slk39IX4vo4wGqd0D+tAWfgN0nSr+BFQK4=" ]
      [ "sha256-IziE9W956rVwmXU73qECzgZH/pJyqT4XHEkKv3KBi+0=" ]
      (builtins.readFile "${inputs.sidra}/nix/linux.nix")
  );
  sidraPackage =
    if pkgs.stdenv.hostPlatform.system == "x86_64-linux" then
      pkgs.callPackage sidraSource {
        version = (builtins.fromJSON (builtins.readFile "${inputs.sidra}/package.json")).version;
      }
    else
      inputs.sidra.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  programs.sidra = {
    enable = true;
    package = sidraPackage;
    settings = {
      storefront = "us";
      closeToTray.enabled = true;
      discord.enabled = true;
      musicService = "music";
      notifications.enabled = false;
      language = "en-US";
      theme = "custom";
      startPage = "new";
    };
    customTheme.dark = {
      accent = "#${colors.base0D}";
      accentHover = "#${colors.base0E}";
      base = "#${colors.base00}";
      crust = "#${colors.base02}";
      mantle = "#${colors.base01}";
      # Keep the Apple Music sidebar labels bright against its light sidebar
      # surface, as in Sidra's Dracula theme.
      overlay = "#f8f8f2";
      subtext0 = "#f8f8f2";
      subtext1 = "#f8f8f2";
      surface0 = "#${colors.base02}";
      surface1 = "#${colors.base03}";
      surface2 = "#${colors.base04}";
      text = "#f8f8f2";
    };
  };
}
