{ pkgs, slippi, ... }:

{

  services.xserver.videoDrivers = [ "amdgpu" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession.enable = true;
  };

  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    heroic
    mangohud
    # prismlauncher # Nixpkgs replacement for Omarchy's minecraft-launcher.
    protonup-qt
    slippi.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
