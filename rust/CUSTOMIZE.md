# Customize Rust

The template uses Fenix for toolchain selection. No personal toolchain version is imposed.

- Change `stable` in `rustToolchain` to a Fenix channel or explicit toolchain selection when a project requires it.
- Add Cargo utilities to `packages`. Rust crate dependencies belong in `Cargo.toml` and `Cargo.lock`; Nixpkgs packages provide native libraries and development tools.
- Put native libraries in `buildInputs` and their discovery tools in `nativeBuildInputs`. The existing OpenSSL and pkg-config entries illustrate this split.
- Add environment variables under the shell's `env` attribute. Keep Rust analyzer source configuration aligned with the selected compiler toolchain.
- Check that Fenix and the root Nixpkgs input remain wired through `follows` when changing inputs.
