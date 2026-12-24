{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.features.remote-access;
in
{
  options.features.remote-access = {
    ssh = {
      enable = lib.mkEnableOption "SSH server";
    };

    rdp = {
      enable = lib.mkEnableOption "RDP access (GNOME Remote Desktop)";
    };

    sunshine = {
      enable = lib.mkEnableOption "Sunshine game streaming";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.ssh.enable {
      services.openssh = {
        enable = true;
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
        };
      };
    })

    (lib.mkIf cfg.rdp.enable {
      services.gnome.gnome-remote-desktop.enable = true;
      systemd.services.gnome-remote-desktop = {
        wantedBy = [ "graphical.target" ];
      };
      networking.firewall.allowedTCPPorts = [ 3389 ];
    })

    (lib.mkIf cfg.sunshine.enable {
      services.sunshine = {
        enable = true;
        autoStart = true;
        capSysAdmin = true;
        openFirewall = true;

        applications = {
          apps = [
            {
              name = "Desktop (Gamescope)";
              cmd = "${pkgs.gamescope}/bin/gamescope -f -W 2560 -H 1440 -- \
                 ${pkgs.bash}/bin/bash -c '${pkgs.xdg-utils}/bin/xdg-open about:blank'";
            }

            # Steam Big Picture
            {
              name = "Steam Big Picture";
              cmd = "${pkgs.gamescope}/bin/gamescope -f -W 2560 -H 1440 -- \
                 ${config.programs.steam.package}/bin/steam -bigpicture";
            }

            # RetroArch fullscreen
            {
              name = "RetroArch";
              cmd = "${pkgs.gamescope}/bin/gamescope -f -W 1920 -H 1080 -- \
                 ${pkgs.retroarch}/bin/retroarch -f";
            }
          ];
        };
      };
    })
  ];
}
