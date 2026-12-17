{
  description = "A Nix-flake-based C/C++ development environment";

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
          default =
            pkgs.mkShell.override
              {
                # Override stdenv in order to change compiler:
                # stdenv = pkgs.clangStdenv;
              }
              {
                env.CXXFLAGS = "-std=c++23";
                buildInputs = [ pkgs.gtest ];
                packages =
                  with pkgs;
                  [
                    clang-tools
                    cmake
                    codespell
                    cppcheck
                    doxygen
                    lcov
                    vcpkg
                    vcpkg-tool
                    inputs.self.formatter.${system}
                  ]
                  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [ gdb ];
              };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}
