#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

cat > flake.nix <<'NIX'
{
  inputs.nixpkgs.url = "nixpkgs";
  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      haskell = pkgs.haskellPackages.ghcWithPackages (h: [ h.shake ]);
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.gcc pkgs.cmake pkgs.ninja pkgs.python313 pkgs.gfortran haskell ];
      };
    };
}
NIX

nix flake lock --inputs-from "$root" "path:$tmp"
cat > CMakeLists.txt <<'EOF_CMAKE'
cmake_minimum_required(VERSION 3.20)
project(smoke LANGUAGES CXX Fortran)
set(CMAKE_CXX_STANDARD 23)
add_executable(cpp-smoke main.cpp)
add_executable(fortran-smoke main.f90)
EOF_CMAKE
cat > main.cpp <<'EOF_CPP'
#include <iostream>
int main() { std::cout << "C++23 smoke ok\\n"; }
EOF_CPP
cat > main.f90 <<'EOF_F90'
program smoke
  print *, "Fortran smoke ok"
end program smoke
EOF_F90
cat > Shakefile.hs <<'EOF_HS'
import Development.Shake

main :: IO ()
main = shakeArgs shakeOptions { shakeFiles = "_shake" } $ do
  want ["build/cpp-smoke", "build/fortran-smoke"]
  ["build/cpp-smoke", "build/fortran-smoke"] &%> \_ -> do
    cmd_ "cmake" ["-S", ".", "-B", "build", "-G", "Ninja"]
    cmd_ "cmake" ["--build", "build"]
EOF_HS

nix develop "path:$tmp" --command bash -euc '
  runghc Shakefile.hs
  ./build/cpp-smoke
  ./build/fortran-smoke
  python -c "import sys; assert sys.version_info.major == 3"
'
