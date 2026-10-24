{ ... }:

{
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;

  home-manager.users.smoo = { config, pkgs, ... }: {
    home.stateVersion = "26.05";

    # Commands bound in both sway and knobwm, whose bindings can't run shell syntax.
    home.packages = [
      # The bar's wallpaper changer. It writes the state file that the bar's
      # components/Wallpaper.qml watches.
      (pkgs.writeShellApplication {
        name = "cycle-wallpaper";
        runtimeInputs = with pkgs; [ coreutils libnotify ];
        text = builtins.readFile ../dotfiles/quickshell/scripts/cycle-wallpaper;
      })
      (pkgs.writeShellApplication {
        name = "screenshot";
        runtimeInputs = with pkgs; [ coreutils grim libnotify satty slurp wl-clipboard ];
        text = builtins.readFile ../dotfiles/scripts/screenshot;
      })
      (pkgs.writeShellApplication {
        name = "terminal-here";
        runtimeInputs = with pkgs; [ coreutils foot gnugrep jq procps sway ];
        text = builtins.readFile ../dotfiles/scripts/terminal-here;
      })
    ];

    xdg.configFile = {
      "quickshell".source = ../dotfiles/quickshell;
      "foot".source = ../dotfiles/foot;
      "fuzzel".source = ../dotfiles/fuzzel;
      "fastfetch".source = ../dotfiles/fastfetch;
      "rofi".source = ../dotfiles/rofi;
      "swaylock/config".source = ../dotfiles/swaylock/config;
      "nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-dots/dotfiles/nvim";
      "scripts/ollama" = {
        source = ../dotfiles/scripts/ollama;
        executable = true;
      };
      "scripts/discord-crunch.sh" = {
        source = ../dotfiles/scripts/discord-crunch.sh;
        executable = true;
      };
    };

    xdg.userDirs = {
      enable = true;
      createDirectories = true;

      desktop = "${config.home.homeDirectory}/Desktop";
      documents = "${config.home.homeDirectory}/Documents";
      download = "${config.home.homeDirectory}/Downloads";
      music = "${config.home.homeDirectory}/Music";
      pictures = "${config.home.homeDirectory}/Pictures";
      projects = "${config.home.homeDirectory}/Projects";
      videos = "${config.home.homeDirectory}/Videos";

      extraConfig.XDG_WORK_DIR = "${config.home.homeDirectory}/Work";
    };

    gtk = {
      enable = true;
      theme = {
        name = "Adwaita-dark";
        package = pkgs.gnome-themes-extra;
      };
      iconTheme = {
        name = "Yaru-blue";
        package = pkgs.yaru-theme;
      };
      cursorTheme = {
        name = "Yaru";
        package = pkgs.yaru-theme;
        size = 24;
      };
    };

    programs.bash = {
      enable = true;
      enableCompletion = true;

      shellAliases = {
        rebuild = "sudo nixos-rebuild switch --flake 'path:/home/smoo/Projects/nix-dots#desktop'";
        rebuild-laptop = "sudo nixos-rebuild switch --flake 'path:/home/smoo/Projects/nix-dots#braptop'";
        qsr = "quickshell kill && quickshell --daemonize -p ~/.config/quickshell";
        vim = "nvim";
        c = "opencode";
        ollama = "PATH=${pkgs.curl}/bin:$PATH ${pkgs.bash}/bin/bash ${config.xdg.configHome}/scripts/ollama";
        crunch = "nix shell nixpkgs#ffmpeg -c ${pkgs.bash}/bin/bash ${config.xdg.configHome}/scripts/discord-crunch.sh";
        ff = "fastfetch";
        ls = "eza -lh --group-directories-first --icons=auto";
        lsa = "ls -a";
        lt = "eza --tree --level=2 --long --icons --git";
        lta = "lt -a";
      };

      bashrcExtra = ''
        export EDITOR=nvim
        bind 'set completion-ignore-case on'
        bind 'set completion-map-case on'
        bind 'set show-all-if-ambiguous on'

        git_prompt() {
          local branch dirty=""
          branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)" || return
          [[ -n "$(git status --porcelain 2>/dev/null)" ]] && dirty=" ●"
          printf ' %s%s' "$branch" "$dirty"
        }

        PS1='\[\e[1;38;2;129;152;144m\]\w\[\e[3m\]$(git_prompt)\[\e[23m\] \[\e[1;38;2;165;181;171m\]❯ \[\e[0m\]'
      '';
    };

    programs.eza = {
      enable = true;
      icons = "auto";
      git = true;
    };

    programs.git = {
      enable = true;
      settings.user = {
        name = "phil";
        email = "philvellacott@proton.me";
      };
    };

    programs.fzf = {
      enable = true;
      enableBashIntegration = true;
    };

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "image/jpeg" = [ "imv.desktop" ];
        "image/png" = [ "imv.desktop" ];
        "image/gif" = [ "imv.desktop" ];
        "image/webp" = [ "imv.desktop" ];
        "image/bmp" = [ "imv.desktop" ];
        "image/tiff" = [ "imv.desktop" ];
        "image/svg+xml" = [ "imv.desktop" ];

        "video/mp4" = [ "mpv.desktop" ];
        "video/x-matroska" = [ "mpv.desktop" ];
        "video/x-msvideo" = [ "mpv.desktop" ];
        "video/webm" = [ "mpv.desktop" ];
        "video/quicktime" = [ "mpv.desktop" ];
        "video/mpeg" = [ "mpv.desktop" ];
      };
    };

  };
}
