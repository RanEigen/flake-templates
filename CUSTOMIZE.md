# Customizing the templates

All guidance lives here so template initialization copies only `flake.nix`.
Paths below refer to this template repository; after initialization, edit the
project's root `flake.nix`. Each project owns its `flake.lock` and any necessary
language manifests. No shell hook should recreate the removed template files.

Enter the environment with `nix develop`, or launch the installed editor with
`nix develop --command zeditor .`. There is no generated `.envrc`: direnv is
optional, not an implicit part of these single-file templates.

Ignore runtime outputs such as `.venv/`, `.direnv/`, `target/`, `build/`, and
`.zed-debug/` through your existing project or global Git ignore rules. The
repository-root `.gitignore` applies to this checkout, not to generated projects.

## bun

The shell provides Bun. Manage project packages in `package.json` and the Bun
lock file. Add TypeScript language services or formatters only when needed.
Avoid adding Node.js or Deno unless the project uses those runtimes.

## c-cpp

Edit the shell in `c-cpp/flake.nix`. It provides compiler tools, CMake, Ninja,
GoogleTest, and analysis utilities without extra numerical or parallel libraries.
Select `pkgs.clangStdenv` in `mkShell.override` to use Clang instead of the
Nixpkgs default compiler.

Set the language standard in the actual project's CMake configuration:

```cmake
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
```

Use `packages` for developer tools, `buildInputs` for libraries such as Eigen,
OpenBLAS, LAPACK, FFTW, or OpenMPI, and `nativeBuildInputs` for build-time programs,
code generators, and `pkg-config`. CMake discovers libraries through
`find_package` or `pkg-config` when metadata is available. Export a compilation
database and ensure clangd can find it; configuring a build alone does not prove
the editor found that database.

For C++ with Python analysis or a Shake build driver, combine the selected
Python interpreter and a matching GHC environment in this shell. Keep their
dependencies aligned with the project's build files. See [empty](#empty).
Global single-file debug profiles do not replace multi-file project build rules.

## clojure

The JDK overlay is shared by Boot, Clojure, and Leiningen. Change `javaVersion`
to align them on another JDK. Keep libraries in `deps.edn`, `project.clj`, or the
chosen build tool, and avoid mixing build tools without a project need.

## csharp

The shell provides the .NET SDK and related Nixpkgs tools. Add required SDK
components or native libraries. Keep NuGet dependencies, target frameworks, and
locks in project files; check runtime and native-binding platform compatibility.

## cue

The shell follows Nixpkgs CUE. Add CLI tools to `packages` when needed. Manage
CUE modules and schemas in the project itself, and pin compatible tool versions
through the independent project lock.

## deno

The shell provides Deno. Configure import maps, permissions, tasks, formatting,
and linting in the project's `deno.json` or `deno.jsonc`. Deno includes TypeScript
support; add separate formatters or language tools only when necessary.

## dhall

The shell includes the upstream Dhall tools. Keep only commands the project
uses. Declare imported Dhall packages and their integrity hashes in project
files so evaluation remains reproducible.

## elixir

The overlay selects Elixir and Erlang/OTP from a Beam package set. Change OTP
and the Elixir package set together, especially for native NIF dependencies.
Keep Mix dependencies in `mix.exs` and `mix.lock`.

## elm

The shell provides Elm and elm2nix. Add editor or formatting tools to `packages`
as needed. Manage application dependencies in `elm.json`; use elm2nix for Nix
builds only when the project requires that workflow.

## empty

Edit `empty/flake.nix` directly to combine languages without another framework.

- **Flake inputs** select source repositories and are locked per project.
- **Toolchain** and development packages belong in `packages`.
- **Native dependencies** linked by programs belong in `buildInputs` or
  `packages`; build-only tools belong in `nativeBuildInputs`.
- **Shell hooks** use `shellHook` for small setup actions, not automatic
  regeneration of deleted project files.
- Environment variables use the shell's `env` attribute.

