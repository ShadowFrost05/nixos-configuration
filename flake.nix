{
  description = "NixOS config with Zapret";

  inputs = {
    # Используем официальный стабильный канал NixOS 26.05
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    
    # Подключаем репозиторий с готовым модулем zapret
    zapret-discord-youtube.url = "github:kartavkun/zapret-discord-youtube";
  };

  outputs = { self, nixpkgs, zapret-discord-youtube }: 
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      
      # Имя твоего компьютера (должно совпадать с hostname в configuration.nix или командой hostnamectl)
      hostname = "nixos"; 
    in
    {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        system = system;
        
        modules = [
          # 1. Твой основной конфиг
          ./configuration.nix
          
          # 2. Модуль zapret из внешнего источника
          zapret-discord-youtube.nixosModules.withTestTools
        ];
        
      };
    };
}
