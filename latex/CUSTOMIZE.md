# Customize LaTeX

The default shell is inherited from upstream and includes `texliveFull`, Tectonic, and TexLab. Keep this default unless a project's measured closure size or offline requirements justify a narrower TeX Live environment.

## Optional smaller TeX Live set

Nixpkgs provides `pkgs.texlive.combine`. Build a project-specific set from the current lock's collection and package attributes, then test every document engine used:

```nix
tex = pkgs.texlive.combine {
  inherit (pkgs.texlive)
    scheme-small
    collection-latexrecommended
    collection-langchinese
    ctex
    amsmath
    mathtools
    tikz-cd;
};
```

The selected TeX collections provide the engine executables. XeLaTeX, LuaLaTeX, and pdfLaTeX are executables in the TeX environment, not separate top-level Nixpkgs attributes. Check the generated TeX package closure before replacing the upstream default. Tectonic uses its own bundle mechanism and can suit projects that do not need a full TeX Live tree.

TexLab is the language server. Add tools such as `latexmk` only when the document build uses them. Keep document package dependencies in TeX sources and use the Nix shell to supply engines and system-level tools.
