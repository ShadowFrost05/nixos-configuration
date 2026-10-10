{
  description = "NixOS config with Zapret and Home Manager";

  inputs = {
    # Официальный стабильный канал NixOS 26.05
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    # Модуль Zapret
    zapret-discord-youtube.url = "github:kartavkun/zapret-discord-youtube";

    # Home Manager (релиз для 26.05)
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-flatpak для декларативной установки Flatpak-приложений
    nix-flatpak.url = "github:gmodena/nix-flatpak";
  };

  outputs = { self, nixpkgs, home-manager, zapret-discord-youtube, nix-flatpak, ... }@inputs:
    let
      system = "x86_64-linux";
      hostname = "nixos";
    in
    {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        inherit system;

        modules = [
          # 1. Основной конфиг системы
          ./configuration.nix

          # 2. Модуль Zapret + его настройки
          zapret-discord-youtube.nixosModules.withTestTools
          {
            services.zapret-discord-youtube = {
              enable = true;
              configName = "general(ALT)";
              gameFilter = "null";
            };
          }

          # 3. Home Manager как модуль NixOS
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";

            # Подключаем модуль nix-flatpak внутрь Home Manager,
            # чтобы опция services.flatpak была доступна в home.nix
            home-manager.sharedModules = [
              nix-flatpak.homeManagerModules.nix-flatpak
            ];

            home-manager.users.sincore = import ./home.nix;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
        ];
      };
    };
}
