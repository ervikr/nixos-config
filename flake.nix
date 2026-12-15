{
  description = "Daniel's config flake";

  # Define the inputs used for the flake
  inputs = {
    # Add nixpkgs input under the unstable channel
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # Add nixpkgs-stable input for stable packages
    nixpkgs-stable.url = "github:nixos/nixpkgs?ref=nixos-26.11";

    # Lanzaboote for Secure Boot support
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NixOS module for Cisco AnyConnect VPN with Azure AD / SAML SSO web auth
    anyconnect-webauth.url = "github:z10n-dev/nixos-anyconnect-webauth";

    llm-agents.url = "github:numtide/llm-agents.nix";

    # LearnHarness packaged for Nix/NixOS (Electron app, AGPL-3.0-only)
    learnharness.url = "github:matheusrosafogo/learnharness-nix";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-stable, lanzaboote, home-manager, anyconnect-webauth, llm-agents, learnharness, ... }@inputs:
    let
      # Import the variables from vars.nix
      # vars = import ./vars.nix;

      # Define a helper function to create NixOS configurations for each host
      # NOTE: system must be explicit for correctness
      mkNixOSConfig = system: path: extraModules:
        let
          pkgs-stable-import = import nixpkgs-stable {
            inherit system;
            config.allowUnfree = true; # Ensures unfree packages can be used in stable nixpkgs
          };
        in
        nixpkgs.lib.nixosSystem {
          inherit system;

          # Pass inputs, vars, AND pkgs-stable to all modules
          specialArgs = {
            # inherit inputs vars;
            # inherit inputs;
            pkgs-stable = pkgs-stable-import;
          };




          # Define modules to be included for all hosts, and append any extra modules specific to the host
          modules = [
            path
            # sops-nix.nixosModules.sops

            # Allow unfree packages
            {
              nixpkgs.config.allowUnfree = true;
            }

            # Add llm-agents.nix packages to the pkgs set (pkgs.llm-agents.*)
            {
              nixpkgs.overlays = [ llm-agents.overlays.shared-nixpkgs ];
            }

            # Add the LearnHarness package to the pkgs set (pkgs.learnharness)
            # NOTE: upstream's overlay reads final.system, which infinitely recurses
            # with current nixpkgs, so define it here using the known system instead
            {
              nixpkgs.overlays = [
                (final: prev: {
                  learnharness = learnharness.packages.${system}.default;
                })
              ];
            }

            # Inject pkgs-stable into module args
            {
              _module.args.pkgs-stable = pkgs-stable-import;
            }
          ] ++ extraModules;
        };
    in {
      nixosConfigurations = {
        # School laptop configuration
        legend = mkNixOSConfig "x86_64-linux" ./hosts/legend/configuration.nix [
          lanzaboote.nixosModules.lanzaboote
          anyconnect-webauth.nixosModules.default
        ];
    };
  };
}
