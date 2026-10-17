# Редактируйте этот файл для настройки системы.
# Справка: `man configuration.nix`, https://search.nixos.org/options

{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # --- Загрузчик ---
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Windows на отдельном диске (efiDeviceHandle найден через EDK2 UEFI Shell)
  boot.loader.systemd-boot.windows = {
    "windows" = {
      title = "Windows 11";
      efiDeviceHandle = "HD1b";
      sortKey = "y_windows";
    };
  };

  # Ядро 6.12 (LTS) из-за проблем со сборкой NVIDIA на 6.18+ в 26.05
  boot.kernelPackages = pkgs.linuxPackages_6_12;

  # --- Сеть ---
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # --- Локализация ---
  time.timeZone = "Europe/Ulyanovsk";
  i18n.defaultLocale = "ru_RU.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ru_RU.UTF-8";
    LC_IDENTIFICATION = "ru_RU.UTF-8";
    LC_MEASUREMENT = "ru_RU.UTF-8";
    LC_MONETARY = "ru_RU.UTF-8";
    LC_NAME = "ru_RU.UTF-8";
    LC_NUMERIC = "ru_RU.UTF-8";
    LC_PAPER = "ru_RU.UTF-8";
    LC_TELEPHONE = "ru_RU.UTF-8";
    LC_TIME = "ru_RU.UTF-8";
  };

  # --- Рабочий стол (GNOME) ---
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # --- Клавиатура ---
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # --- Звук (PipeWire) ---
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # --- Печать ---
  services.printing.enable = true;

  # --- Пользователи ---
  users.users.sincore = {
    isNormalUser = true;
    description = "Sincore";
    shell = pkgs.zsh; # Zsh как оболочка входа (настраивается в home.nix)
    extraGroups = [ "networkmanager" "wheel" "podman" "gamemode" ];
    autoSubUidGidRange = true; # автоматическое выделение subuid/subgid для Podman
    packages = with pkgs; [ ];
  };

  # --- Программы ---
  programs.firefox.enable = true;
  programs.zsh.enable = true;
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Отключаем автоматический запуск gamemoded, чтобы он стартовал по требованию через D-Bus
  systemd.user.services.gamemoded = {
    wantedBy = lib.mkForce [ ];
  };

  # --- Сервисы ---
  services.flatpak.enable = true;
  services.cloudflare-warp.enable = true;
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  # --- Графика и NVIDIA ---
  nixpkgs.config.allowUnfree = true;

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    open = false;
    nvidiaSettings = true;
    # КРИТИЧНО для 26.05: legacy_580 для совместимости с ядром 6.12
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # --- Системные пакеты ---
  environment.systemPackages = with pkgs; [
    vim
    micro
    wget
    curl
    git
    btop
    cava
    vivaldi
    unzip
    discord
    fastfetch
    gnome-tweaks
    gnome-extension-manager
    heroic
    ptyxis
    qbittorrent
    winetricks
    distrobox
    mangohud
    libreoffice-fresh
  ];

  # --- Обслуживание Nix ---
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  system.stateVersion = "26.05";
}
