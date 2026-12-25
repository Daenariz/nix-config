{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";
    nixpkgs-old-stable.url = "github:nixos/nixpkgs/nixos-25.05";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
    # nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.05";
    # nixpkgs-old-stable.url = "github:nixos/nixpkgs/nixos-24.11";
    #
    # home-manager.url = "github:nix-community/home-manager/release-25.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # synix.url = "git+https://git.sid.ovh/sid/synix.git?ref=release-25.11";
    synix.url = "git+https://git.sid.ovh/sid/synix.git?ref=develop";
    synix.inputs.nixpkgs.follows = "nixpkgs";

    nixos-mailserver.url = "gitlab:simple-nixos-mailserver/nixos-mailserver/nixos-26.05";
    nixos-mailserver.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    nur.url = "github:nix-community/NUR";
    nur.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    deploy-rs.url = "github:serokell/deploy-rs/v1.0.0";
    deploy-rs.inputs.nixpkgs.follows = "nixpkgs";

    stylix.url = "github:danth/stylix/release-26.05";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.6.0";

    riichi-club = {
      url = "github:Daenariz/riichi-club/develop";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hetzner_ddns = {
      url = "github:filiparag/hetzner_ddns";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      riichi-club,
      deploy-rs,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      lib = nixpkgs.lib.extend (final: prev: inputs.synix.lib or { });

      mkNixosConfiguration =
        system: modules:
        nixpkgs.lib.nixosSystem {
          inherit system modules;
          specialArgs = {
            inherit inputs outputs lib;
          };
        };
    in
    {
      # # formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
      # formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
      inherit (inputs.synix) formatter;

      packages = forAllSystems (
        system:
        import ./pkgs (
          import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "steam-unwrapped";
          }
        )
      );

      overlays = import ./overlays { inherit inputs; };

      nixosModules = import ./modules/nixos;
      homeModules = import ./modules/home;

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = import ./shell.nix { inherit pkgs; };
        }
      );

      nixosConfigurations = {
        naboshi = mkNixosConfiguration "x86_64-linux" [ ./hosts/naboshi ];
        futro = mkNixosConfiguration "x86_64-linux" [ ./hosts/futro ];
        kitsunebi = mkNixosConfiguration "x86_64-linux" [ ./hosts/kitsunebi ];
        kyoujin = mkNixosConfiguration "x86_64-linux" [ ./hosts/kyoujin ];
        # kitsunebi = nixpkgs.lib.nixosSystem {
        #   specialArgs = {
        #     inherit inputs outputs;
        #   };
        #   modules = [ ./hosts/kitsunebi ];
        # };
        # akiyama = nixpkgs.lib.nixosSystem {
        #   specialArgs = {
        #     inherit inputs outputs;
        #   };
        #   modules = [ ./hosts/akiyama ];
        # };
        # kiichigo = nixpkgs.lib.nixosSystem {
        #   specialArgs = {
        #     inherit inputs outputs;
        #   };
        #   modules = [ ./hosts/kiichigo ];
        # };
        # naboshi = nixpkgs.lib.nixosSystem {
        #   specialArgs = {
        #     inherit inputs outputs;
        #   };
        #   modules = [ ./hosts/naboshi ];
        # };
        # futro = nixpkgs.lib.nixosSystem {
        #   specialArgs = {
        #     inherit inputs outputs;
        #   };
        #   modules = [ ./hosts/futro ];
        # };
      };

      homeConfigurations = {
        "neo@akiyama" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = {
            inherit inputs outputs;
          };
          modules = [
            ./users/neo/home
            ./users/neo/home/hosts/akiyama
          ];
        };
        "neo@kitsunebi" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = {
            inherit inputs outputs;
          };
          modules = [
            ./users/neo/home
            ./users/neo/home/hosts/kitsunebi
          ];
        };
        "susagi@naboshi" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = {
            inherit inputs outputs;
          };
          modules = [
            ./users/susagi/home
            ./users/susagi/home/hosts/naboshi
          ];
        };
      };

      deploy.nodes.futro = {
        hostname = "futro-tail";
        sshUser = "susagi";
        sshOpts = [
          "-p"
          "30715"
        ];
        interactiveSudo = true;
        profiles.system = {
          user = "root";
          path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.futro;
        };
      };

      deploy.nodes.kyoujin = {
        hostname = "192.168.178.107";
        sshUser = "susagi";
        sshOpts = [
          "-p"
          "2299"
        ];
        interactiveSudo = true;
        profiles.system = {
          user = "root";
          path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.kyoujin;
        };
      };

      checks =
        let
          schemaOnlyDeploy = self.deploy // {
            nodes = builtins.mapAttrs (
              _: node:
              node
              // {
                profiles = builtins.mapAttrs (_: profile: profile // { path = "/"; }) node.profiles;
              }
            ) self.deploy.nodes;
          };
        in
        builtins.mapAttrs (_: deployLib: {
          deploy-schema = (deployLib.deployChecks schemaOnlyDeploy).deploy-schema;
        }) deploy-rs.lib;
    };
}
