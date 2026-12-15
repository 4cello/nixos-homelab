{
  description = "Homelab modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    # unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quadlet-nix.url = "github:mirkolenz/quadlet-nix/v1";
  };

  outputs =
    inputs@{
      flake-parts,
      import-tree,
      quadlet-nix,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = [
        flake-parts.flakeModules.modules
        (import-tree [
          # ./checks
          # ./lib
          ./modules
          # ./pkgs
        ])
      ];

      flake.modules.nixos.quadlet-nix = quadlet-nix.nixosModules.default;
    };
}
