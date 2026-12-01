{ config, pkgs, knobar, ... }:

# Sway, in tuigreet's session menu (F3) next to knobwm. The NixOS module also
# sets up the wlr and GTK portals, polkit and swaylock's PAM service.
let
  knobarPackage = pkgs.callPackage "${knobar}/nix/package.nix" { };

  # Output modes are per machine.
  outputConfigs = {
    boxtop = ../hosts/desktop/sway-outputs;
    braptop = ../hosts/braptop/sway-outputs;
  };
in {
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    # The session programs are listed below instead of sway's defaults.
    extraPackages = [ ];
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = [ knobarPackage ] ++ (with pkgs; [
    # Desktop shell / application launcher
    foot
    fuzzel
    wbg

    # Session management
    swayidle
    swaylock

    # Clipboard and notifications
    wl-clipboard
    libnotify
    fnott

    # Hardware and media controls
    bluetui
    brightnessctl
    playerctl
    wiremix
  ]);

  home-manager.users.smoo.xdg.configFile = {
    "sway/config".source = ../dotfiles/sway/config;
    "sway/swayidle".source = ../dotfiles/sway/swayidle;
    "sway/outputs".source = outputConfigs.${config.networking.hostName};
  };
}
