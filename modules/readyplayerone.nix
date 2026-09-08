{ pkgs, slippi, ... }:

let
  slippiPackages = slippi.packages.${pkgs.stdenv.hostPlatform.system};
in
{

  services.xserver.videoDrivers = [ "amdgpu" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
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
    # prismlauncher #Nixpkgs minecraft launcher
    slippiPackages.default
    (makeDesktopItem {
      name = "slippi-launcher";
      desktopName = "Slippi Launcher";
      comment = "Play Super Smash Bros. Melee online";
      exec = "slippi-launcher %U";
      icon = "${slippiPackages.slippi-launcher}/share/icons/hicolor/512x512/apps/slippi-launcher.png";
      categories = [ "Game" ];
    })
  ];
}
