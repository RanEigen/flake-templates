# Customize Go

`go/flake.nix` keeps the upstream `goVersion` and overlay. Change that value to choose the Go package used by the shell. `gopls` can be added to `packages` for editor language services. The template already includes `gotools` and `golangci-lint`.

The Go toolchain version is selected by Nix. Go Modules dependencies and versions belong in `go.mod` and `go.sum`. Use one source of truth for module dependencies, and use Nixpkgs for native libraries, compilers, and developer tools.
