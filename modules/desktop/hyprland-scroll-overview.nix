{ config, pkgs, scrolloverviewSource, ... }:

let
  scrolloverview = pkgs.hyprlandPlugins.mkHyprlandPlugin {
    pluginName = "scrolloverview";
    version = "0-unstable-2026-07-15";
    src = scrolloverviewSource;
    hyprland = config.programs.hyprland.package;

    buildInputs = [ pkgs.lua5_4 ];
    dontUseCmakeConfigure = true;
    meta = {
      description = "Scrollable workspace overview plugin for Hyprland";
      homepage = "https://github.com/yayuuu/hyprland-scroll-overview";
      license = pkgs.lib.licenses.bsd3;
      platforms = pkgs.lib.platforms.linux;
    };

    buildPhase = ''
      runHook preBuild
      make all
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 scrolloverview.so "$out/lib/libscrolloverview.so"
      runHook postInstall
    '';
  };
in
{
  environment.etc."hyprland/plugins/scrolloverview.so".source =
    "${scrolloverview}/lib/libscrolloverview.so";
}
