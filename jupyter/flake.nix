{
  description = "A Nix-flake-based Jupyter development environment";

  # Resolve through the configured Flake Registry; the project lock pins the result.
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
          default = pkgs.mkShellNoCC {
            # Keep python313, ipykernel, and the venv hook on one interpreter.
            venvDir = ".venv";
            packages =
              with pkgs;
              [
                poetry
                python313
                inputs.self.formatter.${system}
              ]
              ++ (with python313Packages; [
                ipykernel
                pip
                venvShellHook
              ]);
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}
