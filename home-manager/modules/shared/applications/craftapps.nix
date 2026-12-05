# The apps are storytold's clean-room takes on familiar creative tools:
#   photocraft  -> Photoshop
#   filmcraft   -> Premiere Pro
#   wordcraft   -> Word
#   gridcraft   -> Excel
#   deckcraft   -> PowerPoint
#   soundcraft  -> Pro Tools
{ lib, pkgs, ... }:
{
  home.packages =
    with pkgs;
    [
      photocraft
      filmcraft
      wordcraft
      gridcraft
      deckcraft
    ]
    # nixpkgs' soundcraft unconditionally depends on Linux-only ALSA/X11 libraries.
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      soundcraft
    ];
}
