{
  
  inputs = {
  	nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
	lanzaboote = {
		url = "github:nix-community/lanzaboote/v1.2.0";
		inputs.nixpkgs.follows = "nixpkgs";
	};
	umbriel.url = "github:noctalia-dev/umbriel";
	nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
	nixcord.url = "github:4evy/nixcord";
	stylix = {
	  url = "github:nix-community/stylix";
	  inputs.nixpkgs.follows = "nixpkgs";
	};
	zen-browser = {
	  url = "github:0xc000022070/zen-browser-flake";
	  inputs = {
	    nixpkgs.follows = "nixpkgs";
	    home-manager.follows = "home-manager";
	  };
	};
	home-manager = {
	  url = "github:nix-community/home-manager/master";
	  inputs.nixpkgs.follows = "nixpkgs";
	};
	vicinae.url = "github:vicinaehq/vicinae";
	driftwm.url = "github:malbiruk/driftwm";
	eacnix.url = "github:samos667/eacnix";
  };

  outputs = { self, nixpkgs, umbriel, home-manager, lanzaboote, vicinae, zen-browser, stylix, nixcord, nix-flatpak, driftwm, eacnix, ... }@inputs: {
    nixosConfigurations.nixlarp = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./eactest/eac-service.nix
        ./configuration.nix
	lanzaboote.nixosModules.lanzaboote
	home-manager.nixosModules.home-manager
	vicinae.nixosModules.default
	stylix.nixosModules.stylix
	nix-flatpak.nixosModules.nix-flatpak
	driftwm.nixosModules.default
	eacnix.nixosModules.default
	{
	 nixpkgs.overlays = [
	    (import ./eactest/eac-package.nix)
  	  ];
	  nix.settings = {
	    extra-substituters = [ "https://vicinae.cachix.org" ];
            extra-trusted-public-keys = [ "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc=" ];
          };
	  home-manager = {
  	    useGlobalPkgs = true;
            useUserPackages = true;
            users.suika = {
	      imports = [
                ./home.nix
               	vicinae.homeManagerModules.default
		inputs.zen-browser.homeModules.beta
		inputs.nixcord.homeModules.nixcord
              ];
	    };
	    backupFileExtension = "backup";
	   };
        }
      ];
    };
  };
}
