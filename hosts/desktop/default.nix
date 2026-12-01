{ config, lib, pkgs, knobwm, ... }:

{
  imports = [
    ../../configuration.nix
    ../../modules/readyplayerone.nix
    ../../modules/virtualbox.nix
  ] ++ lib.optionals (builtins.pathExists ../../hardware-configuration.nix) [
    ../../hardware-configuration.nix
  ];

  networking.hostName = "boxtop";

  # Only adding this because my desktop MediaTek controller which it thinks has bluetooth.
  # Don't want the daemon to spin up
  hardware.bluetooth.enable = lib.mkForce false;
  hardware.bluetooth.powerOnBoot = lib.mkForce false;

  # Desktop specific programs
  programs.obs-studio.enable = true;
  environment.systemPackages = [ pkgs.kdePackages.kdenlive pkgs.ddcutil ];

  # The monitor has no backlight to set, so the bar sets its brightness over
  # DDC/CI with ddcutil, which needs the i2c devices.
  hardware.i2c.enable = true;
  users.users.smoo.extraGroups = [ "i2c" ];

  fileSystems."/media" = {
    fsType = "ext4";
    options = [ "nofail" "x-gvfs-show" "x-gvfs-name=Games" ];
  };

  # Skip login after decrypt
  services.greetd.settings.initial_session = {
    # command = "${config.programs.sway.package}/bin/sway";
    command = "${pkgs.callPackage "${knobwm}/nix/package.nix" { }}/bin/start-knobwm";
    user = "smoo";
  };
}
