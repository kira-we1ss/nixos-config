{ config, lib, ... }:

let
  cfg = config.modules.nix;
  isAurora = config.networking.hostName == "sunday-nix";
in
{
  options.modules.nix.enable = lib.mkEnableOption "common Nix and nixpkgs configuration";

  config = lib.mkIf cfg.enable {
    nixpkgs.config = {
      allowUnfree = true;
    };

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [
        "https://cache.nixos.org"
      ] ++ lib.optionals isAurora [
        "https://pkgs.aurorasilicon.org/nixos-aurora/cache"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ] ++ lib.optionals isAurora [
        "aurora-nixos-1:ZxmPNEWsrzgXai+W+dlTE8cachb1xaatfXKK8X8go14="
      ];
    };
  };
}
