{ pkgs, unstable, ... }:

{
  fonts = {
    packages = with pkgs; [
      inter
      noto-fonts
      noto-fonts-color-emoji
      unstable.googlesans-code
    ];

    fontconfig.defaultFonts = {
      serif = [ "Noto Serif" ];
      sansSerif = [
        "Inter"
        "Noto Sans"
      ];
      monospace = [
        "Google Sans Code"
        "Noto Sans Mono"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
