# Customize Rust

The template keeps its Fenix overlay and combines the selected Rust components in `rustToolchain`.

- Change the Fenix channel or component list in `rustToolchain`. Keep `rust-src` available for rust-analyzer and retain the `RUST_SRC_PATH` value that points at that toolchain's source.
- Add utilities such as `cargo-nextest` to `packages` when the project uses them. The template already includes Cargo tools for editing, watching, lint policy, and rust-analyzer.
- Cargo crates belong in `Cargo.toml` and `Cargo.lock`. Use Nix packages for native libraries, compilers, and tools required to build those crates.
- Put native link libraries in `buildInputs`. Put discovery tools such as pkg-config and code generators in `nativeBuildInputs`.
- Keep Fenix's `nixpkgs.follows = "nixpkgs"` relationship when editing inputs so the toolchain overlay shares the project's package set.
