# Customize Typst

The shell retains Typst, Tinymist, and Typstyle. Add command-line tools to `packages` and Nix-managed Typst libraries to the existing `typstPackages` list when Nixpkgs provides the package.

Packages from Typst Universe are resolved by Typst's package system and usually belong to the document's `#import` statements or package cache. They are distinct from Nixpkgs packages. Pin or vendor Universe packages according to the project's reproducibility needs.
