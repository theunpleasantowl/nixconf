{
  inputs,
  lib,
  pkgs,
  system,
  osConfig ? null,
  ...
}:
let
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
  # Use the system string only for conditional imports (evaluated before pkgs is finalised).
  isLinuxImport = builtins.match ".*-linux" system != null;
  isDarwinImport = builtins.match ".*-darwin" system != null;

  # Use stdenv for everything else (the modern, non-deprecated approach).
  isLinux = pkgs.stdenv.hostPlatform.isLinux;

in
{
  imports = [
    ../../modules/shared
  ]
  # Conditionally import platform-specific modules
  ++ lib.optionals isLinuxImport [
    ../../modules/linux
  ]
  ++ lib.optionals isDarwinImport [
    ../../modules/darwin
  ];

  nixpkgs.config = {
    allowUnfree = true;
  };

  home.packages =
    with pkgs;
    [
      aria2
      browsh
      eza
      fastfetch
      fd
      ffmpeg
      git-extras
      glow
      jq
      lazygit
      nix-index
      stow
      sops
      sidraPackage
      yq-go
      yt-dlp
      weechat
      nethack
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      songrec
      ethtool
      strace
      iftop
      iotop
      lm_sensors
      lsof
      ltrace
      sysstat
      usbutils
      pciutils
    ]
    ++ lib.optionals (isLinux && (osConfig.networking.hostName or null) == "neptune") [
      lmstudio
    ];

  features = {
    media.enable = true;
  }
  // lib.optionalAttrs isLinux {
    ide.enable = true;
    #hydrus.enable = (osConfig.networking.hostName or null) == "neptune";
    gaming = {
      enable = true;
      retroarch = true;
      emulators = false;
      rpcs3 = false;
      extraGames = true;
    };
  };

  programs.home-manager.enable = true;
}
// lib.optionalAttrs isLinuxImport {
  wm.gnome.enable = true;
}
