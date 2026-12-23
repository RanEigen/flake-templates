# Nix flake templates for easy dev environments

[![built with nix](https://builtwithnix.org/badge.svg)](https://builtwithnix.org)

## Using this fork

Use the native Nix template interface in an empty project directory. Replace
`rust` with any template name from the table below.

```shell
nix flake init --template github:RanEigen/flake-templates#rust
nix flake lock --inputs-from "$HOME/nixos-config"
git add flake.nix flake.lock
```

The first command copies the template. The second creates this project's own
lock file using the Nixpkgs locked by your local NixOS flake. Run both before
`nix develop`.

```shell
# Or create and populate a new directory in one command
nix flake new --template github:RanEigen/flake-templates#rust my-project
cd my-project
nix flake lock --inputs-from "$HOME/nixos-config"
```

Each template directory contains only `flake.nix`. Customization guidance is
centralized in [CUSTOMIZE.md](CUSTOMIZE.md), outside the copied templates. See
[PERSONAL-CUSTOMIZATIONS.md](PERSONAL-CUSTOMIZATIONS.md) and
[maintainer notes](MAINTENANCE.md) for maintenance boundaries.

For local development of this fork, `nix run .#dvt -- rust` initializes a template from the current checkout. The `dvt` command validates the name and refuses to overwrite an existing flake. The generated project gets its own `flake.lock`; use `nix flake lock --inputs-from /path/to/your/nixos-config` to seed it from the locked Nixpkgs input of your system flake.

## How to use the templates

After initialization and locking, run `nix develop` for the project environment.
To open Zed with that environment, use:

```shell
nix develop --command zeditor .
```

The templates do not copy or generate `.envrc`, editor settings, ignore files,
sample manifests, or source files. Opening a project directly from the desktop
does not automatically load its Flake environment without a separately configured
environment integration. Projects may opt into [`nix-direnv`][nix-direnv], but
`direnv allow` alone does nothing without a project `.envrc`.

The project still owns its generated `flake.lock` and any language-native files
needed by its build. Runtime directories such as `.venv`, `target`, and `build`
are not eliminated by a single-file template; manage their ignore rules in your
existing project or global Git configuration.

## Available templates

| Language/framework/tool  | Template                      |
| :----------------------- | :---------------------------- |
| [Bun]                    | [`bun`](./bun/)               |
| [C] / [C++]              | [`c-cpp`](./c-cpp/)           |
| [Clojure]                | [`clojure`](./clojure/)       |
| [C#][csharp]             | [`csharp`](./csharp/)         |
| [Cue]                    | [`cue`](./cue/)               |
| [Deno]                   | [`deno`](./deno)              |
| [Dhall]                  | [`dhall`](./dhall/)           |
| [Elixir]                 | [`elixir`](./elixir/)         |
| [Elm]                    | [`elm`](./elm/)               |
| Empty (change at will)   | [`empty`](./empty)            |
| Fortran                  | [`fortran`](./fortran/)       |
| [Gleam]                  | [`gleam`](./gleam/)           |
| [Go]                     | [`go`](./go/)                 |
| [Hashicorp] tools        | [`hashi`](./hashi/)           |
| [Haskell]                | [`haskell`](./haskell/)       |
| [Haxe]                   | [`haxe`](./haxe/)             |
| [Java]                   | [`java`](./java/)             |
| [Jupyter]                | [`jupyter`](./jupyter/)       |
| [Kotlin]                 | [`kotlin`](./kotlin/)         |
| [LaTeX]                  | [`latex`](./latex/)           |
| [Nickel]                 | [`nickel`](./nickel/)         |
| [Nim]                    | [`nim`](./nim/)               |
| [Nix]                    | [`nix`](./nix/)               |
| [Node.js][node]          | [`node`](./node/)             |
| [OCaml]                  | [`ocaml`](./ocaml/)           |
| [Odin]                   | [`odin`](./odin/)             |
| [Open Policy Agent][opa] | [`opa`](./opa)                |
| [PHP]                    | [`php`](./php/)               |
| [PlatformIO]             | [`platformio`](./platformio/) |
| [Presenterm]             | [`presenterm`](./presenterm/) |
| [PowerShell]             | [`powershell`](./powershell/) |
| [Protobuf]               | [`protobuf`](./protobuf/)     |
| [Pulumi]                 | [`pulumi`](./pulumi/)         |
| [Purescript]             | [`purescript`](./purescript/) |
| [Python]                 | [`python`](./python/)         |
| [R]                      | [`r`](./r/)                   |
| [Ruby]                   | [`ruby`](./ruby/)             |
| [Rust]                   | [`rust`](./rust/)             |
| [Scala]                  | [`scala`](./scala/)           |
| Shell                    | [`shell`](./shell/)           |
| [SWI-prolog]             | [`swi-prolog`](./swi-prolog/) |
| [Swift]                  | [`swift`](./swift)            |
| [Typst]                  | [`typst`](./typst/)           |
| [Vlang]                  | [`vlang`](./vlang/)           |
| [Zig]                    | [`zig`](./zig/)               |

## Template contents

The sections below list what each template includes. In all cases, you're free to add and remove packages as you see fit; the templates are just boilerplate.

### [`bun`](./bun/)

- [bun]

### [`c-cpp`](./c-cpp/)

- [clang-tools]
- [cmake]
- [codespell]
- [cppcheck]
- [doxygen]
- [GoogleTest][gtest]
- [lcov]
- [vcpkg]
- [vcpkg-tool]

### [`clojure`](./clojure/)

- [Clojure]
- [Boot]
- [Leiningen]

### [`csharp`](./csharp/)

- [dotnet]
- [omnisharp-roslyn]
- [Mono]
- [msbuild]

### [`cue`](./cue/)

- [Cue]

### [`dhall`](./dhall)

- [Dhall]
- [dhall-bash]
- [dhall-docs]
- [dhall-json]
- [dhall-lsp-server]
- [dhall-nix]
- [dhall-nixpkgs]
- [dhall-openapi]
- [dhall-toml]
- [dhall-yaml]

### [`elixir`](./elixir/)

- [Elixir], including [mix] and [IEx]
- [gigalixir] (Linux only)

### [`elm`](./elm/)

- [Elm]
- [elm2nix]

### [Empty](./empty/)

A dev template that's fully customizable.

### [`fortran`](./fortran/)

- GFortran
- CMake and Ninja
- OpenBLAS and LAPACK
- OpenMPI is optional

### [`gleam`](./gleam/)

- [Gleam]

### [`go`](./go/)

- [Go] (version selected by the template overlay)
- Standard Go tools from [gotools], including goimports
- [golangci-lint]

### [`hashi`](./hashi/)

- [Packer]
- [Terraform]
- [Nomad]
- [Vault]
- [nomad-autoscaler]
- [nomad-pack]
- [levant]
- [damon]
- [Terragrunt]
- [tflint]

### [`haskell`](./haskell/)

- [GHC][haskell]
- [cabal]
- [Haskell Language Server][haskell-language-server]

### [`haxe`](./haxe/)

- [Haxe]

### [`java`](./java/)

- JDK, aligned with [Maven] and [Gradle]
- GCC and native libraries needed by Java tooling

### [`jupyter`](./jupyter/)

- Python 3.13
- [Poetry]
- [ipykernel]

### [`kotlin`](./kotlin/)

- [Kotlin]
- [Gradle]

### [`latex`](./latex/)

- [texlive]
- [tectonic]
- [texlab]

### [`lean4`](./lean4/)

- [Lean]

### [`nickel`](./nickel/)

- [Nickel]

### [`nim`](./nim)

- [Nim]
- [nimble]

### [`nix`](./nix/)

- [Cachix]
- [nixd]
- [dhall-to-nix]
- [lorri]
- [niv]
- [nixfmt]
- [nixfmt-tree]
- [statix]
- [vulnix]

### [`node`](./node/)

- [Node.js][node]
- [pnpm]
- [Yarn]

### [`ocaml`](./ocaml/)

- [OCaml]
- [Dune]
- [odoc]
- [ocamlformat]

### [`odin`](./odin/)

- [Odin]

### [`opa`](./opa/)

- [Open Policy Agent][opa]
- [Conftest]

### [`php`](./php/)

- [PHP]
- [Composer]

### [`platformio`](./platformio/)

- [PlatformIO]

### [`Presenterm`](./presenterm/)

- [Presenterm]
- [Mermaid-cli]
- [Typst]
- [pandoc]
### [`powershell`](./powershell/)

- [Powershell]
- [Powershell Editor Services][powershell-editor-services]

### [`protobuf`](./protobuf/)

- The [Buf CLI][buf]
- [protoc][protobuf]

### [`pulumi`](./pulumi/)

- [Pulumi]
- [Python]
- [Go]
- [Node.js][node]
- [dotnet]
- [Java] and [Maven]
- [jq]

### [`purescript`](./purescript/)

- [Purescript] (purs)
- [Spago]

### [`python`](./python/)

- Python 3.13
- pip and a project-local `.venv`

### [`r`](./r/)

- [R] with knitr from the R package set
- [Pandoc][pandoc] and TeX Live

### [`ruby`](./ruby/)

- [Ruby], plus the standard Ruby tools (`bundle`, `gem`, etc.)

### [`rust`](./rust/)

- Rust toolchain components selected through Fenix: Cargo, Clippy, rustfmt, and rust-src
- [rust-analyzer]
- [cargo-edit]
- [cargo-deny]
- [cargo-watch]

### [`scala`](./scala/)

- [Scala] (plus [Java])
- [sbt]

### [`shell`](./shell/)

- [shellcheck]

### [`swi-prolog`](./swi-prolog/)

- [swipl][swi-prolog]

### [`swift`](./swift/)

- [Swift]
- [sourcekit-lsp]

### [`typst`](./typst/)

- [Typst], [Tinymist], and [Typstyle]

### [`vlang`](./vlang/)

- [Vlang]

### [`zig`](./zig/)

- [Zig]
- [LLDB]
- [ZLS]

[boot]: https://boot-clj.com
[buf]: https://github.com/bufbuild/buf
[bun]: https://bun.sh
[C]: https://open-std.org/jtc1/sc22/wg14
[C++]: https://isocpp.org
[cabal]: https://haskell.org/cabal
[cachix]: https://cachix.org
[cargo]: https://doc.rust-lang.org/cargo
[cargo-deny]: https://crates.io/crates/cargo-deny
[cargo-edit]: https://crates.io/crates/cargo-edit
[clang-tools]: https://clang.llvm.org
[clippy]: https://github.com/rust-lang/rust-clippy
[clojure]: https://clojure.org
[cmake]: https://cmake.org
[codespell]: https://github.com/codespell-project/codespell
[composer]: https://getcomposer.org
[conan]: https://conan.io
[conftest]: https://conftest.dev
[cppcheck]: http://cppcheck.sourceforge.net
[csharp]: https://dotnet.microsoft.com/en-us/languages/csharp
[cue]: https://cuelang.org
[damon]: https://github.com/hashicorp/damon
[deno]: https://deno.com
[dhall]: https://dhall-lang.org
[dhall-bash]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-bash
[dhall-docs]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-docs
[dhall-json]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-json
[dhall-lsp-server]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-lsp-server
[dhall-nix]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-nix
[dhall-nixpkgs]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-nixpkgs
[dhall-openapi]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-openapi
[dhall-to-nix]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-nix
[dhall-toml]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-toml
[dhall-yaml]: https://github.com/dhall-lang/dhall-haskell/tree/master/dhall-yaml
[dotnet]: https://dotnet.microsoft.com/en-us
[doxygen]: https://doxygen.nl
[dune]: https://dune.build
[elixir]: https://elixir-lang.org
[elm]: https://elm-lang.org
[elm2nix]: https://github.com/cachix/elm2nix
[gdb]: https://gnu.org/software/gdb
[gigalixir]: https://gigalixir.com
[gleam]: https://gleam.run
[go]: https://go.dev
[gotools]: https://pkg.go.dev/golang.org/x/tools
[goimports]: https://pkg.go.dev/golang.org/x/tools/cmd/goimports
[golangci-lint]: https://github.com/golangci/golangci-lint
[gradle]: https://gradle.org
[gtest]: https://github.com/google/googletest
[hashicorp]: https://hashicorp.com
[haskell]: https://haskell.org
[haxe]: https://haxe.org
[iex]: https://hexdocs.pm/iex/IEx.html
[java]: https://java.com
[jdtls]: https://projects.eclipse.org/projects/eclipse.jdt.ls
[jq]: https://jqlang.github.io/jq
[jupyter]: https://jupyter.org
[knitr]: https://yihui.org/knitr
[kotlin]: https://kotlinlang.org
[latex]: https://latex-project.org
[lean]: https://lean-lang.org
[lcov]: https://ltp.sourceforge.net/coverage/lcov.php
[leiningen]: https://leiningen.org
[levant]: https://github.com/hashicorp/levant
[lldb]: https://lldb.llvm.org
[lorri]: https://github.com/target/lorri
[maven]: https://maven.apache.org
[mermaid-cli]: https://github.com/mermaid-js/mermaid-cli
[mix]: https://elixir-lang.org/getting-started/mix-otp/introduction-to-mix.html
[nickel]: https://nickel-lang.org
[nim]: https://nim-lang.org
[nimble]: https://github.com/nim-lang/nimble
[niv]: https://github.com/nmattia/niv
[nix]: https://nixos.org
[nixfmt]: https://github.com/serokell/nixfmt
[nix-direnv]: https://github.com/nix-community/nix-direnv
[node]: https://nodejs.org
[node2nix]: https://github.com/svanderburg/node2nix
[nomad]: https://nomadproject.io
[nomad-autoscaler]: https://github.com/hashicorp/nomad-autoscaler
[nomad-pack]: https://github.com/hashicorp/nomad-pack
[npm]: https://npmjs.org
[ocaml]: https://ocaml.org
[ocamlformat]: https://github.com/ocaml-ppx/ocamlformat
[odoc]: https://github.com/ocaml/odoc
[odin]: https://github.com/odin-lang/Odin
[opa]: https://openpolicyagent.org
[pandoc]: https://pandoc.org
[packer]: https://packer.io
[pip]: https://pypi.org/project/pip
[php]: https://php.net
[platformio]: https://platformio.org
[powershell]: https://github.com/PowerShell/PowerShell
[powershell-editor-services]: https://github.com/PowerShell/PowerShellEditorServices
[python]: https://python.org
[pnpm]: https://pnpm.io
[presenterm]: https://github.com/mfontanini/presenterm
[protobuf]: https://developers.google.com/protocol-buffers
[pulumi]: https://pulumi.com
[purescript]: https://github.com/purescript/purescript
[r]: https://r-project.org
[rmarkdown]: https://rmarkdown.rstudio.com
[ruby]: https://ruby-lang.org
[rust]: https://rust-lang.org
[rust-analyzer]: https://rust-analyzer.github.io
[scala]: https://scala-lang.org
[shellcheck]: https://shellcheck.net
[statix]: https://github.com/nerdypepper/statix
[sbt]: https://scala-sbt.org
[sourcekit-lsp]: https://github.com/swiftlang/sourcekit-lsp
[spago]: https://github.com/purescript/spago
[swi-prolog]: https://www.swi-prolog.org
[swift]: https://swift.org
[tectonic]: https://tectonic-typesetting.github.io
[terraform]: https://terraform.io
[terragrunt]: https://terragrunt.gruntwork.io
[texlab]: https://github.com/latex-lsp/texlab
[texlive]: https://tug.org/texlive
[tflint]: https://github.com/terraform-linters/tflint
[typst]: https://typst.app
[vault]: https://vaultproject.io
[vcpkg]: https://vcpkg.io
[vcpkg-tool]: https://github.com/microsoft/vcpkg-tool
[vulnix]: https://github.com/flyingcircusio/vulnix
[yarn]: https://yarnpkg.com
[vlang]: https://vlang.io
[zig]: https://ziglang.org
[zls]: https://github.com/zigtools/zls
