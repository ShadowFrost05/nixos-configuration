{ config, pkgs, inputs, ... }:

{
  # --- Основные настройки Home Manager ---
  home.username = "sincore";
  home.homeDirectory = "/home/sincore";
  home.stateVersion = "26.05"; # Должно совпадать с system.stateVersion в configuration.nix

  # --- Zsh с Oh My Zsh ---
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
        "sudo"
        "colored-man-pages"
        "command-not-found"
        "history"
        "extract"
      ];
    };

    # Все алиасы, перенесённые из configuration.nix
    shellAliases = {
      conf = "sudo micro /etc/nixos/configuration.nix";
      catconf = "sudo cat /etc/nixos/configuration.nix";
      flake = "sudo micro /etc/nixos/flake.nix";
      catflake = "sudo cat /etc/nixos/flake.nix";
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos";
      flake-update = "cd /etc/nixos && sudo nix flake update";
      cleanup = "sudo nix-collect-garbage -d";
      home-m = "sudo micro /etc/nixos/home.nix";
      cathome = "sudo cat /etc/nixos/home.nix";
      warpc = "warp-cli connect";
      warpd = "warp-cli disconnect";
      warps = "warp-cli status";
      ll = "ls -l";
    };

    history.size = 10000;
  };

  # --- Git (актуальный синтаксис settings) ---
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "ShadowFrost05";                # ← Замени на свой ник на GitHub
        email = "boggov3006@gmail.com";   # ← Замени на свою почту
      };
      alias = {
        ci = "commit";
        co = "checkout";
        s = "status";
      };
      push = {
        autoSetupRemote = true;
      };
    };
  };

  # --- Flatpak (декларативная установка приложений) ---
  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];
    packages = [
      # Формат: remote:app/ref/arch/branch
      "flathub:app/org.telegram.desktop/x86_64/stable"
      "flathub:app/com.spotify.Client/x86_64/stable"
      # Добавь сюда другие Flatpak-приложения
    ];
  };

  # --- Пакеты пользователя ---
  home.packages = with pkgs; [
    # Сюда можно добавлять пакеты, которые нужны только тебе
  ];
}
