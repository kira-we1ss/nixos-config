{
  lib,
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
  imports = lib.optional (builtins.pathExists ./machine.nix) ./machine.nix;

  modules = {
    nix.enable = true;
    locale.enable = true;
    overlays.enable = true;
    desktop.enable = true;
    niri.enable = true;
    plasma.enable = false;
    audio.enable = true;
    graphics.enable = false;
    fingerprint.enable = false;
    bluetooth.enable = true;
    performance.enable = false;
    docker.enable = true;
    libvirtd.enable = true;
    netbird.enable = true;
    tailscale.enable = true;
    gnupg.enable = true;
    gaming.enable = true;
    home.enable = true;
  };

  home-manager.users.kweiss = ./home.nix;

  aurora.desktop = "minimal";
  aurora.update.flake = "/home/kweiss/Projects/nixos-config#sunday-nix";

  networking.hostName = "sunday-nix";
  networking.networkmanager.enable = true;
  networking.firewall.enable = false;

  programs.firefox.enable = true;
  programs.fish.enable = true;
  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };
  programs.kdeconnect.enable = true;
  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;
  programs.ssh.extraConfig = ''
    IdentityAgent ~/.bitwarden-ssh-agent.sock
  '';
  programs.nix-ld.enable = true;
  services.bootvine.enable = true;
  services.flatpak.enable = true;
  services.printing.enable = true;
  services.resolved.enable = false;

  users.users.kweiss = {
    isNormalUser = true;
    description = "Kira Weiss";
    extraGroups = [
      "wheel"
      "networkmanager"
      "input"
      "video"
      "render"
      "adbusers"
    ];
    shell = pkgs.fish;
  };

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

  environment.systemPackages = with pkgs; [
    wget
    curl
    zed-editor
    bitwarden-desktop
    cifs-utils
    rsync
    vscodium
    claude-code
    unstable.opencode
    git
    dig
    fastfetch
    hyfetch
    gh
    python3
    unzip
    zip
    unrar
    gparted
    binutils
    usbutils
    vim
    file
    android-tools
    nixd
    nil
    distrobox
    helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    cloc
    poedit
    krita
    nix-output-monitor
    socat
    jellyfin-desktop
    bun
    nodejs
    pnpm
    filezilla
    feishin
    mtr
    whois
    ansible
    stress-ng
    libreoffice
    kubectl
    kubernetes-helm
    cilium-cli
    kubeseal
    argocd
    sops
    age
    ssh-to-age
    dnsutils
    jq
    rustlings
    moonlight-qt
    mattermost-desktop
    exfatprogs
    fex
  ];

  environment.sessionVariables.KUBECONFIG = "/home/kweiss/.kube/config:/home/kweiss/.kube/config-himeko";

  system.stateVersion = lib.mkDefault "26.05";
}
