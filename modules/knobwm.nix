{ config, lib, pkgs, knobwm, knobar, ... }:

# knobwm made on top of river. It's the default session; Sway is still in tuigreet's session menu (F3).
# The package and its session script come from the knobwm repository.
let
  knobwmPackage = pkgs.callPackage "${knobwm}/nix/package.nix" { };
  knobarPackage = pkgs.callPackage "${knobar}/nix/package.nix" { };

  # Output modes are per machine.
  kanshiConfigs = {
    boxtop = ../hosts/desktop/kanshi;
  };
  kanshiConfig = kanshiConfigs.${config.networking.hostName} or null;
in {
  services.displayManager.sessionPackages = [ knobwmPackage ];

  # knobwm is the default session; F3 picks another
  services.greetd.settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --user-menu --asterisks --remember-session --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --cmd ${knobwmPackage}/bin/start-knobwm";
  environment.systemPackages = [ knobwmPackage knobarPackage ]
    # knobwm session programs, started by dotfiles/knobwm/autostart and knobar.
    ++ (with pkgs; [
      bluetui
      fnott
      kanshi
      swayidle
      swaylock
      wbg
      wiremix
      wlopm
    ]);

  security.pam.services.swaylock = { };

  # Screen sharing and screenshots through wlroots, everything else through GTK
  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-wlr pkgs.xdg-desktop-portal-gtk ];
    config.knobwm = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
    };
  };

  home-manager.users.smoo = { config, ... }: {
    xdg.configFile = {
      "knobwm/knobwm.conf".source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/Projects/nix-dots/dotfiles/knobwm/knobwm.conf";
      "knobwm/knobwm.bindings".source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/Projects/nix-dots/dotfiles/knobwm/knobwm.bindings";
      "knobwm/autostart" = {
        source = ../dotfiles/knobwm/autostart;
        executable = true;
      };
      "knobwm/swayidle".source = ../dotfiles/knobwm/swayidle;
      "knobar/knobar.conf".source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/Projects/nix-dots/dotfiles/knobwm/knobar.conf";
      # xdg-desktop-portal-wlr reads a file named after XDG_CURRENT_DESKTOP first.
      "xdg-desktop-portal-wlr/knobwm".source = ../dotfiles/knobwm/portal-wlr.conf;
    } // lib.optionalAttrs (kanshiConfig != null) {
      "knobwm/kanshi".source = kanshiConfig;
    };
  };
}
