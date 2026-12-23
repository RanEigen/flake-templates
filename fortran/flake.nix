{
  description = "A Nix-flake-based Fortran development environment";

  # Use the configured Flake Registry; the project lock pins the selected source.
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
          default = pkgs.mkShell {
            packages = with pkgs; [
              gfortran
              fortls
              fprettify
              cmake
              ninja
              pkg-config
              openblas
              lapack
              inputs.self.formatter.${system}
            ];

            # Add OpenMPI only when the project uses distributed-memory execution.
            # packages = [ pkgs.openmpi ];
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}
