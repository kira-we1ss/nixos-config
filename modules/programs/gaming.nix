{ config, lib, pkgs, ... }:

let
  cfg = config.modules.gaming;
in
{
  options.modules.gaming.enable = lib.mkEnableOption "gaming programs and supporting packages";

  config = lib.mkIf cfg.enable {
    programs.gamemode.enable = true;
    programs.steam.enable = true;
    programs.gamescope = lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
      enable = true;
      capSysNice = true;
    };

    users.users.kweiss.extraGroups = [ "gamemode" ];

    environment.systemPackages = with pkgs; [
      steam-devices-udev-rules
      gamemode
      libdecor
      prismlauncher
    ] ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 (with pkgs; [
      gamescope
      lutris
      wine-staging
      winetricks
    ]);
  };
}
