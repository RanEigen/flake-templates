# Customize Go

The Go package follows the selected Nixpkgs input. This template does not pin a Go version.

- Choose a versioned package such as `go_1_XX` in `packages` only when a project requires it, and remove the default `go` entry to avoid ambiguity.
- Add command-line tools such as formatters and linters to `packages`.
- Declare Go modules in `go.mod` and `go.sum`. Use Nixpkgs for native libraries, compilers, and development tools.
- Add native dependencies to the shell as required by cgo builds. Test on each target platform when a dependency has platform-specific support.
