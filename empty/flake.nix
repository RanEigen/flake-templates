{
  description = "An empty flake template that you can adapt to your own environment";

  # Flake inputs
  # Resolve through the configured Flake Registry; the project lock pins the result.
  inputs.nixpkgs.url = "nixpkgs";

  # Flake outputs
  outputs =
    inputs:

    let
      # The systems supported for this flake
      supportedSystems = [
        "x86_64-linux" # 64-bit Intel/AMD Linux
        "aarch64-linux" # 64-bit ARM Linux
        "aarch64-darwin" # 64-bit ARM macOS
      ];

      # Helper to provide system-specific attributes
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
            # Development packages: add language tools such as CMake, Python, or GHC.
            packages = with pkgs; [ inputs.self.formatter.${system} ];

            # Language-specific packages can be composed here without a generator.
            # For example, use haskellPackages.ghcWithPackages for Shake.

            # Native dependencies: add libraries linked by C, C++, or Fortran projects.
            # Put build-only programs in nativeBuildInputs when needed.

            # Environment variables used by compilers or project tools.
            env = { };

            # Shell hooks run when entering the environment. Keep them project-specific.
            shellHook = "";
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}
