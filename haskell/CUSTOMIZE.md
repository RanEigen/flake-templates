# Customize Haskell

The template uses the GHC, Cabal, and HLS packages supplied by its selected Nixpkgs. It does not pin a separate GHC version.

- Choose another GHC by selecting the matching `pkgs.haskell.compiler.ghcXY` package and a compatible Haskell package set.
- Use `ghcWithPackages` for a compiler environment that includes selected libraries. Libraries such as Aeson and Vector can also be declared in the project's Cabal file.
- The template's shell contains Cabal and HLS. Add Shake to `packages` when it is part of the regular workflow. For a shell used only to run Shake, remove unrelated tools in that project copy.
- Keep compiler and library packages from the same Haskell package set. Mixing package sets can produce ABI or compiler-version mismatches.
