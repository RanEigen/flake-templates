# Customize shell development tools

The template follows upstream tool versions from its selected Nixpkgs input.

- Add command-line programs to `packages`.
- Add shell checks or formatters only when the project uses them. Keep project scripts and CI configuration in the project itself.
- Select tool versions through the project's Nixpkgs lock or a separately declared input when needed.
