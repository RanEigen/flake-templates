# Customize Nix development tools

The template follows upstream package versions from its selected Nixpkgs input.

- Add or remove Nix language tools in the shell's `packages`.
- Select a different Nixpkgs revision through the project's lock file when a newer or older tool is needed.
- Keep project dependencies and binary cache configuration in their appropriate project or system configuration. A binary cache does not select the Flake source revision.
