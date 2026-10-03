{ config, lib, pkgs, ... }:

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
  environment.systemPackages = [ pkgs.kdePackages.kdenlive ];

  fileSystems."/media" = {
    fsType = "ext4";
    options = [ "nofail" "x-gvfs-show" "x-gvfs-name=Games" ];
  };

  # Add this to skip login after decrypt (for now thats straight into Hyprland)
  # services.greetd.settings.initial_session = {
  #   command = "${config.programs.hyprland.package}/bin/start-hyprland";
  #   user = "smoo";
  # };
}
