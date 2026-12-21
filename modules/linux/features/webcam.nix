{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.features.linux.webcam;
in
{
  options.features.linux.webcam = {
    enable = lib.mkEnableOption "webcam controls and utilities";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.cameractrls-gtk4
      pkgs.v4l-utils
    ];
  };
}