For C++ with Shake and Python, combine the compiler, `pkgs.python3`, and
`pkgs.haskellPackages.ghcWithPackages (h: [ h.shake ])`. The same approach works
for Fortran with Python. Keep repeatable compilation in CMake, Shake, Make, or
the language's normal build system, and retain its native dependency workflow.

## fortran

This personal extension is separate from upstream C/C++. Its shell provides
GFortran, fortls, fprettify, CMake, Ninja, pkg-config, OpenBLAS, and LAPACK.
Select another compiler in `packages` when needed.

Put CMake helpers and code generators in `nativeBuildInputs`, and linked
libraries in `buildInputs` or `packages`. Remove unused numerical libraries in
the project copy. Add OpenMPI only for MPI projects. Python may be combined for
scripts or analysis. Check compiler, BLAS/LAPACK ABI, MPI implementation, and
platform compatibility before combining native libraries. Zed graphical
Fortran debugging is not part of the currently verified setup.

## gleam

The shell provides Gleam and Erlang for BEAM targets. Add the runtime matching
the chosen target. Manage Gleam libraries in the project manifest and lock.
Add formatting or language tools only when the toolchain does not supply them.

## go

`go/flake.nix` keeps `goVersion` and its overlay. Change that value to choose the
Go toolchain. The shell includes gopls, Delve, gotools, and golangci-lint.
Go Modules dependencies belong in `go.mod` and `go.sum`; use Nix for native
libraries and developer tools. Check gopls and Delve compatibility when changing
Go versions rather than assuming installation alone proves debugging works.

## hashi

The shell collects HashiCorp and infrastructure tools. Remove unused tools or
add another CLI through `packages`. Pin provider and module versions in Terraform
or the corresponding project's native configuration.

## haskell

Choose GHC and libraries from one compiler-specific package set. The shell
provides Cabal, GHC, HLS, Fourmolu, and HLint. For a Nix-managed library environment:

```nix
ghcEnv = pkgs.haskellPackages.ghcWithPackages (haskell: [
  haskell.shake
  haskell.aeson
  haskell.vector
  haskell.text
]);
```

Use `ghcEnv` instead of adding a second standalone `ghc`. HLS releases support
specific GHC versions; check compatibility whenever the compiler changes.
Formal Cabal dependencies still belong in the project's Cabal files.

For a Shake-only shell, use a smaller environment and omit HLS if editing is not
needed:

```nix
shakeGhc = pkgs.haskellPackages.ghcWithPackages (haskell: [ haskell.shake ]);
packages = [ shakeGhc ];
```

Run `runghc Shakefile.hs`. Add Aeson, Vector, or Text only when imported.
Standalone-file Zed tasks do not automatically use a Cabal dependency environment;
use Cabal REPL for that case. The current GHC 9.12 baseline does not meet hdb's
GHC 9.14+ requirement, so graphical Haskell debugging remains deferred.

## haxe

The shell follows Nixpkgs Haxe. Add target runtimes, libraries, or build tools
only when required. Keep Haxe library versions in the project's native
dependency configuration.

## java

`java/flake.nix` uses `javaVersion` and an overlay to align JDK, Maven, Gradle,
and Lombok. `JAVA_TOOL_OPTIONS` injects Lombok into every Java process: narrow or
remove it if unrelated tools are affected. Add JUnit or Checkstyle only when
used; keep library versions in Maven or Gradle build files.

## jupyter

The shell uses python313, ipykernel, Poetry, and venvShellHook with `.venv`.
Keep the kernel and packages on one interpreter. Add NumPy, SciPy, Pandas, or
Matplotlib from `python313Packages` when required.

Poetry and pip/venv are alternative workflows; do not nest another virtual
environment inside `.venv`. No placeholder `pyproject.toml` is copied or
regenerated. If the project chooses Poetry, initialize its manifest at the
project root and ensure its Python requirement matches the shell:

