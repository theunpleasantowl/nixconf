{ pkgs, ... }:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];
  system.stateVersion = "26.11";

  # Networking
  networking.hostName = "shirou";
  networking.networkmanager.enable = true;

  nix.settings.trusted-users = [
    "root"
    "@wheel"
  ];

  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      vpl-gpu-rt
      intel-media-driver
    ];
  };

  # Packages
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  features = {
    gaming = {
      enable = true;
      steam.enable = true;
    };

    linux = {
      printing.enable = true;
      bluetooth.enable = true;
      fwupd.enable = true;
      wifi.enable = true;
      webcam.enable = true;

      desktop = {
        gnome.enable = true;
        hyprland.enable = true;
      };
      proton.enable = true;

      snapper = {
        enable = true;
        configs = {
          home = {
            subvolume = "/home";
          };
        };
      };
    };
  };
}
