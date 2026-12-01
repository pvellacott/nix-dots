
{
  description = "smoo NixOS config";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-opencode.url = "github:NixOS/nixpkgs/1c89083e451e891152365b799595cf7790a43325";
    slippi = {
      url = "github:lytedev/slippi-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Local checkout, copied into the store when locked: run
    # nix flake update knobwm after changing knobwm to pick up the changes.
    knobwm = {
      url = "path:/home/smoo/Projects/knobwm";
      flake = false;
    };
    knobar = {
      url = "path:/home/smoo/Projects/knobar";
      flake = false;
    };
    claude-code.url = "github:ryoppippi/nix-claude-code";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { nixpkgs, nixpkgs-opencode, slippi, knobwm, knobar, claude-code, home-manager, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      opencodePkgs = nixpkgs-opencode.legacyPackages.${system};
      claudePkgs = claude-code.packages.${system};

      updateOpencode = pkgs.writeShellApplication {
        name = "update-opencode";
        runtimeInputs = with pkgs; [ coreutils curl gnused jq nix ];
        text = ''
          cutoff="$(date --utc --date='0 days ago' +'%Y-%m-%dT%H:%M:%SZ')"
          revision="$(
            curl --fail --silent --show-error --get \
              'https://api.github.com/repos/NixOS/nixpkgs/commits' \
              --data-urlencode 'sha=nixos-unstable' \
              --data-urlencode "until=$cutoff" \
              --data-urlencode 'per_page=1' |
              jq --exit-status --raw-output '.[0].sha'
          )"

          current_revision="$(
            sed -nE 's|.*nixpkgs-opencode.url = "github:NixOS/nixpkgs/([0-9a-f]+)";|\1|p' flake.nix
          )"

          if [[ -z "$current_revision" ]]; then
            echo 'Could not find the pinned nixpkgs-opencode input in flake.nix' >&2
            exit 1
          fi

          if [[ "$revision" == "$current_revision" ]]; then
            echo "OpenCode package set is already pinned at $revision"
            exit 0
          fi

          sed --in-place --regexp-extended \
            "s|(nixpkgs-opencode.url = \"github:NixOS/nixpkgs/)[0-9a-f]+(\";)|\1$revision\2|" \
            flake.nix
          nix flake update nixpkgs-opencode
          echo "Updated OpenCode package set to $revision (cutoff: $cutoff)"
        '';
      };

      mkHost = hostname:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit opencodePkgs claudePkgs slippi knobwm knobar; };
          modules = [
            ./hosts/${hostname}
            ./modules/home.nix
            home-manager.nixosModules.home-manager
          ];
        };
    in {
    nixosConfigurations.braptop = mkHost "braptop";

    nixosConfigurations.desktop = mkHost "desktop";
    apps.${system}.update-opencode = {
      type = "app";
      program = "${updateOpencode}/bin/update-opencode";
    };
  };
}
