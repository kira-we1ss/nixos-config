{
  description = "Personal NixOS and nix-darwin devices";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-aurora = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.8.0";
    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kimi-code = {
      url = "github:MoonshotAI/kimi-code/f8e15c7a9be44fe4e0361a4ce57eaf690e05476a";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    surface-kernel-cache.url = "github:Fourthstruck/nixos-surface-kernel-cache";
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      home-manager-aurora,
      helium,
      nixpkgs-unstable,
      nixos-hardware,
      aurora,
      disko,
      nix-flatpak,
      kimi-code,
      bootvine,
      #surface-kernel-cache,
      ...
    }:
    let
      mkHost =
        name: extraModules:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit helium nixpkgs-unstable;
          };
          modules = [
            home-manager.nixosModules.home-manager
            nix-flatpak.nixosModules.nix-flatpak
            bootvine.nixosModules.default
            { home-manager.extraSpecialArgs = { inherit kimi-code; }; }
            ./modules
            ./hosts/${name}
          ] ++ extraModules;
        };

      mkAuroraHost =
        name:
        aurora.inputs.nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          specialArgs = {
            inherit helium nixpkgs-unstable;
          };
          modules = [
            aurora.inputs.apple-silicon.nixosModules.default
            aurora.nixosModules.default
            aurora.nixosModules.image
            aurora.nixosModules.installed
            home-manager-aurora.nixosModules.home-manager
            nix-flatpak.nixosModules.nix-flatpak
            bootvine.nixosModules.default
            { home-manager.extraSpecialArgs = { inherit kimi-code; }; }
            ./modules
            ./hosts/${name}
            {
              nixpkgs.overlays = [
                aurora.inputs.apple-silicon.overlays.default
                aurora.overlays.default
              ];
            }
          ];
        };

      mkDarwin =
        name:
        let
          unstable = import nixpkgs-unstable {
            system = "aarch64-darwin";
            config.allowUnfree = true;
          };
        in
        nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = {
            inherit kimi-code unstable;
          };
          modules = [
            home-manager.darwinModules.home-manager
            { home-manager.extraSpecialArgs = { inherit kimi-code unstable; }; }
            ./hosts/${name}
          ];
        };
    in
    {
      nixosConfigurations = {
        # Old Btrfs installation.
        xiaolong = mkHost "xiaolong" [ ./hosts/xiaolong/hardware-configuration.nix ];

        # Clean ZFS installation via disko-install
        xiaolong-zfs = mkHost "xiaolong" [
          disko.nixosModules.disko
          ./hosts/xiaolong/disko.nix
          ./hosts/xiaolong/zfs.nix
        ];

        aventurine = mkHost "aventurine" [
          disko.nixosModules.disko
          nixos-hardware.nixosModules.microsoft-surface-pro-intel
          #surface-kernel-cache.nixosModules.default
          ./hosts/aventurine/disko.nix
          ./hosts/aventurine/hardware-configuration.nix
        ];

        sunday-nix = mkAuroraHost "sunday-nix";
      };

      darwinConfigurations.sunday = mkDarwin "sunday";
    };
}
