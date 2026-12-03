{
  isStandalone ? true,
  lib,
  pkgs,
  ...
}:
{
  stylix = {
    targets.wayprompt.enable = false;
    # Not used, and the target still sets the removed `programs.rofi.font`
    # option, which Home Manager warns about.
    targets.rofi.enable = false;
  } // lib.optionalAttrs isStandalone {
    enable = lib.mkDefault true;
    base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/katy.yaml";
    polarity = lib.mkDefault "dark";
  };
}
