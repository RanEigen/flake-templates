{
  description = "A Nix-flake-based LaTeX development environment";

  inputs.nixpkgs.url = "nixpkgs";

  outputs =
    inputs:

    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import inputs.nixpkgs { inherit system; };
          }
        );
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs, system }:
        {
          full = pkgs.mkShellNoCC {
            inputsFrom = [ inputs.self.devShells.${system}.default ];
            packages = [ pkgs.texliveFull ];
          };
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              texlab
              tectonic
              inputs.self.formatter.${system}
            ];
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}
