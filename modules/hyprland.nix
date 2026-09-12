{ config, pkgs, ... }:

let
  monitorConfigs = {
    boxtop = ../hosts/desktop/monitors.lua;
    braptop = ../hosts/braptop/monitors.lua;
  };
  monitorConfig = monitorConfigs.${config.networking.hostName};
  hyprConfig = pkgs.runCommand "hypr-config" {} ''
    mkdir -p $out
    cp -r ${../dotfiles/hypr}/. $out/
    cp ${monitorConfig} $out/monitors.lua
  '';
in {
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    # Desktop shell / application launcher
    foot
    quickshell
    fuzzel

    # Session management
    hyprlock
    hypridle
    kanshi

    # Screenshots, clipboard, and notifications
    grim
    slurp
    satty
    wl-clipboard
    libnotify

    # Hardware and media controls
    brightnessctl
    playerctl
  ];

  home-manager.users.smoo = {
    xdg.configFile."hypr".source = hyprConfig;
  };
}