```toml
[tool.poetry]
name = "my-project"
version = "0.1.0"
description = ""
authors = ["Your Name <you@example.invalid>"]

[tool.poetry.dependencies]
python = "^3.13"

[build-system]
requires = ["poetry-core"]
build-backend = "poetry.core.masonry.api"
```

This example is guidance, not a shared manifest for the template repository.
Project metadata, dependencies, and locks remain project-owned.

## kotlin

The shell provides Kotlin and Gradle. Keep the Kotlin plugin and JVM target in
Gradle build files. Add another JDK or language server only when the selected
workflow needs it.

## latex

The shell retains texliveFull, Tectonic, and TexLab. Keep the full default unless
measured closure size or offline requirements justify narrowing it. An optional
TeX Live set can use `texlive.combine`:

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

Check attributes against the project lock and test every document. XeLaTeX,
LuaLaTeX, and pdfLaTeX are executables supplied by the TeX environment, not
separate top-level package attributes. Tectonic uses its own bundle mechanism.
TexLab supplies editor semantics; latexmk is supplied by the full TeX environment.
Keep document packages in TeX sources and engines/system tools in the shell.

Zed reuses the extension's build tasks and existing Okular for manual preview
and SyncTeX search. The simple preview task assumes the active main document's
PDF is next to it; custom output directories and included subfiles need project
configuration. TeX compilation and PDF search still require end-to-end testing.

## lean4

The shell follows Nixpkgs Lean. Keep the project Lean version and dependencies
in `lean-toolchain` and `lakefile`, aligning them with the shell. Add editor
tools only when not already supplied by the selected package.

## nickel

The shell follows Nixpkgs Nickel. Add related tools to `packages` when needed.
Keep Nickel inputs and configuration in the project and pin external versions
through the project's own dependency and lock workflow.

## nim

The shell provides Nim and Nimble. Declare libraries in the Nimble manifest and
lock. Add a C compiler or native development libraries for foreign-function
interfaces rather than exposing unrelated libraries globally.

## nix

Add or remove Nix tooling through `packages`. The shell includes nixd, nixfmt,
statix, and deadnix alongside upstream tools. Select tool versions through the
project's Nixpkgs lock. Keep dependencies and binary cache settings in their
proper project or system configuration; caches do not choose source revisions.

## node

The overlay pairs Yarn with the selected Node.js. npm, pnpm, and Yarn are
available, but each project should choose one manager and its matching lock file
with `package.json`. Do not mix locks except during a deliberate migration.
Add TypeScript tools only when the project requires them.

## ocaml

The shell keeps OCaml, Dune, odoc, and ocamlformat. Add compiler-matched libraries
from `pkgs.ocamlPackages`. Declare application libraries in Dune files, while the
shell supplies the compiler and developer tools.

## odin

The shell follows Nixpkgs Odin. Add graphics, system libraries, or build tools
only when the project requires them. Check target-platform support and keep
source-level dependencies in the project's normal workflow.

## opa

The shell provides OPA and Conftest. Add policy testing utilities through
`packages`. Keep bundles, schemas, and test data in the project and pin external
policy inputs through its build process.

## php

The shell provides PHP and Composer. Select PHP extensions in the project
environment. Keep dependencies in `composer.json` and `composer.lock`; add
database clients or native libraries only when the application needs them.

## platformio

The shell follows Nixpkgs PlatformIO. Keep board, framework, and library choices
in `platformio.ini`. Add target-specific flashing, debugging, or system packages
as needed, checking host-platform support.

## powershell

The shell provides PowerShell and editor services. Add modules or platform
tools only when used. Keep module versions and scripts in the project's normal
dependency and source files.

## presenterm

The shell provides Presenterm and upstream presentation tools. Add Mermaid,
Typst, or Pandoc only when the presentation uses them. Keep renderer settings
and presentation assets in the project.

## protobuf

The shell provides protoc and Buf. Keep compatibility, plugins, and generation
settings in `buf.yaml` and `buf.gen.yaml`. Add language-specific generators only
for languages the project actually generates.

