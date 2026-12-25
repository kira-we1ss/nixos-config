{
  pkgs,
  helium,
  nixpkgs-unstable,
  ...
}:

let
  unstable = import nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  modules = {
    nix.enable = true;
    locale.enable = true;
    overlays.enable = true;
    desktop.enable = true;
    plasma.enable = true;
    audio.enable = true;
    bluetooth.enable = true;
    netbird.enable = true;
    tailscale.enable = true;
    gnupg.enable = true;
    home.enable = true;
  };

  home-manager.users.kweiss = ./home.nix;

  networking.hostName = "aventurine";
  networking.networkmanager.enable = true;
  networking.firewall.enable = false;

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelParams = [ "i915.enable_psr=0" ];

  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;

  #hardware.surface-kernel-cache = {
  #  enable = true;
  #  target = "surface-pro-6";
  #};
  #hardware.microsoft-surface.kernelVersion = "stable";
  #hardware.deviceTree.enable = false;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.auto-optimise-store = true;

  services.iptsd.enable = false;
  boot.blacklistedKernelModules = [ "ipts" ];
  services.bootvine.enable = true;
  security.sudo.extraRules = [
    {
      users = [ "kweiss" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  zramSwap.enable = true;

  services.thermald.enable = true;
  services.power-profiles-daemon.enable = true;

  programs.firefox.enable = true;
  programs.fish.enable = true;
  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };
  services.flatpak.enable = true;
  services.printing.enable = true;
  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;
  programs.nix-ld.enable = true;
  programs.ssh.extraConfig = ''
    IdentityAgent ~/.bitwarden-ssh-agent.sock
  '';

  users.users.kweiss = {
    isNormalUser = true;
    description = "Kira Weiss";
    extraGroups = [
      "wheel"
      "networkmanager"
      "input"
      "video"
      "render"
    ];
    shell = pkgs.fish;
  };

  environment.systemPackages = with pkgs; [
    wget
    curl
    git
    vim
    htop
    fastfetch
    hyfetch
    unzip
    zip
    unrar
    rsync
    jq
    nil
    nixd
    nix-output-monitor
    bitwarden-desktop
    zed-editor
    unstable.opencode
    gh
    python3
    bun
    nodejs
    pnpm
    dig
    dnsutils
    mtr
    whois
    file
    usbutils
    binutils
    lm_sensors
    socat
    krita
    poedit
    cloc
    feishin
    jellyfin-desktop
    moonlight-qt
    localsend
    helium.packages.x86_64-linux.default
  ];

  system.stateVersion = "26.05";
}
