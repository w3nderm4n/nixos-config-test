{ config, pkgs, inputs, ... }:

{
  # 1. Démarrage BIOS (à confirmer dans le firmware du modèle exact)
  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
  };
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true; # Requis pour GitKraken

  # Matériel du portable
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  services.power-profiles-daemon.enable = true;

  # 2. Réseau, Clavier & Langue (France)
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "fr_FR.UTF-8";
  console.keyMap = "fr";

  # 3. Serveur X11, Ly (Display Manager) & i3
  services.xserver = {
    enable = true;
    xkb.layout = "fr";
    libinput.enable = true;
    videoDrivers = [ "modesetting" "nouveau" ];
    windowManager.i3 = {
      enable = true;
      extraPackages = with pkgs; [
        dmenu    # Lanceur d'applications par défaut d'i3 (Mod+d)
        rofi     # Lanceur moderne alternatif
        i3status # Barre d'état
        i3lock   # Verrouillage d'écran
      ];
    };
  };

  services.displayManager = {
    defaultSession = "none+i3";
    ly.enable = true; # Gestionnaire de connexion TUI minimaliste
  };

  # 4. Audio (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # 5. Services (Docker & Flatpak)
  virtualisation.docker.enable = true;
  services.flatpak.enable = true;
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # 6. Shell Zsh & Utilisateur wender
  programs.zsh.enable = true;

  users.users.wender = {
    isNormalUser = true;
    description = "wender";
    initialPassword = "test"; # Pensez à le changer avec `passwd` après le 1er boot
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "docker" ]; # wheel = accès sudo
  };

  # 7. Neovim configuré avec les dépendances de LazyVim
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.wender = {
      home.stateVersion = "24.11";
      programs.neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
        extraPackages = with pkgs; [
          gcc
          gnumake
          unzip
          ripgrep
          fd
          tree-sitter
          nodejs
          lazygit
        ];
      };
    };
  };

  # 8. Paquets système demandés
  environment.systemPackages = with pkgs; [
    kitty
    kdePackages.dolphin
    kdePackages.qtsvg # Icônes dans Dolphin sous i3
    localsend
    git
    gitkraken
    curl
    wget
    # Zen Browser depuis le flake
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Ne pas modifier cette valeur après l'installation initiale
  system.stateVersion = "24.11";
}
