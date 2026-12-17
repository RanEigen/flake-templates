# Customize LaTeX

The template follows upstream choices for the LaTeX environment.

- Change the compiler by choosing another Nixpkgs revision or adjusting the TeX distribution used by the project.
- Add command-line tools such as `latexmk` to the shell's `packages` when needed.
- Tectonic fetches bundle components as needed. For offline or specialized builds, select a TeX Live package set suited to the document instead of assuming a complete distribution.
- Keep TexLab and the compiler environment compatible with the document's engine and packages.
