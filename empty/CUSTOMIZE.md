# Customize the empty template

The template leaves the development environment open for direct edits in `empty/flake.nix`.

- **Flake inputs** select source repositories and are locked per project.
- **Toolchain and development packages** go in `packages`. Add CMake, Ninja, compilers, and language tools used by this project.
- **Language environments** can be combined directly. For example, add `pkgs.python3` and `pkgs.haskellPackages.ghcWithPackages (h: [ h.shake ])` beside a C++ compiler.
- **Native dependencies** belong in `buildInputs` or `packages` when linked by the program. Build-time-only tools belong in `nativeBuildInputs`.
- **Environment variables** use the shell's `env` attribute.
- **Shell hooks** use `shellHook` for small project setup actions. Keep repeatable compilation in CMake, Shake, Make, or the project's normal build system.

This supports combinations such as C++ with Shake and Python, or Fortran with Python, while keeping each language's own dependency files and package workflow.
