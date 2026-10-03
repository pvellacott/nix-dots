{ config, lib, pkgs, knobwm, ... }:

# knobwm made on top of river. for now we keeping this as a secondary de. in tuigreet's session menu (F3).
# The package and its session script come from the knobwm repository.
let
  knobwmPackage = pkgs.callPackage "${knobwm}/nix/package.nix" { };

  # Output modes are per machine.
  kanshiConfigs = {
    boxtop = ../hosts/desktop/kanshi;
  };
  kanshiConfig = kanshiConfigs.${config.networking.hostName} or null;

  # knobwm bindings can't run shell syntax, so the Print screenshot is a command.
  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = with pkgs; [ coreutils grim libnotify satty slurp wl-clipboard ];
    text = builtins.readFile ../dotfiles/knobwm/screenshot;
  };

  # knobwm's version of dotfiles/hypr/scripts/terminal-cwd.
  terminalHere = pkgs.writeShellApplication {
    name = "terminal-here";
    runtimeInputs = with pkgs; [ coreutils foot gnugrep procps ];
    text = builtins.readFile ../dotfiles/knobwm/terminal-here;
  };
in {
  services.displayManager.sessionPackages = [ knobwmPackage ];
  environment.systemPackages = [ knobwmPackage screenshot terminalHere ];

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

  home-manager.users.smoo.xdg.configFile = {
    "knobwm/knobwm.conf".source = ../dotfiles/knobwm/knobwm.conf;
    "knobwm/knobwm.bindings".source = ../dotfiles/knobwm/knobwm.bindings;
    "swaylock/config".source = ../dotfiles/knobwm/swaylock;
    # xdg-desktop-portal-wlr reads a file named after XDG_CURRENT_DESKTOP first.
    "xdg-desktop-portal-wlr/knobwm".source = ../dotfiles/knobwm/portal-wlr.conf;
  } // lib.optionalAttrs (kanshiConfig != null) {
    "knobwm/kanshi".source = kanshiConfig;
  };
}
