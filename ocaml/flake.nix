{
  description = "A Nix-flake-based OCaml development environment";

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
            packages =
              with pkgs;
              [
                ocaml
                ocamlformat
                inputs.self.formatter.${system}
              ]
              # Add compiler-matched libraries from ocamlPackages here.
              ++ (with pkgs.ocamlPackages; [
                dune_3
                odoc
              ]);
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}
