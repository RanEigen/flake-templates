# Customize Typst

The template follows the Typst packages from its selected Nixpkgs input.

- Change the compiler by selecting another Nixpkgs revision or an available versioned package where provided.
- Add command-line utilities to `packages`. The current upstream shell includes Typst, Typstyle, and Tinymist.
- Typst document packages are managed by Typst's package system. Keep them separate from Nixpkgs packages unless the project specifically vendors them.
- Check compiler compatibility when a document depends on newer language features or packages.
