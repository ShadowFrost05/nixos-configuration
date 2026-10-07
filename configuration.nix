# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_6_12;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Ulyanovsk";

  # Select internationalisation properties.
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

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."sincore" = {
    isNormalUser = true;
    description = "Sincore";
    extraGroups = [ "networkmanager" "wheel" "podman" ];
    subUidRanges = [ { startUid = 100000; count = 65536; } ];
    subGidRanges = [ { startGid = 100000; count = 65536; } ];
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Flatpak
  services.flatpak.enable = true;

  # Включение самой оболочки Fish
  programs.fish.enable = true;

  # Установка Fish в качестве оболочки для вашего пользователя
  users.users.sincore = {
  shell = pkgs.fish;
  };


  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  wget
  curl
  git 
  btop
  cava
  vivaldi
  unzip
  discord
  micro
  gamemode
  fastfetch
  gnome-tweaks
  gnome-extension-manager
  vulkan-tools
  mesa
  heroic
  ptyxis
  pkgs.cloudflare-warp
  qbittorrent
  winetricks
  distrobox 
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

    # --- Графика и NVIDIA ---
  
  # Явно указываем использование проприетарного драйвера NVIDIA
  # В новых версиях NixOS videoDrivers может быть избыточным, 
  # но оставим для совместимости со старыми скриптами запуска X11
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;      # Рекомендуется включить для лучшей работы с Wayland/X11
    powerManagement.enable = false; # Опционально: экономия энергии ноутбуков (тебе не нужно, у тебя десктоп)
    open = false;                   # Проприетарный драйвер
    nvidiaSettings = true;          # Устанавливает nvidia-settings GUI
    package = config.boot.kernelPackages.nvidiaPackages.stable; # Берем стабильную версию для текущего ядра
  };

  # Общая настройка графики (OpenGL/Vulkan)
  hardware.graphics = {
    enable = true;        # Убираем mkForce, если не будет ошибок сборки
    enable32Bit = true;   # Обязательно для Steam/Proton
  };

  # Включаем Podman с поддержкой Docker-совместимости.
  # Это нужно, так как Distrobox использует Podman для управления контейнерами.
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  # Steam для игр
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };


  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .

    # Автоочистка старых generations (раз в неделю, хранить 7 дней)
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  environment.shellAliases = {
    conf = "sudo nano /etc/nixos/configuration.nix";
    catconf = "sudo cat /etc/nixos/configuration.nix";
    flake = "sudo nano /etc/nixos/flake.nix";
    catflake = "sudo cat /etc/nixos/flake.nix";
    rebuild = "sudo nixos-rebuild switch --flake /etc/nixos";
    flake-update = "cd /etc/nixos && sudo nix flake update";
    cleanup = "sudo nix-collect-garbage -d";    
    ll = "ls -l";
  };

  #WARP
  services.cloudflare-warp.enable = true;

  #ZAPRET
  services.zapret-discord-youtube = {
    enable = true;    
    # Название конфигурации. 
    # Доступные варианты смотри в README проекта, но "general(ALT)" обычно лучший старт.
    configName = "general(ALT)"; 
    
    # Фильтрация игровых портов. Для начала лучше отключить, чтобы не грузить CPU зря.
    gameFilter = "null"; 
    
    # Можно добавить свои домены, если стандартных мало
    # listGeneral = [ "discord.com" "youtube.com" "twitch.tv" ];
  };

  system.stateVersion = "26.05"; # Did you read the comment?

}