## pulumi

The shell includes Pulumi and several runtimes. Use the runtime selected by the
project's Pulumi language. Manage its dependencies in native manifests and keep
provider versions in the Pulumi project configuration.

## purescript

The shell includes purs and Spago. Keep package sets and dependency versions in
Spago configuration and locks. Add Node.js tools or formatters only when the
project's build requires them.

## python

Keep the existing interpreter `version`, `.venv`, venvShellHook, and mismatch
warning. After changing the interpreter, recreate `.venv` deliberately; the hook
does not overwrite or delete an existing environment.

`python.pkgs` supplies libraries for that exact interpreter, including NumPy,
SciPy, SymPy, Pandas, Matplotlib, or Jupyter. Use `pkgs` for independent CLI tools
such as basedpyright, Ruff, or optional uv. The shell supplies pytest and debugpy
from the matching interpreter package set.

Alternatively, `python.withPackages (p: [ p.numpy p.pandas ])` creates one
Nix-managed interpreter environment. Choose the workflow deliberately rather
than combining duplicate installations.

venvShellHook creates or activates `.venv` for pip or uv workflows. Keep project
dependencies in requirements or pyproject files. Avoid nesting virtual
environments or installing the same library from both Nix and pip accidentally.
Zed's selected interpreter must match the environment used by tests and debugging.

## r

The overlay creates `rEnv` with `rWrapper.override`. Add ggplot2, dplyr, or
tidyverse through `final.rPackages`. R libraries belong in that package set;
system tools and native libraries belong separately in shell/build inputs.

## ruby

The shell provides Ruby and its standard tools. Keep gems in `Gemfile` and
`Gemfile.lock`. Add native libraries for compiled extensions and align the Ruby
version with the project's dependency-lock workflow.

## rust

Keep the Fenix overlay and selected components in `rustToolchain`, including
rust-src. Retain RUST_SRC_PATH pointing to that toolchain's standard-library
source. Check rust-analyzer compatibility when changing the compiler.

The shell supplies Cargo editing, watching, policy tools, and rust-analyzer.
Add cargo-nextest only if used. Crates belong in Cargo.toml and Cargo.lock;
native link libraries belong in buildInputs, discovery tools and generators
in nativeBuildInputs. Keep Fenix's `nixpkgs.follows = "nixpkgs"` relationship.
Linux shells also provide GDB for Zed debugging; Cargo's actual binary/test
selection still depends on the project.

## scala

The shell provides Scala, Java, and sbt. Align their versions in the build
definition. Add scalafmt, testing tools, or other build utilities only when
required by the project.

## shell

Add CLI tools to `packages`. Add checks and formatters when used, keeping scripts
and CI configuration in the actual project. Select versions through Nixpkgs or
separately declared inputs, not implicit host installations.

## swi-prolog

The shell provides SWI-Prolog. Add native libraries or helper tools required by
foreign-language interfaces. Keep packs and modules in the project's normal
dependency workflow.

## swift

The shell includes Swift and SourceKit LSP. Add SDKs or system libraries required
by the package. Keep dependencies in `Package.swift` and `Package.resolved`,
checking target support for platform-specific libraries.

## typst

The shell retains Typst, Tinymist, and Typstyle. Add CLI tools through packages
and Nix-managed libraries through typstPackages when available. Typst Universe
packages are separate: declare them in document imports and pin or vendor them
according to project reproducibility requirements.

Zed uses Tinymist formatting and PDF export. Its manual live-preview task starts
`tinymist preview --open` for the current main document; stop that task when done.
Document roots, fonts, and package-cache requirements remain project concerns.

## vlang

The shell follows Nixpkgs V. Add compilers and native libraries for the project's
targets. Keep V modules and build configuration in project source rather than
adding unrelated dependencies to the template.

## zig

The shell includes Zig, LLDB, and ZLS. Add SDKs or native libraries only when
needed. Align Zig and ZLS versions and keep module dependencies and build logic
in the project's native build files.
